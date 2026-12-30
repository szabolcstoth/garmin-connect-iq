import Toybox.Lang;
import Toybox.Math;

// Where the always-on text goes each minute. AMOLED pixels wear out when they
// stay lit, so the text follows a small circle around its normal position.
// Compared over a day, this kept single pixels lit for less time than moving
// along a line or a grid with the same step.
module AlwaysOn {

    // Real pixels, not scaled to the screen: Garmin advises moving up to four
    // pixels a minute, whatever the size. 19 steps around this circle do that.
    const RADIUS = 12;
    const STEPS = 19;

    // Pixels to the right and down from the normal position. Counting minutes
    // since 1970 instead of in the hour avoids a jump at every full hour.
    function offset(minute as Number) as [Number, Number] {
        var angle = 2 * Math.PI * (minute % STEPS) / STEPS;
        return [
            Math.round(RADIUS * Math.sin(angle)).toNumber(),
            Math.round(-RADIUS * Math.cos(angle)).toNumber()
        ];
    }
}
