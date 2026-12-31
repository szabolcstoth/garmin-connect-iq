import Toybox.ActivityMonitor;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Layout D from design/concepts.html. Every coordinate is written for a
// 260 px screen and scaled to the watch.
class AftStationView extends WatchUi.WatchFace {

    // All of these are in the 64-colour palette of the MIP watches.
    private const BLUE = 0x0055AA;
    private const DEEP_BLUE = 0x0055FF;
    private const SKY = 0x55AAFF;
    private const NAVY = 0x000055;
    private const CYAN = 0x55AAAA;
    private const GREEN = 0x00AA00;
    private const BRIGHT = 0x00FF00;
    private const DARK_GREEN = 0x005500;
    private const RED = 0xFF0000;
    private const DEEP_RED = 0xAA0000;

    private const DESIGN_SIZE = 260.0;
    private const RING_SEGMENTS = 16;
    private const PANEL_GAP = 4;

    // Without panels, the time moves down to the middle of the screen with the
    // date, and the zone bar and strikes move up to follow it.
    // 20 brings the time from 110 to 130, half of the design size. 35 keeps the
    // zone bar 8 below the frame above it, as it is below the panels.
    private const NO_PANELS_DOWN = 20;
    private const NO_PANELS_UP = 35;

    private const CENTERED = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

