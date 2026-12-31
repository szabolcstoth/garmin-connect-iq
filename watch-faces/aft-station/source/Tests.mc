import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Test;
import Toybox.Time;
import Toybox.WatchUi;

(:test)
function zoneBoundaries(logger as Logger) as Boolean {
    var zones = [95, 114, 133, 152, 171, 190] as Array<Number>;
    Test.assertEqual(Readings.heartRateZone(null, zones), 0);
    Test.assertEqual(Readings.heartRateZone(94, zones), 0);
    Test.assertEqual(Readings.heartRateZone(95, zones), 1);
    Test.assertEqual(Readings.heartRateZone(114, zones), 1);
    Test.assertEqual(Readings.heartRateZone(115, zones), 2);
    Test.assertEqual(Readings.heartRateZone(171, zones), 4);
    Test.assertEqual(Readings.heartRateZone(172, zones), 5);
    Test.assertEqual(Readings.heartRateZone(205, zones), 5);
    return true;
}

(:test)
function stepArc(logger as Logger) as Boolean {
    Test.assertEqual(Readings.stepSegments(null, 10000, 16), 0);
    Test.assertEqual(Readings.stepSegments(500, 0, 16), 0);
    Test.assertEqual(Readings.stepSegments(5000, 10000, 16), 8);
    Test.assertEqual(Readings.stepSegments(9999, 10000, 16), 15);
    Test.assertEqual(Readings.stepSegments(24888, 10000, 16), 16);
    return true;
}

(:test)
function batteryArc(logger as Logger) as Boolean {
    Test.assertEqual(Readings.batterySegments(0, 16), 0);
    Test.assertEqual(Readings.batterySegments(1, 16), 1);
    Test.assertEqual(Readings.batterySegments(50, 16), 8);
    Test.assertEqual(Readings.batterySegments(100, 16), 16);
    return true;
}

(:test)
function moveStrikes(logger as Logger) as Boolean {
    var expected = [0, 1, 2, 2, 3, 3] as Array<Number>;
    Test.assertEqual(Readings.moveStrikes(null), 0);
    for (var level = 0; level <= 5; level++) {
        Test.assertEqual(Readings.moveStrikes(level), expected[level]);
    }
    return true;
}

(:test)
function halvesOfDay(logger as Logger) as Boolean {
    Test.assertEqual(Readings.halfOfDay(0), "AM");
    Test.assertEqual(Readings.halfOfDay(11), "AM");
    Test.assertEqual(Readings.halfOfDay(12), "PM");
    Test.assertEqual(Readings.halfOfDay(23), "PM");
    return true;
}

(:test)
function distances(logger as Logger) as Boolean {
    Test.assertEqual(Readings.formatDistance(null, false), "--");
    Test.assertEqual(Readings.formatDistance(1234000, false), "12.3");
    Test.assertEqual(Readings.formatDistance(1609344, true), "10.0");
    Test.assertEqual(Readings.formatDistance(9994000, false), "99.9");
    Test.assertEqual(Readings.formatDistance(9996000, false), "100");
    Test.assertEqual(Readings.formatDistance(16093440, false), "161");
    Test.assertEqual(Readings.formatDistance(16093440, true), "100");
    return true;
}

(:test)
function temperatures(logger as Logger) as Boolean {
    Test.assertEqual(Readings.formatTemperature(null, false), "--");
    Test.assertEqual(Readings.formatTemperature(21, false), "21°");
    Test.assertEqual(Readings.formatTemperature(-10.4, false), "-10°");
    Test.assertEqual(Readings.formatTemperature(-0.4, false), "0°");
    Test.assertEqual(Readings.formatTemperature(40, true), "104°");
    Test.assertEqual(Readings.formatTemperature(-40, true), "-40°");
    return true;
}

(:test)
function oldWeatherIsHidden(logger as Logger) as Boolean {
    var now = new Time.Moment(1000000);
    Test.assert(!Readings.isRecent(null, now, Readings.WEATHER_MAX_AGE));
    Test.assert(Readings.isRecent(new Time.Moment(1000000 - 3 * 3600), now, Readings.WEATHER_MAX_AGE));
    Test.assert(!Readings.isRecent(new Time.Moment(1000000 - 3 * 3600 - 1), now, Readings.WEATHER_MAX_AGE));
    return true;
}

// Stands in for the history of a watch: a value or null for each age in seconds.
(:test)
class FakeSamples {
    private var _samples as Array<[Number, Numeric?]>;
    private var _next as Number = 0;

    function initialize(samples as Array<[Number, Numeric?]>) {
        _samples = samples;
    }

