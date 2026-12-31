import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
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
function goalArc(logger as Logger) as Boolean {
    Test.assertEqual(Readings.goalSegments(null, 10000, 16), 0);
    Test.assertEqual(Readings.goalSegments(500, 0, 16), 0);
    Test.assertEqual(Readings.goalSegments(5000, 10000, 16), 8);
    Test.assertEqual(Readings.goalSegments(9999, 10000, 16), 15);
    Test.assertEqual(Readings.goalSegments(24888, 10000, 16), 16);
    return true;
}

(:test)
function percentArc(logger as Logger) as Boolean {
    Test.assertEqual(Readings.percentSegments(null, 16), 0);
    Test.assertEqual(Readings.percentSegments(0, 16), 0);
    Test.assertEqual(Readings.percentSegments(1, 16), 1);
    Test.assertEqual(Readings.percentSegments(50, 16), 8);
    Test.assertEqual(Readings.percentSegments(100, 16), 16);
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
function clockTimes(logger as Logger) as Boolean {
    Test.assertEqual(Readings.formatClock(0, 5, true), "00:05");
    Test.assertEqual(Readings.formatClock(16, 2, true), "16:02");
    Test.assertEqual(Readings.formatClock(0, 5, false), "12:05");
    Test.assertEqual(Readings.formatClock(12, 0, false), "12:00");
    Test.assertEqual(Readings.formatClock(16, 2, false), "4:02");
    Test.assertEqual(Readings.formatTimeOfDay(null, true), "--");
    Test.assertEqual(Readings.formatTimeOfDay(27179, true), "07:32");
    Test.assertEqual(Readings.formatTimeOfDay(86399, true), "23:59");
    return true;
}

(:test)
function nextSunEvents(logger as Logger) as Boolean {
    var rise = 7 * 3600;
    var set = 16 * 3600;
    Test.assertEqual(Readings.nextOf(rise, set, 0)[0], "SUNRISE");
    Test.assertEqual(Readings.nextOf(rise, set, rise - 1)[0], "SUNRISE");
    Test.assertEqual(Readings.nextOf(rise, set, rise)[0], "SUNSET");
    Test.assertEqual(Readings.nextOf(rise, set, set - 1)[1], set);
    Test.assertEqual(Readings.nextOf(rise, set, set)[1], rise);
    Test.assertEqual(Readings.nextOf(rise, set, 23 * 3600)[0], "SUNRISE");
    // The sun sets at 00:30 and rises at 03:00.
    Test.assertEqual(Readings.nextOf(3 * 3600, 1800, 23 * 3600)[0], "SUNSET");
    Test.assertEqual(Readings.nextOf(3 * 3600, 1800, 3600)[0], "SUNRISE");
    // One or both are missing.
    Test.assertEqual(Readings.nextOf(rise, null, rise)[0], "SUNRISE");
    Test.assertEqual(Readings.nextOf(null, set, set)[0], "SUNSET");
    Test.assertEqual(Readings.nextOf(null, null, 0)[0], "SUN");
    Test.assert(Readings.nextOf(null, null, 0)[1] == null);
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
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, 25], [240, 31]]), now, 3600), 25);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, null], [240, null], [420, 31.0]]), now, 3600), 31);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, 0], [240, 31]]), now, 3600), 0);
    Test.assertEqual(Readings.newestValue(new FakeSamples([[60, null], [3600, 31]]), now, 3600), 31);
    Test.assert(Readings.newestValue(new FakeSamples([[60, null], [3601, 31]]), now, 3600) == null);
    Test.assert(Readings.newestValue(new FakeSamples([[60, null]]), now, 3600) == null);
    Test.assert(Readings.newestValue(new FakeSamples([]), now, 3600) == null);
    return true;
}

// A heart rate goes out of date sooner than stress or Body Battery.
(:test)
function oldHeartRateIsHidden(logger as Logger) as Boolean {
    var now = new Time.Moment(1000000);
    var limit = Readings.HEART_RATE_MAX_AGE;
    Test.assertEqual(Readings.newestValue(new FakeSamples([[30, null], [600, 72]]), now, limit), 72);
    Test.assert(Readings.newestValue(new FakeSamples([[30, null], [601, 72]]), now, limit) == null);
    logger.debug("now: " + Readings.heartRate());
    return true;
}

