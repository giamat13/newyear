using Toybox.Application;
using Toybox.WatchUi;

class NewYearApp extends Application.AppBase {
    private var _view;
    function initialize() {
        AppBase.initialize();
    }

    function onStart(state) {
        Telemetry.send("open");
    }

    function getInitialView() {
        _view = new NewYearView();
        return [_view, new NewYearDelegate(_view)];
    }

    function onSettingsChanged() {
        if (_view != null) {
            _view.refreshDesign();
        }
    }
}
