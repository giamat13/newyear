using Toybox.Application;
using Toybox.Communications;
using Toybox.Math;
using Toybox.Lang;
using Toybox.PersistedContent;
using Toybox.System;
using Toybox.Time;

// Anonymous usage events: name, design, watch model and a random install number. Sent through the phone, dropped without one.
module Telemetry {
    function send(event) {
        var device = System.getDeviceSettings();
        if (!(Communications has :makeWebRequest) || !device.phoneConnected) { return; }
        try {
            Communications.makeWebRequest("https://newyear.giamat13.com/watch",
                { "e" => event, "d" => Design.isNeon() ? "2026" : "normal",
                  "i" => installId(),
                  "m" => device has :partNumber ? device.partNumber : "" },
                { :method => Communications.HTTP_REQUEST_METHOD_POST },
                new Lang.Method(Telemetry, :done));
        } catch (e) {
            // Analytics must never interrupt the celebration.
        }
    }

    // Random, made on first use, so one watch counts as one visitor.
    function installId() {
        var app = Application.getApp();
        var id = Application has :Storage ? Application.Storage.getValue("id") : app.getProperty("id");
        if (id == null) {
            Math.srand(System.getTimer() + Time.now().value());
            id = Math.rand().toString() + "." + Time.now().value().toString();
            if (Application has :Storage) {
                Application.Storage.setValue("id", id);
            } else {
                app.setProperty("id", id);
            }
        }
        return id;
    }

    function done(code as Lang.Number, data as Null or Lang.ByteArray or Lang.Dictionary or Lang.String or PersistedContent.Iterator) as Void {
    }
}
