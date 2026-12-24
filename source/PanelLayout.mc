import Toybox.Lang;

module PanelLayout {

    // Gives each panel the room its longest reading needs and shares what is
    // left of `total` equally, so a five-digit step count fits in any panel.
    function widths(fields as Array<Number>, total as Number) as Array<Number> {
        var spare = total;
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
        result.add(total - used);
        return result;
    }

    // Widest text of each reading or its label, on a 260 px screen.
    function textWidth(field as Number) as Number {
        switch (field) {
            case Readings.FIELD_STEPS: return 62;
            case Readings.FIELD_BATTERY: return 49;
            case Readings.FIELD_CALORIES: return 50;
            case Readings.FIELD_DISTANCE: return 43;
            case Readings.FIELD_FLOORS: return 44;
        }
        return 33;
    }
}