    function next() as SensorHistory.SensorSample? {
        if (_next >= _samples.size()) {
            return null;
        }
        var sample = new SensorHistory.SensorSample();
        sample.when = new Time.Moment(1000000 - _samples[_next][0]);
        sample.data = _samples[_next][1] as Number or Float or Null;
        _next++;
        return sample;
    }
}

(:test)
function emptySamplesAreSkipped(logger as Logger) as Boolean {
    var now = new Time.Moment(1000000);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, 25], [240, 31]]), now), 25);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, null], [240, null], [420, 31.0]]), now), 31);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, 0], [240, 31]]), now), 0);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, null], [3600, 31]]), now), 31);
    Test.assert(Readings.newestValue(new FakeSamples([[60, null], [3601, 31]]), now) == null);
    Test.assert(Readings.newestValue(new FakeSamples([[60, null]]), now) == null);
    Test.assert(Readings.newestValue(new FakeSamples([]), now) == null);
    return true;
}

(:test)
function everyReadingHasText(logger as Logger) as Boolean {
    var info = ActivityMonitor.getInfo();
    for (var field = 0; field < PanelSettings.FIELD_NAMES.size(); field++) {
        logger.debug(Readings.label(field) + " = " + Readings.value(field, info));
        Test.assert(Readings.label(field).length() > 0);
        Test.assert(Readings.value(field, info).length() > 0);
    }
    return true;
}

(:test)
function everyReadingHasAMenuName(logger as Logger) as Boolean {
    Test.assertEqual(PanelSettings.FIELD_NAMES.size(), 12);
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_HEART_RATE), "Heart rate");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_DISTANCE), "Distance");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_BODY_BATTERY), "Body Battery");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_TEMPERATURE), "Temperature");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_STRESS), "Stress");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_INTENSITY_MINUTES), "Intensity minutes");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_RAIN_CHANCE), "Rain chance");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_RECOVERY_TIME), "Recovery time");
    return true;
}

(:test)
function unitsNeedAValue(logger as Logger) as Boolean {
    Test.assertEqual(Readings.withUnit(null, "h"), "--");
    Test.assertEqual(Readings.withUnit(0, "%"), "0%");
    Test.assertEqual(Readings.withUnit(18, "h"), "18h");
    return true;
}

// A stored choice that this watch does not have falls back like a bad one.
(:test)
function onlyAvailableReadingsAreOffered(logger as Logger) as Boolean {
    var choices = PanelSettings.choices();
    var saved = PanelSettings.panelField("RightPanel");
    var ok = choices[choices.size() - 1] == Readings.PANEL_OFF;
    for (var field = 0; field < PanelSettings.FIELD_NAMES.size(); field++) {
        var available = Readings.isAvailable(field);
        Application.Properties.setValue("RightPanel", field);
        var used = PanelSettings.panelField("RightPanel");
        if (!available) {
            logger.debug("not on this watch: " + PanelSettings.fieldName(field));
        }
        if ((choices.indexOf(field) != -1) != available
                || used != (available ? field : Readings.FIELD_BATTERY)) {
            logger.error(PanelSettings.fieldName(field) + " is wrong");
            ok = false;
        }
    }
    Application.Properties.setValue("RightPanel", saved);
    return ok;
}

(:test)
function badSettingsFallBack(logger as Logger) as Boolean {
    var saved = PanelSettings.panelField("RightPanel");
    Application.Properties.setValue("RightPanel", Readings.FIELD_DISTANCE);
    var valid = PanelSettings.panelField("RightPanel");
    Application.Properties.setValue("RightPanel", 99);
    var invalid = PanelSettings.panelField("RightPanel");
    Application.Properties.setValue("RightPanel", saved);
    Test.assertEqual(valid, Readings.FIELD_DISTANCE);
    Test.assertEqual(invalid, Readings.FIELD_BATTERY);
    Test.assertEqual(PanelSettings.panelField("NoSuchPanel"), Readings.FIELD_HEART_RATE);
    return true;
}

(:test)
function panelsCanBeOff(logger as Logger) as Boolean {
    var panels = ["LeftPanel", "MiddlePanel", "RightPanel"] as Array<String>;
    var saved = [] as Array<Number>;
    for (var i = 0; i < 3; i++) {
        saved.add(PanelSettings.panelField(panels[i]));
        Application.Properties.setValue(panels[i], Readings.FIELD_STEPS + i);
    }
    var three = PanelSettings.shownFields();
    Application.Properties.setValue("MiddlePanel", Readings.PANEL_OFF);
    var two = PanelSettings.shownFields();
    Application.Properties.setValue("LeftPanel", Readings.PANEL_OFF);
    Application.Properties.setValue("RightPanel", Readings.PANEL_OFF);
    var none = PanelSettings.shownFields();
    for (var i = 0; i < 3; i++) {
        Application.Properties.setValue(panels[i], saved[i]);
    }
    Test.assertEqual(three.size(), 3);
    Test.assertEqual(two.size(), 2);
    Test.assertEqual(two[0], Readings.FIELD_STEPS);
    Test.assertEqual(two[1], Readings.FIELD_CALORIES);
    Test.assertEqual(none.size(), 0);
    Test.assertEqual(PanelLayout.widths(none).size(), 0);
    Test.assertEqual(PanelSettings.fieldName(Readings.PANEL_OFF), "Off");
    return true;
}

