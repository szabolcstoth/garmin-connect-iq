import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class AftStationApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new AftStationView()];
    }

    // Opened from the watch face list on the watch.
    function getSettingsView() as [Views] or [Views, InputDelegates] or Null {
        return [PanelSettings.panelMenu(), new PanelMenuDelegate()];
    }

    // Called when the panels are changed in the Garmin Connect app.
    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }
}
