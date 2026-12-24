import Toybox.Lang;

module PanelLayout {

    // Shares `total` between the panels by how long each reading can get, so
    // a five-digit step count fits in whichever panel it is placed.
    function widths(fields as Array<Number>, total as Number) as Array<Number> {
        var sum = 0;
        for (var i = 0; i < fields.size(); i++) {
            sum += weight(fields[i]);
        }
        var result = [] as Array<Number>;
        var used = 0;
        for (var i = 0; i < fields.size() - 1; i++) {
            var width = weight(fields[i]) * total / sum;
            result.add(width);
            used += width;
        }
        result.add(total - used);
        return result;
    }

    function weight(field as Number) as Number {
        switch (field) {
            case Readings.FIELD_STEPS: return 64;
            case Readings.FIELD_BATTERY: return 56;
            case Readings.FIELD_CALORIES: return 54;
            case Readings.FIELD_DISTANCE: return 54;
            case Readings.FIELD_FLOORS: return 54;
        }
        return 46;
    }
}
