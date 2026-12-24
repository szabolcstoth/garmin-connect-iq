import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class TosConsoleApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        return [new TosConsoleView()];
    }

    // Called when the panels are changed in the Garmin Connect app.
    function onSettingsChanged() as Void {
        WatchUi.requestUpdate();
    }
}
