using Toybox.Application;
using Toybox.WatchUi;

class NewYearApp extends Application.AppBase {
    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() {
        var view = new NewYearView();
        return [view, new NewYearDelegate(view)];
    }
}