    private const DAYS = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"] as Array<String>;
    private const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
        "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"] as Array<String>;

    private var _scale as Float = 1.0;
    private var _asleep as Boolean = false;
    private var _timeFont as FontResource;
    private var _dateFont as FontResource;
    private var _valueFont as FontResource;
    private var _labelFont as FontResource;

    function initialize() {
        WatchFace.initialize();
        _timeFont = WatchUi.loadResource(Rez.Fonts.Time) as FontResource;
        _dateFont = WatchUi.loadResource(Rez.Fonts.Date) as FontResource;
        _valueFont = WatchUi.loadResource(Rez.Fonts.Value) as FontResource;
        _labelFont = WatchUi.loadResource(Rez.Fonts.Label) as FontResource;
    }

    function onLayout(dc as Dc) as Void {
        _scale = dc.getWidth() / DESIGN_SIZE;
    }

    function onEnterSleep() as Void {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        dc.setAntiAlias(true);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var fields = PanelSettings.shownFields();
        var down = fields.size() == 0 ? NO_PANELS_DOWN : 0;
        var up = fields.size() == 0 ? NO_PANELS_UP : 0;

        if (_asleep && System.getDeviceSettings().requiresBurnInProtection) {
            drawAlwaysOn(dc, down);
            return;
        }

        var info = ActivityMonitor.getInfo();
        var left = PanelSettings.chosenField("LeftRing");
        var right = PanelSettings.chosenField("RightRing");

        // Both sides start at the bottom.
        drawRingSide(dc, left, info, 191, 10, GREEN, DARK_GREEN);
        drawRingSide(dc, right, info, 161, -10, SKY, NAVY);
        drawStatusIcons(dc,
            Readings.needsBatteryIcon([left, right].addAll(fields), Readings.battery()),
            Readings.phoneIsAway());
        if (PanelSettings.showsNotifications()) {
            drawNotifications(dc,
                Readings.notificationText(System.getDeviceSettings().notificationCount));
        }

        drawFrame(dc, 69, 36 + down, 122, 28, 14, BLUE);
        drawText(dc, 130, 50 + down, _dateFont, dateText(), BRIGHT);
        drawFrame(dc, 27, 71 + down, 206, 78, 20, BLUE);
        drawText(dc, 130, 110 + down, _timeFont, timeText(), BRIGHT);
        if (!System.getDeviceSettings().is24Hour) {
            drawText(dc, 130, 138 + down, _labelFont,
                Readings.halfOfDay(System.getClockTime().hour), CYAN);
        }

        drawPanels(dc, fields, info);
        drawZones(dc, 212 - up, Readings.currentZone());
        drawStrikes(dc, 226 - up, Readings.moveStrikes(info.moveBarLevel));
    }

    // AMOLED watches may light only a few pixels while asleep, and not the
    // same ones for long, so this moves a little every minute. `down` keeps the
    // time where it is on the normal screen.
    private function drawAlwaysOn(dc as Dc, down as Number) as Void {
        var offset = AlwaysOn.offset(Time.now().value() / 60);
        var x = 130 + offset[0] / _scale;
        var y = down + offset[1] / _scale;
        drawText(dc, x, 110 + y, _timeFont, timeText(), GREEN);
        drawText(dc, x, 155 + y, _dateFont, dateText(), GREEN);
    }

    // The first segment starts at `angle`, and each next one is `step` further.
    private function drawRingSide(dc as Dc, field as Number, info as ActivityMonitor.Info,
            angle as Number, step as Number, litColor as Number, unlitColor as Number) as Void {
        var value = Readings.value(field, info);
        var lit = Readings.ringSegments(field, value, info, RING_SEGMENTS);
        var firstRed = Readings.isAlert(field, value)
            ? Readings.firstRedSegment(field, RING_SEGMENTS) : RING_SEGMENTS;
        dc.setPenWidth(px(12));
        for (var i = 0; i < RING_SEGMENTS; i++) {
            var color = i >= lit ? unlitColor : (i >= firstRed ? RED : litColor);
            drawSegment(dc, angle + i * step, color);
        }
    }

    // The number of notifications in the gap at the top of the ring.
    private function drawNotifications(dc as Dc, count as String?) as Void {
        if (count != null) {
            drawText(dc, 130, 11, _labelFont, "MSG", CYAN);
            drawText(dc, 130, 25, _dateFont, count, BRIGHT);
        }
    }

    // The gap at the bottom of the ring has room for both icons next to each other.
    // One alone is in the middle.
    private function drawStatusIcons(dc as Dc, battery as Boolean, phone as Boolean) as Void {
        if (battery) {
            drawBatteryIcon(dc, phone ? 111 : 119);
        }
        if (phone) {
            drawPhoneIcon(dc, battery ? 138 : 125);
        }
    }

    // A nearly empty battery, 22 wide.
    private function drawBatteryIcon(dc as Dc, x as Number) as Void {
        dc.setColor(RED, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(2));
        dc.drawRoundedRectangle(px(x), px(240), px(19), px(11), px(2));
        dc.fillRectangle(px(x + 20), px(243), px(2), px(5));
        dc.fillRectangle(px(x + 3), px(243), px(3), px(5));
    }

    // A crossed-out phone, 11 wide. The wide black line keeps the stroke apart from it.
    private function drawPhoneIcon(dc as Dc, x as Number) as Void {
        dc.setColor(SKY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(2));
        dc.drawRoundedRectangle(px(x + 1), px(238), px(9), px(15), px(2));
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(5));
        dc.drawLine(px(x), px(251), px(x + 11), px(240));
        dc.setColor(SKY, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(px(2));
        dc.drawLine(px(x), px(251), px(x + 11), px(240));
    }

    // An 8 degree piece of the ring, starting `angle` degrees clockwise from
    // 12 o'clock. drawArc counts anticlockwise from 3 o'clock.
    private function drawSegment(dc as Dc, angle as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(dc.getWidth() / 2, dc.getHeight() / 2, px(123), Graphics.ARC_CLOCKWISE,
            (450 - angle) % 360, (442 - angle) % 360);
    }

    private function drawPanels(dc as Dc, fields as Array<Number>,
            info as ActivityMonitor.Info) as Void {
        var widths = PanelLayout.widths(fields);
        var rowWidth = PANEL_GAP * (fields.size() - 1);
        for (var i = 0; i < widths.size(); i++) {
            rowWidth += widths[i];
        }
        var left = 130 - rowWidth / 2.0;

        for (var i = 0; i < fields.size(); i++) {
            var field = fields[i];
            var center = left + widths[i] / 2.0;
            var value = Readings.value(field, info);
            var color = BRIGHT;
            if (Readings.isAlert(field, value)) {
                color = RED;
            } else if (field == Readings.FIELD_BATTERY || field == Readings.FIELD_BODY_BATTERY) {
                color = SKY;
            }
            drawFrame(dc, left, 156, widths[i], 48, 13, BLUE);
            drawText(dc, center, 169, _labelFont, Readings.label(field), CYAN);
            drawText(dc, center, 188, _valueFont, Readings.text(field, value), color);
            left += widths[i] + PANEL_GAP;
        }
    }

    private function drawZones(dc as Dc, y as Number, zone as Number) as Void {
        for (var i = 0; i < 5; i++) {
            var lit = i < zone;
            var color = lit ? (i % 2 == 0 ? DEEP_BLUE : GREEN) : NAVY;
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(px(74 + i * 23), px(y), px(20), px(9), px(3));
        }
    }

    // The row stays empty until the watch asks the wearer to move.
    private function drawStrikes(dc as Dc, y as Number, strikes as Number) as Void {
        if (strikes == 0) {
            return;
        }
        for (var i = 0; i < 3; i++) {
            dc.setColor(i < strikes ? DEEP_RED : NAVY, Graphics.COLOR_TRANSPARENT);
            dc.fillRoundedRectangle(px(84 + i * 32), px(y), px(28), px(7), px(3));
        }
    }

    private function drawFrame(dc as Dc, x as Numeric, y as Number, width as Number,
            height as Number, radius as Number, color as Number) as Void {
        dc.setPenWidth(px(3));
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(px(x), px(y), px(width), px(height), px(radius));
    }

    private function drawText(dc as Dc, x as Numeric, y as Numeric, font as FontResource,
            text as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(px(x), px(y), font, text, CENTERED);
    }

    private function px(value as Numeric) as Number {
        return Math.round(value * _scale).toNumber();
    }

    private function timeText() as String {
        var clock = System.getClockTime();
        return Readings.formatClock(clock.hour, clock.min, System.getDeviceSettings().is24Hour);
    }

    private function dateText() as String {
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        return DAYS[(today.day_of_week as Number) - 1] + " " + today.day + " "
            + MONTHS[(today.month as Number) - 1];
    }
}
