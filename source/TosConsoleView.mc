import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// Placeholder face that proves the toolchain works. The design comes later.
class TosConsoleView extends WatchUi.WatchFace {

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        var centerX = dc.getWidth() / 2;
        var height = dc.getHeight();
        var clock = System.getClockTime();
        var today = Gregorian.info(Time.now(), Time.FORMAT_MEDIUM);
        var justify = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;

        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        dc.setColor(0x00AAFF, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.45, Graphics.FONT_NUMBER_HOT,
            clock.hour.format("%02d") + ":" + clock.min.format("%02d"), justify);

        dc.setColor(0x55FFAA, Graphics.COLOR_TRANSPARENT);
        dc.drawText(centerX, height * 0.72, Graphics.FONT_SMALL,
            Lang.format("$1$ $2$ $3$", [today.day_of_week, today.day, today.month]), justify);
    }
}
