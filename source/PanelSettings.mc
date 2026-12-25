import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Settings menu on the watch. It changes the same properties as the settings
// in the phone app, which are not available for faces copied over by USB.
module PanelSettings {

    // In the order of the Readings.FIELD_* constants.
    const FIELD_NAMES = [
        Rez.Strings.HeartRate, Rez.Strings.Steps, Rez.Strings.Battery, Rez.Strings.Calories,
        Rez.Strings.Distance, Rez.Strings.Floors, Rez.Strings.BodyBattery
    ] as Array<ResourceId>;

    function fieldName(field as Number) as String {
        return WatchUi.loadResource(FIELD_NAMES[field]) as String;
    }

    function panelItem(name as ResourceId, property as String) as MenuItem {
        var field = Application.Properties.getValue(property) as Number;
        return new WatchUi.MenuItem(WatchUi.loadResource(name) as String, fieldName(field),
            property, null);
    }

    function panelMenu() as Menu2 {
        var menu = new WatchUi.Menu2({:title => WatchUi.loadResource(Rez.Strings.AppName) as String});
        menu.addItem(panelItem(Rez.Strings.LeftPanel, "LeftPanel"));
        menu.addItem(panelItem(Rez.Strings.MiddlePanel, "MiddlePanel"));
        menu.addItem(panelItem(Rez.Strings.RightPanel, "RightPanel"));
        return menu;
    }

    function fieldMenu(panel as MenuItem) as Menu2 {
        var menu = new WatchUi.Menu2({:title => panel.getLabel()});
        for (var field = 0; field < FIELD_NAMES.size(); field++) {
            menu.addItem(new WatchUi.MenuItem(fieldName(field), null, field, null));
        }
        menu.setFocus(Application.Properties.getValue(panel.getId() as String) as Number);
        return menu;
    }
}

// Opens the list of readings for the chosen panel.
class PanelMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        WatchUi.pushView(PanelSettings.fieldMenu(item), new FieldMenuDelegate(item),
            WatchUi.SLIDE_LEFT);
    }
}

// Saves the chosen reading and returns to the list of panels.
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
