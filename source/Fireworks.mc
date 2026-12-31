using Toybox.Graphics;
using Toybox.Math;
using Toybox.System;

// Integer trajectories. A bounded pool keeps dragging cheap on older devices.
class Fireworks {
    const DX = [100,97,87,71,50,26,0,-26,-50,-71,-87,-97,-100,-97,-87,-71,-50,-26,0,26,50,71,87,97];
    const DY = [0,26,50,71,87,97,100,97,87,71,50,26,0,-26,-50,-71,-87,-97,-100,-97,-87,-71,-50,-26];
    private var _pool = new [4];
    private var _next = 0;

    function burst(x, y, radius, blue) {
        _pool[_next] = [System.getTimer(), x, y, radius, blue, Math.rand()%17];
        _next = (_next+1) % _pool.size();
    }

    function clear() {
        for (var i=0; i<_pool.size(); ++i) { _pool[i]=null; }
    }

    function draw(dc, mono) {
        var now = System.getTimer();
        var alive = false;
        var high = dc.getWidth() >= 320;
        dc.setPenWidth(1);
        for (var i=0; i<_pool.size(); ++i) {
            var b = _pool[i];
            if (b == null) { continue; }
            var age = now-b[0];
            if (age >= 1100 || age < 0) {
                _pool[i]=null;
                continue;
            }
            alive = true;
            var t = age/11;
            var size = b[3]*t*(200-t)/10000;
            var fall = b[3]*t*t/31000;
            var trail = mono ? 0xffffff : (b[4] ? 0x548aff : 0xffaa38);
            if (high && t > 72) { trail = b[4] ? 0x16468a : 0xa94912; }
            for (var j=0; j<24; ++j) {
                if (t>80 && j%3 == 0) { continue; }
                var scale = 56 + (j*37+b[5]*j)%50;
                var dx = DX[j]*size*scale/10000;
                var dy = DY[j]*size*scale/10000;
                var x = b[1]+dx;
                var y = b[2]+dy+fall;
                dc.setColor(trail, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(x-dx/4, y-dy/4-fall/3, x, y);
                if (high && t < 70) {
                    dc.drawPoint(b[1]+dx/2, b[2]+dy/2+fall/4);
                }
                dc.setColor(t>82 ? trail : 0xffffff, Graphics.COLOR_TRANSPARENT);
                if (high && t<75 && j%2==0) { dc.fillCircle(x,y,2); }
                else { dc.drawPoint(x,y); }
            }
            if (t<28) { dc.fillCircle(b[1],b[2],high ? 4 : 2); }
        }
        return alive;
    }
}