// The heart rate panel and the zone bar use one value, and so do the label and the
// time of the sun panel.
(:test)
function snapshotDoesNotChange(logger as Logger) as Boolean {
    var now = new Readings.Snapshot();
    Test.assertEqual(now.sunEvent(), now.sunEvent());
    now.heartRate = 123;
    Test.assertEqual(Readings.value(Readings.FIELD_HEART_RATE, now), 123);
    return true;
}

(:test)
function everyReadingHasText(logger as Logger) as Boolean {
    var now = new Readings.Snapshot();
    for (var field = 0; field < PanelSettings.FIELD_NAMES.size(); field++) {
        logger.debug(Readings.label(field, now) + " = " + Readings.text(field, Readings.value(field, now)));
        Test.assert(Readings.label(field, now).length() > 0);
        Test.assert(Readings.text(field, Readings.value(field, now)).length() > 0);
    }
    return true;
}

(:test)
function everyReadingHasAMenuName(logger as Logger) as Boolean {
    Test.assertEqual(PanelSettings.FIELD_NAMES.size(), 13);
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_HEART_RATE), "Heart rate");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_DISTANCE), "Distance");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_BODY_BATTERY), "Body Battery");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_TEMPERATURE), "Temperature");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_STRESS), "Stress");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_INTENSITY_MINUTES), "Intensity minutes");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_RAIN_CHANCE), "Rain chance");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_RECOVERY_TIME), "Recovery time");
    Test.assertEqual(PanelSettings.fieldName(Readings.FIELD_SUN), "Sunrise and sunset");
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
    var choices = PanelSettings.choices(PanelSettings.RIGHT_PANEL);
    var saved = PanelSettings.chosenField(PanelSettings.RIGHT_PANEL);
    var ok = choices[choices.size() - 1] == Readings.PANEL_OFF;
    for (var field = 0; field < PanelSettings.FIELD_NAMES.size(); field++) {
        var available = Readings.isAvailable(field);
        Application.Properties.setValue(PanelSettings.RIGHT_PANEL, field);
        var used = PanelSettings.chosenField(PanelSettings.RIGHT_PANEL);
        if (!available) {
            logger.debug("not on this watch: " + PanelSettings.fieldName(field));
        }
        if ((choices.indexOf(field) != -1) != available
                || used != (available ? field : Readings.FIELD_BATTERY)) {
            logger.error(PanelSettings.fieldName(field) + " is wrong");
            ok = false;
        }
    }
    Application.Properties.setValue(PanelSettings.RIGHT_PANEL, saved);
    return ok;
}

(:test)
function ringOffersOnlyItsReadings(logger as Logger) as Boolean {
    var choices = PanelSettings.choices(PanelSettings.LEFT_RING);
    var saved = PanelSettings.chosenField(PanelSettings.LEFT_RING);
    var ok = choices.indexOf(Readings.PANEL_OFF) == -1;
    var fields = PanelSettings.FIELD_NAMES.keys() as Array<Number>;
    fields.add(Readings.PANEL_OFF);
    for (var i = 0; i < fields.size(); i++) {
        var field = fields[i];
        var offered = Readings.RING_FIELDS.indexOf(field) != -1 && Readings.isAvailable(field);
        Application.Properties.setValue(PanelSettings.LEFT_RING, field);
        if ((choices.indexOf(field) != -1) != offered
                || PanelSettings.chosenField(PanelSettings.LEFT_RING) != (offered ? field : Readings.FIELD_STEPS)) {
            logger.error(PanelSettings.fieldName(field) + " is wrong");
            ok = false;
        }
    }
    Application.Properties.setValue(PanelSettings.LEFT_RING, saved);
    return ok;
}

