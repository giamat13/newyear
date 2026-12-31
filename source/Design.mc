using Toybox.Application;
using Toybox.WatchUi;

// The app settings list and the watch menu share a single persisted value.
module Design {
    function isNeon() {
        if (Application has :Properties) {
            return Application.Properties.getValue("design") == 1;
        }
        return Application.getApp().getProperty("design") == 1;
    }

    function save(neon) {
        var value = neon ? 1 : 0;
        if (Application has :Properties) {
            Application.Properties.setValue("design", value);
        } else {
            Application.getApp().setProperty("design", value);
        }
        Application.getApp().onSettingsChanged();
        Telemetry.send("design");
    }

    function url(neon) {
        return neon ? "https://2026.newyear.giamat13.com/" : "https://newyear.giamat13.com/";
    }

    function open() {
        var menu = new WatchUi.Menu();
        var active = isNeon();
        menu.setTitle(WatchUi.loadResource(Rez.Strings.DesignTitle));
        menu.addItem((active ? "" : "* ") + WatchUi.loadResource(Rez.Strings.DesignNormal), :normal);
        menu.addItem((active ? "* " : "") + WatchUi.loadResource(Rez.Strings.Design2026), :neon);
        WatchUi.pushView(menu, new DesignDelegate(), WatchUi.SLIDE_UP);
    }
}

class DesignDelegate extends WatchUi.MenuInputDelegate {
    function initialize() {
        MenuInputDelegate.initialize();
    }

    function onMenuItem(item) {
        if (item == :normal || item == :neon) {
            Design.save(item == :neon);
        }
    }
}
