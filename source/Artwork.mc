using Toybox.WatchUi;

// Load just the current scene, even on old devices where RAM is limited to 64 KB.
class Artwork {
    const TICKS = [Rez.Drawables.Tick0, Rez.Drawables.Tick1, Rez.Drawables.Tick2,
        Rez.Drawables.Tick3, Rez.Drawables.Tick4, Rez.Drawables.Tick5, Rez.Drawables.Tick6,
        Rez.Drawables.Tick7, Rez.Drawables.Tick8, Rez.Drawables.Tick9];
    const YEARS = [Rez.Drawables.Year0, Rez.Drawables.Year1, Rez.Drawables.Year2,
        Rez.Drawables.Year3, Rez.Drawables.Year4, Rez.Drawables.Year5, Rez.Drawables.Year6,
        Rez.Drawables.Year7, Rez.Drawables.Year8, Rez.Drawables.Year9];
    const BIG = [Rez.Drawables.Big0, Rez.Drawables.Big1, Rez.Drawables.Big2,
        Rez.Drawables.Big3, Rez.Drawables.Big4, Rez.Drawables.Big5, Rez.Drawables.Big6,
        Rez.Drawables.Big7, Rez.Drawables.Big8, Rez.Drawables.Big9];

    private var _sky, _id, _digits, _years, _last, _big, _ten;

    function release() {
        _id = null;
        _sky = null;
        _digits = null;
        _years = null;
        _big = null;
        _ten = null;
        _last = null;
    }

    private function scene(dc, id) {
        if (_id != id) {
            release();
            _id = id;
            _sky = WatchUi.loadResource(id);
        }
        dc.drawBitmap(0, 0, _sky);
    }

    function phone(dc) {
        scene(dc, Rez.Drawables.Phone);
    }

    private function centered(dc, bitmap, x, y) {
        dc.drawBitmap(x - bitmap.getWidth()/2, y - bitmap.getHeight()/2, bitmap);
    }

    private function number(dc, value, places, x, y, pitch, cache, ids) {
        for (var i = 0; i < places; ++i) {
            var digit = value % 10;
            if (cache[digit] == null) {
                cache[digit] = WatchUi.loadResource(ids[digit]);
            }
            centered(dc, cache[digit], x + (places - 1 - 2*i)*pitch/2, y);
            value /= 10;
        }
    }

    function paint(dc, year, seconds, mono) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = mono ? w*332/1000 : w/2;
        if (seconds > 0 && seconds <= 10) {
            scene(dc, Rez.Drawables.FinalSky);
            if (_last != seconds) {
                _last = seconds;
                _big = null;
                _ten = null;
                _big = WatchUi.loadResource(BIG[seconds % 10]);
                if (seconds == 10) {
                    _ten = WatchUi.loadResource(BIG[1]);
                }
            }
            var offset = seconds == 10 ? _big.getWidth()/2 : 0;
            var cy = mono ? h*35/100 : h*405/1000;
            centered(dc, _big, cx + offset, cy);
            if (_ten != null) {
                centered(dc, _ten, cx - offset, cy);
            }
            return;
        }
        var party = seconds == 0;
        scene(dc, party ? Rez.Drawables.Celebration : Rez.Drawables.Sky);
        if (_years == null) { _years = new [10]; }
        var yy = mono ? (party ? 320 : 277) : (party ? 426 : 337);
        var pitch = (w * (mono ? 1175 : 1575) + 5000) / 10000;
        number(dc, year, 4, cx, (h*yy+500)/1000, pitch, _years, YEARS);
        if (party) { return; }

        if (_digits == null) { _digits = new [10]; }
        var gap = mono ? 232 : 211;
        var step = (w * 64 + 500) / 1000;
        if (step > h*78/1000) { step = h*78/1000; }
        var y = (h*518 + 500)/1000;
        var days = seconds / 86400;
        for (var i=0; i<4; ++i) {
            var v = days;
            if (i == 1) { v = seconds / 3600 % 24; }
            if (i == 2) { v = seconds / 60 % 60; }
            if (i == 3) { v = seconds % 60; }
            var x = (w*(1000 + (2*i-3)*gap)+1000)/2000;
            number(dc, v, v >= 100 ? 3 : 2, x, y, step, _digits, TICKS);
        }
        if (mono) {
            number(dc, seconds%60, 2, w*824/1000, h*18/100, step, _digits, TICKS);
        }
    }
}
