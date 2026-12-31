import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Settings menu on the watch. It changes the same properties as the settings
// in the phone app, which are not available for faces copied over by USB.
module PanelSettings {

    // The names of the settings. tools/make_settings.py reads these, the lists and the
    // defaults, and generates properties.xml and the phone settings from them.
    const LEFT_PANEL = "LeftPanel";
    const MIDDLE_PANEL = "MiddlePanel";
    const RIGHT_PANEL = "RightPanel";
    const LEFT_RING = "LeftRing";
    const RIGHT_RING = "RightRing";
    const NOTIFICATIONS = "Notifications";
    const PHONE_CONNECTION = "PhoneConnection";

    const PANELS = [LEFT_PANEL, MIDDLE_PANEL, RIGHT_PANEL] as Array<String>;
    const RINGS = [LEFT_RING, RIGHT_RING] as Array<String>;
    const SWITCHES = [NOTIFICATIONS, PHONE_CONNECTION] as Array<String>; // on by default

    // Every reading needs an entry here.
    const FIELD_NAMES = {
        Readings.FIELD_HEART_RATE => Rez.Strings.HeartRate,
        Readings.FIELD_STEPS => Rez.Strings.Steps,
        Readings.FIELD_BATTERY => Rez.Strings.Battery,
        Readings.FIELD_CALORIES => Rez.Strings.Calories,
        Readings.FIELD_DISTANCE => Rez.Strings.Distance,
        Readings.FIELD_FLOORS => Rez.Strings.Floors,
        Readings.FIELD_BODY_BATTERY => Rez.Strings.BodyBattery,
        Readings.FIELD_TEMPERATURE => Rez.Strings.Temperature,
        Readings.FIELD_STRESS => Rez.Strings.Stress,
        Readings.FIELD_INTENSITY_MINUTES => Rez.Strings.IntensityMinutes,
        Readings.FIELD_RAIN_CHANCE => Rez.Strings.RainChance,
        Readings.FIELD_RECOVERY_TIME => Rez.Strings.RecoveryTime,
        Readings.FIELD_SUN => Rez.Strings.Sun
    } as Dictionary<Number, ResourceId>;

    const DEFAULTS = {
        LEFT_PANEL => Readings.FIELD_HEART_RATE,
        MIDDLE_PANEL => Readings.FIELD_STEPS,
        RIGHT_PANEL => Readings.FIELD_BATTERY,
        LEFT_RING => Readings.FIELD_STEPS,
        RIGHT_RING => Readings.FIELD_BATTERY
    } as Dictionary<String, Number>;

    // The reading chosen for a panel or a side of the ring, or its default if the
    // stored setting is missing or invalid, so that a bad setting cannot crash the
    // watch face.
    function chosenField(property as String) as Number {
        try {
            var field = Application.Properties.getValue(property);
            if (field instanceof Number && isChoice(property, field)) {
                return field;
            }
        } catch (e) {
        }
        var fallback = DEFAULTS[property];
        return fallback == null ? Readings.FIELD_HEART_RATE : fallback;
    }

    // Whether one of the SWITCHES is on. It is, unless it was turned off.
    function isOn(property as String) as Boolean {
        try {
            var chosen = Application.Properties.getValue(property);
            if (chosen instanceof Boolean) {
                return chosen;
            }
        } catch (e) {
        }
        return true;
    }

    // A side of the ring cannot be off, and shows only some of the readings.
    function isChoice(property as String, field as Number) as Boolean {
        var known = RINGS.indexOf(property) != -1 ? Readings.RING_FIELDS.indexOf(field) != -1
            : field == Readings.PANEL_OFF || FIELD_NAMES.hasKey(field);
        return known && Readings.isAvailable(field);
    }

    // The readings to show in the panels from left to right, without the panels that are off.
    function shownFields() as Array<Number> {
        var fields = [] as Array<Number>;
        for (var i = 0; i < PANELS.size(); i++) {
            var field = chosenField(PANELS[i]);
            if (field != Readings.PANEL_OFF) {
                fields.add(field);
            }
        }
        return fields;
    }

    function fieldName(field as Number) as String {
        var name = field == Readings.PANEL_OFF ? Rez.Strings.Off : FIELD_NAMES[field] as ResourceId;
        return WatchUi.loadResource(name) as String;
    }

    function panelItem(name as ResourceId, property as String) as MenuItem {
        return new WatchUi.MenuItem(WatchUi.loadResource(name) as String,
            fieldName(chosenField(property)), property, null);
    }

    function switchItem(name as ResourceId, property as String) as ToggleMenuItem {
        return new WatchUi.ToggleMenuItem(WatchUi.loadResource(name) as String,
            null, property, isOn(property), null);
    }

    function panelMenu() as Menu2 {
        var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.AppName) as String});
        menu.addItem(panelItem(Rez.Strings.LeftPanel, LEFT_PANEL));
        menu.addItem(panelItem(Rez.Strings.MiddlePanel, MIDDLE_PANEL));
        menu.addItem(panelItem(Rez.Strings.RightPanel, RIGHT_PANEL));
        menu.addItem(panelItem(Rez.Strings.LeftRing, LEFT_RING));
        menu.addItem(panelItem(Rez.Strings.RightRing, RIGHT_RING));
        menu.addItem(switchItem(Rez.Strings.Notifications, NOTIFICATIONS));
        menu.addItem(switchItem(Rez.Strings.PhoneConnection, PHONE_CONNECTION));
        return menu;
    }

    function fieldMenu(panel as MenuItem) as Menu2 {
        var menu = new WatchUi.Menu2({:title => panel.getLabel()});
        var property = panel.getId() as String;
        var fields = choices(property);
        for (var i = 0; i < fields.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(fieldName(fields[i]), null, fields[i], null));
        }
        menu.setFocus(fields.indexOf(chosenField(property)));
        return menu;
    }

    // What this setting offers on this watch, with "Off" at the end for a panel.
    function choices(property as String) as Array<Number> {
        var fields = [] as Array<Number>;
        for (var field = 0; field < FIELD_NAMES.size(); field++) {
            if (isChoice(property, field)) {
                fields.add(field);
            }
        }
        if (isChoice(property, Readings.PANEL_OFF)) {
            fields.add(Readings.PANEL_OFF);
        }
        return fields;
    }
}

// Opens the list of readings for the chosen panel or side of the ring, or saves a switch.
class PanelMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        if (item instanceof WatchUi.ToggleMenuItem) {
            Application.Properties.setValue(item.getId() as String, item.isEnabled());
            return;
        }
        WatchUi.pushView(PanelSettings.fieldMenu(item), new FieldMenuDelegate(item),
            WatchUi.SLIDE_LEFT);
    }
}

// Saves the chosen reading and returns to the first menu.
class FieldMenuDelegate extends WatchUi.Menu2InputDelegate {

    private var _panel as MenuItem;

    function initialize(panel as MenuItem) {
        Menu2InputDelegate.initialize();
        _panel = panel;
    }

    function onSelect(item as MenuItem) as Void {
        var field = item.getId() as Number;
        Application.Properties.setValue(_panel.getId() as String, field);
        _panel.setSubLabel(PanelSettings.fieldName(field));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
