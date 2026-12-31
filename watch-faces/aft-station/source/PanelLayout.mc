import Toybox.Lang;

module PanelLayout {

    // Three panels together, without the gaps. Steps, battery and a sun time need
    // all of it. A wider row would come too close to the ring.
    const ROW_WIDTH = 178;

    // Room around the text when there are only one or two panels.
    const PADDING = 12;

    // Gives each panel the room its longest reading needs. Three panels share
    // what is left of the row equally, so a five-digit step count fits in any
    // of them. Fewer panels stay about that size instead of filling the row.
    function widths(fields as Array<Number>) as Array<Number> {
        if (fields.size() < 3) {
            var few = [] as Array<Number>;
            for (var i = 0; i < fields.size(); i++) {
                few.add(textWidth(fields[i]) + PADDING);
            }
            return few;
        }
        var spare = ROW_WIDTH;
        for (var i = 0; i < fields.size(); i++) {
            spare -= textWidth(fields[i]);
        }
        var result = [] as Array<Number>;
        var used = 0;
        for (var i = 0; i < fields.size() - 1; i++) {
            var width = textWidth(fields[i]) + spare / fields.size();
            result.add(width);
            used += width;
        }
        result.add(ROW_WIDTH - used);
        return result;
    }

    // Widest text of each reading or its label, on a 260 px screen. Heart rate
    // gets 5 px extra: it often has three digits, which looked cramped.
    function textWidth(field as Number) as Number {
        switch (field) {
            case Readings.FIELD_HEART_RATE: return 41;
            case Readings.FIELD_STEPS: return 61;
            case Readings.FIELD_BATTERY: return 52;
            case Readings.FIELD_CALORIES: return 49;
            case Readings.FIELD_DISTANCE: return 43;
            case Readings.FIELD_FLOORS: return 43;
            case Readings.FIELD_TEMPERATURE: return 43;
            case Readings.FIELD_STRESS: return 43;
            case Readings.FIELD_INTENSITY_MINUTES: return 49;
            case Readings.FIELD_RAIN_CHANCE: return 52;
            case Readings.FIELD_RECOVERY_TIME: return 38;
            case Readings.FIELD_SUN: return 55;
        }
        return 36;
    }
}
