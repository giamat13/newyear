using Toybox.Communications;
using Toybox.Math;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.Timer;
using Toybox.WatchUi;

class NewYearView extends WatchUi.View {
    private var _clock = new Countdown();
    private var _art = new Artwork();
    private var _fx = new Fireworks();
    private var _timer = new Timer.Timer();
    private var _w, _h, _mono;
    private var _qr = false;
    private var _neon = false;
    private var _active = false;
    private var _previous = -1;
    private var _auto = 0;
    private var _drag = 0;
    private var _interval = 0;
    private var _counted = false;

    function initialize() {
        View.initialize();
    }

    function onLayout(dc) {
        _w = dc.getWidth();
        _h = dc.getHeight();
        _mono = _w == 176 || _w == 163 || _w == 166;
    }

    function onShow() {
        refreshDesign();
        _previous = -1;
        _clock.update();
        schedule(_qr ? 0 : 250);
    }

    function refreshDesign() {
        var next = Design.isNeon();
        if (_neon != next) {
            _neon = next;
            _art.setDesign(next);
            _fx.clear();
            _active = false;
            _previous = -1;
            WatchUi.requestUpdate();
        }
    }

    function onHide() {
        schedule(0);
        _fx.clear();
        _active = false;
        _art.release();
    }

    private function schedule(ms) {
        if (ms == _interval) { return; }
        if (_interval != 0) { _timer.stop(); }
        _interval = ms;
        if (ms != 0) { _timer.start(method(:tick), ms, true); }
    }

    function tick() {
        if (_qr) { return; }
        _clock.update();
        if (_active || _previous != _clock.remaining) {
            WatchUi.requestUpdate();
        }
    }

    function phone() {
        if (dismiss()) { return; }
        _qr = true;
        _active = false;
        _fx.clear();
        schedule(0);
        WatchUi.requestUpdate();
        Telemetry.send("phone");
        // A paired phone still needs the user's approval. The QR works offline.
        if ((Communications has :openWebPage) && System.getDeviceSettings().phoneConnected) {
            try {
                Communications.openWebPage(Design.url(_neon) + "?ref=garmin", null, null);
            } catch (e) {
                // A lost Bluetooth link should not interrupt the QR screen.
            }
        }
    }

    function dismiss() {
        if (!_qr) { return false; }
        _qr = false;
        _clock.update();
        schedule(250);
        WatchUi.requestUpdate();
        return true;
    }

    function launch() {
        if (!dismiss()) {
            spark(_w*(20+Math.rand()%61)/100, _h*(15+Math.rand()%40)/100, 23);
        }
    }

    function tap(xy) {
        if (dismiss()) { return; }
        var half = _w * (_w < 200 ? 28 : 25) / 100;
        var center = _neon ? (_mono ? 832 : 821) : (_mono ? 815 : 862);
        var delta = xy[1] - _h*center/1000;
        if (xy[0] >= _w/2-half && xy[0] <= _w/2+half && delta >= -_h/11 && delta <= _h/11) {
            phone();
        } else {
            spark(xy[0],xy[1],23);
        }
    }

    function drag(xy) {
        var now = System.getTimer();
        if (!_qr && (now - _drag >= 100 || now < _drag)) {
            _drag = now;
            spark(xy[0],xy[1],8);
        }
    }

    private function spark(x,y,size) {
        _fx.burst(x,y,_w*size/100, Math.rand()%4 == 0);
        _active = true;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        if (_qr) {
            _art.phone(dc);
            return;
        }
        var seconds = _clock.remaining;
        var now = System.getTimer();
        if (seconds > 0 && seconds <= 10 && seconds != _previous) {
            _fx.burst(_w*(seconds%2 == 0 ? 85 : 15)/100, _h*38/100, _w*16/100, false);
        }
        if (seconds == 0 && (_previous != 0 || now-_auto >= 420 || now<_auto)) {
            _auto = now;
            _fx.burst(_w*(Math.rand()%2 == 0 ? 18 : 82)/100,
                      _h*(15+Math.rand()%49)/100, _w*(12+Math.rand()%11)/100, Math.rand()%3 == 0);
        }
        if (seconds == 0 && !_counted) {
            // Count only those here as the year turned, not later visits on January 1.
            _counted = true;
            var t = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
            if (t.month == 1 && t.day == 1 && t.hour == 0 && t.min == 0) { Telemetry.send("midnight"); }
        }
        _previous = seconds;
        _art.paint(dc, _clock.year, seconds, _mono);
        if (_neon && seconds == 0 && !_mono) {
            _fx.confetti(dc, now);
        }
        _active = _fx.draw(dc, _mono, _neon);
        schedule(_active ? (_w >= 320 ? 66 : 100) : 250);
    }
}
