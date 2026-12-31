using Toybox.WatchUi;
using Toybox.System;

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

    const NEON_TICKS = [Rez.Drawables.NeonTick0, Rez.Drawables.NeonTick1, Rez.Drawables.NeonTick2,
        Rez.Drawables.NeonTick3, Rez.Drawables.NeonTick4, Rez.Drawables.NeonTick5,
        Rez.Drawables.NeonTick6, Rez.Drawables.NeonTick7, Rez.Drawables.NeonTick8,
        Rez.Drawables.NeonTick9];
    const NEON_BIG = [Rez.Drawables.NeonBig0, Rez.Drawables.NeonBig1, Rez.Drawables.NeonBig2,
        Rez.Drawables.NeonBig3, Rez.Drawables.NeonBig4, Rez.Drawables.NeonBig5,
        Rez.Drawables.NeonBig6, Rez.Drawables.NeonBig7, Rez.Drawables.NeonBig8,
        Rez.Drawables.NeonBig9];
    const NEON_YEARS = [Rez.Drawables.NeonYear0, Rez.Drawables.NeonYear1, Rez.Drawables.NeonYear2,
        Rez.Drawables.NeonYear3, Rez.Drawables.NeonYear4, Rez.Drawables.NeonYear5,
        Rez.Drawables.NeonYear6, Rez.Drawables.NeonYear7, Rez.Drawables.NeonYear8,
        Rez.Drawables.NeonYear9];
    const GREETINGS = [Rez.Drawables.NeonGreeting0, Rez.Drawables.NeonGreeting1,
        Rez.Drawables.NeonGreeting2, Rez.Drawables.NeonGreeting3, Rez.Drawables.NeonGreeting4,
        Rez.Drawables.NeonGreeting5, Rez.Drawables.NeonGreeting6];
    private var _sky, _id, _digits, _years, _last, _big, _ten;
    private var _neon = false;
    private var _rectangle = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE;
    private var _greeting, _changed, _language;

    function setDesign(neon) {
        _neon = neon;
        release();
    }

    function release() {
        _id = null;
        _sky = null;
        _digits = null;
        _years = null;
        _big = null;
        _ten = null;
        _last = null;
        _greeting = null;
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
        scene(dc, _neon ? Rez.Drawables.NeonPhone : Rez.Drawables.Phone);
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
            scene(dc, _neon ? Rez.Drawables.NeonFinalSky : Rez.Drawables.FinalSky);
            if (_last != seconds) {
                var bigIds = _neon ? NEON_BIG : BIG;
                _last = seconds;
                _big = null;
                _ten = null;
                _big = WatchUi.loadResource(bigIds[seconds % 10]);
                if (seconds == 10) {
                    _ten = WatchUi.loadResource(bigIds[1]);
                }
            }
            var offset = seconds == 10 ? _big.getWidth()/2 : 0;
            var cy = mono ? h*35/100 : h*405/1000;
            if (_neon) {
                cx = mono ? w*368/1000 : w/2;
                cy = h*47/100;
            }
            centered(dc, _big, cx + offset, cy);
            if (_ten != null) {
                centered(dc, _ten, cx - offset, cy);
            }
            return;
        }
        var party = seconds == 0;
        if (_neon) {
            paintNeon(dc, year, seconds, mono, w, h);
            return;
        }
        scene(dc, party ? Rez.Drawables.Celebration : Rez.Drawables.Sky);
        if (_years == null) { _years = new [10]; }
        var yy = mono ? (party ? 320 : 277) : (party ? 426 : 337);
        var pitch = (w * (mono ? 1175 : 1575) + 5000) / 10000;
        number(dc, year, 4, cx, (h*yy+500)/1000, pitch, _years, YEARS);
        if (party) {
            greeting(dc, mono ? w*355/1000 : w/2, h*(mono ? 115 : 255)/1000);
            return;
        }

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

    // Both designs share the greeting strips, one language every 3 seconds.
    private function greeting(dc, x, y) {
        var now = System.getTimer();
        if (_greeting == null || now-_changed >= 3000 || now < _changed) {
            _language = _greeting == null ? 0 : (_language + 1) % GREETINGS.size();
            _changed = now;
            _greeting = null;
            _greeting = WatchUi.loadResource(GREETINGS[_language]);
        }
        centered(dc, _greeting, x, y);
    }

    private function paintNeon(dc, year, seconds, mono, w, h) {
        var party = seconds == 0;
        scene(dc, party ? Rez.Drawables.NeonCelebration : Rez.Drawables.NeonSky);
        var unit = w < h ? w : h;
        if (_years == null) { _years = new [10]; }
        var yy = mono ? (party ? 502 : 590) : (party ? 444 : 526);
        var pitch = (unit * (mono ? 140 : 162) + 500) / 1000;
        number(dc, year, 4, w/2, (h*yy+500)/1000, pitch, _years, NEON_YEARS);
        if (party) {
            greeting(dc, mono ? w*36/100 : w/2, mono ? h*16/100 : h/4);
            return;
        }

        if (_digits == null) { _digits = new [10]; }
        var gap = mono ? 188 : (_rectangle ? 205 : 170);
        var step = (unit * (mono ? 60 : 50) + 500) / 1000;
        var bh = unit * 158 / 1000;
        if (bh < (mono ? 31 : 27)) { bh = mono ? 31 : 27; }
        var y = (h*(mono ? 357 : 210) - bh*140 + 500)/1000;
        for (var i=0; i<(mono ? 3 : 4); ++i) {
            var v = seconds / 86400;
            if (i == 1) { v = seconds / 3600 % 24; }
            if (i == 2) { v = seconds / 60 % 60; }
            if (i == 3) { v = seconds % 60; }
            var center = mono ? 680 + (2*i-2)*gap : 1000 + (2*i-3)*gap;
            number(dc, v, v >= 100 ? 3 : 2, (w*center+1000)/2000, y, step, _digits, NEON_TICKS);
        }
        if (mono) {
            number(dc, seconds%60, 2, w*824/1000, h*155/1000, step, _digits, NEON_TICKS);
        }
    }
}