(:test)
function ringLightsEachReading(logger as Logger) as Boolean {
    var now = new Readings.Snapshot();
    for (var i = 0; i < Readings.RING_FIELDS.size(); i++) {
        var field = Readings.RING_FIELDS[i];
        Test.assertEqual(Readings.ringSegments(field, null, now.info, 16), 0);
        var lit = Readings.ringSegments(field, Readings.value(field, now), now.info, 16);
        logger.debug(Readings.label(field, now) + " lights " + lit);
        Test.assert(lit >= 0 && lit <= 16);
    }
    Test.assertEqual(Readings.ringSegments(Readings.FIELD_RAIN_CHANCE, 50, now.info, 16), 8);
    return true;
}

(:test)
function alerts(logger as Logger) as Boolean {
    Test.assert(Readings.isAlert(Readings.FIELD_BATTERY, 20));
    Test.assert(!Readings.isAlert(Readings.FIELD_BATTERY, 21));
    Test.assert(Readings.isAlert(Readings.FIELD_BODY_BATTERY, 20));
    Test.assert(!Readings.isAlert(Readings.FIELD_BODY_BATTERY, 21));
    Test.assert(!Readings.isAlert(Readings.FIELD_BODY_BATTERY, null));
    Test.assert(Readings.isAlert(Readings.FIELD_STRESS, 76));
    Test.assert(!Readings.isAlert(Readings.FIELD_STRESS, 75));
    Test.assert(!Readings.isAlert(Readings.FIELD_RAIN_CHANCE, 100));
    // Stress 76 lights one segment more than 75, and that one is red.
    Test.assertEqual(Readings.firstRedSegment(Readings.FIELD_STRESS, 16), 12);
    Test.assertEqual(Readings.percentSegments(76, 16), 13);
    Test.assertEqual(Readings.firstRedSegment(Readings.FIELD_BATTERY, 16), 0);
    return true;
}

(:test)
function batteryIconOnlyWhenNotShown(logger as Logger) as Boolean {
    var with = [Readings.FIELD_STEPS, Readings.FIELD_BATTERY] as Array<Number>;
    var without = [Readings.FIELD_STEPS, Readings.FIELD_STRESS] as Array<Number>;
    Test.assert(Readings.needsBatteryIcon(without, 20));
    Test.assert(!Readings.needsBatteryIcon(without, 21));
    Test.assert(!Readings.needsBatteryIcon(with, 20));
    return true;
}

(:test)
function phoneIsAwayOnlyWhenLost(logger as Logger) as Boolean {
    Test.assert(Readings.isAway(System.CONNECTION_STATE_NOT_CONNECTED));
    Test.assert(!Readings.isAway(System.CONNECTION_STATE_CONNECTED));
    Test.assert(!Readings.isAway(System.CONNECTION_STATE_NOT_INITIALIZED));
    logger.debug("away now: " + Readings.phoneIsAway());
    return true;
}

(:test)
function notificationCounts(logger as Logger) as Boolean {
    Test.assert(Readings.notificationText(0) == null);
    Test.assertEqual(Readings.notificationText(1), "1");
    Test.assertEqual(Readings.notificationText(99), "99");
    Test.assertEqual(Readings.notificationText(100), "99+");
    return true;
}

(:test)
function switchesCanBeOff(logger as Logger) as Boolean {
    var switches = PanelSettings.SWITCHES;
    for (var i = 0; i < switches.size(); i++) {
        var saved = PanelSettings.isOn(switches[i]);
        Application.Properties.setValue(switches[i], false);
        var off = PanelSettings.isOn(switches[i]);
        Application.Properties.setValue(switches[i], true);
        var on = PanelSettings.isOn(switches[i]);
        Application.Properties.setValue(switches[i], saved);
        logger.debug(switches[i]);
        Test.assert(on);
        Test.assert(!off);
    }
    Test.assert(PanelSettings.isOn("NoSuchSwitch"));
    return true;
}

