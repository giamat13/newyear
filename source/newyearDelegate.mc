using Toybox.WatchUi;

class NewYearDelegate extends WatchUi.BehaviorDelegate {
    private var _view;

    function initialize(view) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onMenu() {
        _view.phone();
        return true;
    }

    // Let the raw event distinguish a physical START from a touch mapped to SELECT.
    function onSelect() {
        return false;
    }

    function onKey(event) {
        var key = event.getKey();
        if (key == WatchUi.KEY_UP) {
            Design.open();
            return true;
        }
        if (key == WatchUi.KEY_ENTER) {
            _view.launch();
            return true;
        }
        if (key == WatchUi.KEY_DOWN) {
            _view.phone();
            return true;
        }
        return false;
    }

    function onTap(event) {
        _view.tap(event.getCoordinates());
        return true;
    }

    function onHold(event) {
        Design.open();
        return true;
    }

    function onDrag(event) {
        _view.drag(event.getCoordinates());
        return true;
    }

    function onBack() {
        return _view.dismiss();
    }
}