(:test)
function panelsFillTheRow(logger as Logger) as Boolean {
    for (var a = 0; a < PanelSettings.FIELD_NAMES.size(); a++) {
        for (var b = 0; b < PanelSettings.FIELD_NAMES.size(); b++) {
            for (var c = 0; c < PanelSettings.FIELD_NAMES.size(); c++) {
                var widths = PanelLayout.widths([a, b, c] as Array<Number>);
                Test.assertEqual(widths[0] + widths[1] + widths[2], PanelLayout.ROW_WIDTH);
            }
        }
    }
    return true;
}

// The widest text of each reading must fit inside its panel's frame, in the
// tightest combination of panels.
(:test)
function readingsFitTheirPanels(logger as Logger) as Boolean {
    var valueFont = WatchUi.loadResource(Rez.Fonts.Value) as WatchUi.FontResource;
    var labelFont = WatchUi.loadResource(Rez.Fonts.Label) as WatchUi.FontResource;
    var bitmap = Graphics.createBufferedBitmap({:width => 8, :height => 8}).get() as Graphics.BufferedBitmap;
    var dc = bitmap.getDc();
    var scale = System.getDeviceSettings().screenWidth / 260.0;
    var widest = ["200", "40000", "100%", "4888", "28.8", "88", "100", "104°",
        "100", "1888", "100%", "96h"] as Array<String>;
    Test.assertEqual(widest.size(), PanelSettings.FIELD_NAMES.size());
    var ok = true;
    for (var a = 0; a < PanelSettings.FIELD_NAMES.size(); a++) {
        // One panel. Two panels give each the same width as one.
        var alone = (PanelLayout.widths([a] as Array<Number>)[0] - 3) * scale;
        if (dc.getTextWidthInPixels(widest[a], valueFont) > alone
                || dc.getTextWidthInPixels(Readings.label(a), labelFont) > alone) {
            logger.error(a + " alone: in " + alone);
            ok = false;
        }
        for (var b = 0; b < PanelSettings.FIELD_NAMES.size(); b++) {
            for (var c = 0; c < PanelSettings.FIELD_NAMES.size(); c++) {
                if (a == b || b == c || a == c) { continue; }
                var inside = (PanelLayout.widths([a, b, c] as Array<Number>)[0] - 3) * scale;
                var value = dc.getTextWidthInPixels(widest[a], valueFont);
                var label = dc.getTextWidthInPixels(Readings.label(a), labelFont);
                if (value > inside || label > inside) {
                    logger.error([a, b, c] + ": " + value + "/" + label + " in " + inside);
                    ok = false;
                }
            }
        }
    }
    return ok;
}

(:test)
function timeAndDateFitTheirFrames(logger as Logger) as Boolean {
    var timeFont = WatchUi.loadResource(Rez.Fonts.Time) as WatchUi.FontResource;
    var dateFont = WatchUi.loadResource(Rez.Fonts.Date) as WatchUi.FontResource;
    var bitmap = Graphics.createBufferedBitmap({:width => 8, :height => 8}).get() as Graphics.BufferedBitmap;
    var dc = bitmap.getDc();
    var scale = System.getDeviceSettings().screenWidth / 260.0;
    var time = dc.getTextWidthInPixels("00:00", timeFont);
    var date = dc.getTextWidthInPixels("MON 28 MAY", dateFont);
    logger.debug("time " + time + " of " + 206 * scale + ", date " + date + " of " + 122 * scale);
    return time <= 190 * scale && date <= 106 * scale;
}

// The step from the last position back to the first counts too.
(:test)
function alwaysOnTextMovesInSmallSteps(logger as Logger) as Boolean {
    for (var minute = 0; minute < 2 * AlwaysOn.STEPS; minute++) {
        var from = AlwaysOn.offset(minute);
        var to = AlwaysOn.offset(minute + 1);
        for (var axis = 0; axis < 2; axis++) {
            Test.assert((to[axis] - from[axis]).abs() <= 4);
            Test.assert(from[axis].abs() <= AlwaysOn.RADIUS);
        }
        Test.assert(from[0] != to[0] || from[1] != to[1]);
    }
    return true;
}