(:test)
function badSettingsFallBack(logger as Logger) as Boolean {
    var saved = PanelSettings.chosenField(PanelSettings.RIGHT_PANEL);
    Application.Properties.setValue(PanelSettings.RIGHT_PANEL, Readings.FIELD_DISTANCE);
    var valid = PanelSettings.chosenField(PanelSettings.RIGHT_PANEL);
    Application.Properties.setValue(PanelSettings.RIGHT_PANEL, 99);
    var invalid = PanelSettings.chosenField(PanelSettings.RIGHT_PANEL);
    Application.Properties.setValue(PanelSettings.RIGHT_PANEL, saved);
    Test.assertEqual(valid, Readings.FIELD_DISTANCE);
    Test.assertEqual(invalid, Readings.FIELD_BATTERY);
    Test.assertEqual(PanelSettings.chosenField("NoSuchPanel"), Readings.FIELD_HEART_RATE);
    return true;
}

(:test)
function panelsCanBeOff(logger as Logger) as Boolean {
    var panels = PanelSettings.PANELS;
    var saved = [] as Array<Number>;
    for (var i = 0; i < 3; i++) {
        saved.add(PanelSettings.chosenField(panels[i]));
        Application.Properties.setValue(panels[i], Readings.FIELD_STEPS + i);
    }
    var three = PanelSettings.shownFields();
    Application.Properties.setValue(PanelSettings.MIDDLE_PANEL, Readings.PANEL_OFF);
    var two = PanelSettings.shownFields();
    Application.Properties.setValue(PanelSettings.LEFT_PANEL, Readings.PANEL_OFF);
    Application.Properties.setValue(PanelSettings.RIGHT_PANEL, Readings.PANEL_OFF);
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
        "100", "1888", "100%", "96h", "20:08"] as Array<String>;
    Test.assertEqual(widest.size(), PanelSettings.FIELD_NAMES.size());
    var now = new Readings.Snapshot();
    var ok = true;
    for (var a = 0; a < PanelSettings.FIELD_NAMES.size(); a++) {
        // The sun panel says SUNRISE or SUNSET, and SUNRISE is wider.
        var name = a == Readings.FIELD_SUN ? "SUNRISE" : Readings.label(a, now);
        var label = dc.getTextWidthInPixels(name, labelFont);
        // One panel. Two panels give each the same width as one.
        var alone = (PanelLayout.widths([a] as Array<Number>)[0] - 3) * scale;
        if (dc.getTextWidthInPixels(widest[a], valueFont) > alone
                || label > alone) {
            logger.error(a + " alone: in " + alone);
            ok = false;
        }
        for (var b = 0; b < PanelSettings.FIELD_NAMES.size(); b++) {
            for (var c = 0; c < PanelSettings.FIELD_NAMES.size(); c++) {
                if (a == b || b == c || a == c) { continue; }
                var inside = (PanelLayout.widths([a, b, c] as Array<Number>)[0] - 3) * scale;
                var value = dc.getTextWidthInPixels(widest[a], valueFont);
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

// The gap at the top of the ring is 11 degrees wide on each side of 12 o'clock. It is
// narrower further down, so this looks at the lower edge of each text. The positions
// are those in drawNotifications.
(:test)
function notificationsFitTheGap(logger as Logger) as Boolean {
    var labelFont = WatchUi.loadResource(Rez.Fonts.Label) as WatchUi.FontResource;
    var dateFont = WatchUi.loadResource(Rez.Fonts.Date) as WatchUi.FontResource;
    var bitmap = Graphics.createBufferedBitmap({:width => 8, :height => 8}).get() as Graphics.BufferedBitmap;
    var dc = bitmap.getDc();
    var scale = System.getDeviceSettings().screenWidth / 260.0;
    var count = Readings.notificationText(100) as String;
    var label = dc.getTextWidthInPixels("MSG", labelFont) / scale;
    var number = dc.getTextWidthInPixels(count, dateFont) / scale;
    var slope = 2 * Math.tan(Math.toRadians(11));
    var labelRoom = (130 - 11 - 5) * slope - 4;
    var numberRoom = (130 - 25 - 5) * slope - 4;
    logger.debug("MSG " + label + " of " + labelRoom + ", " + count + " " + number + " of " + numberRoom);
    return label <= labelRoom && number <= numberRoom;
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
