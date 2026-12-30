import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class RingApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        return [new RingView()];
    }

    // Opened from the watch's own watch face menu.
    function getSettingsView() {
        return [new SettingsMenu(), new SettingsMenuDelegate()];
    }
}
