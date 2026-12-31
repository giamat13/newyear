using Toybox.Test;
using Toybox.System;

(:test)
function rollover(logger) {
    var c = new Countdown();
    c.at(2026, 12, 31, 23, 59, 49);
    Test.assertEqual(11, c.remaining);
    c.at(2026, 12, 31, 23, 59, 50);
    Test.assertEqual(10, c.remaining);
    c.at(2026, 12, 31, 23, 59, 59);
    Test.assertEqual(1, c.remaining);
    Test.assertEqual(2027, c.year);
    c.at(2027, 1, 1, 0, 0, 0);
    Test.assertEqual(0, c.remaining);
    c.at(2027, 1, 1, 23, 59, 59);
    Test.assertEqual(0, c.remaining);
    Test.assertEqual(2027, c.year);
    c.at(2027, 1, 2, 0, 0, 0);
    Test.assertEqual(364*86400, c.remaining);
    Test.assertEqual(2028, c.year);
    return true;
}

(:test)
function leapYears(logger) {
    var c = new Countdown();
    c.at(2028, 1, 2, 0, 0, 0);
    Test.assertEqual(365*86400, c.remaining);
    c.at(2028, 2, 29, 23, 59, 59);
    Test.assertEqual(306*86400+1, c.remaining);
    c.at(2100, 2, 28, 23, 59, 59);
    Test.assertEqual(306*86400+1, c.remaining);
    return true;
}

// Exercise the actual device resources and heap without allocating another framebuffer.
(:test)
class BoundsCheck {
    private var _w, _h;

    function initialize() {
        var s = System.getDeviceSettings();
        _w = s.screenWidth;
        _h = s.screenHeight;
    }
    function getWidth() { return _w; }
    function getHeight() { return _h; }
    function drawBitmap(x,y,image) {
        Test.assert(x >= 0 && y >= 0);
        Test.assert(x + image.getWidth() <= _w && y + image.getHeight() <= _h);
        if (x == 0 && y == 0) {
            Test.assertEqual(_w, image.getWidth());
            Test.assertEqual(_h, image.getHeight());
        }
    }
}

(:test)
function artworkTransitions(logger) {
    var dc = new BoundsCheck();
    var w = dc.getWidth();
    var mono = w == 176 || w == 163 || w == 166;
    var art = new Artwork();
    for (var n=0; n<10; n++) {
        art.paint(dc, 2027, 365*86400+23*3600+58*60+n, mono);
    }
    logger.debug("Free bytes during countdown: " + System.getSystemStats().freeMemory);
    art.phone(dc);
    for (var i=10; i>=0; --i) {
        art.paint(dc, 2027, i, mono);
    }
    art.phone(dc);
    art.paint(dc, 2028, 120, mono);
    art.setDesign(true);
    art.paint(dc, 2028, 365*86400+11, mono);
    art.phone(dc);
    for (var k=10; k>=0; --k) {
        art.paint(dc, 2028, k, mono);
    }
    art.setDesign(false);
    art.paint(dc, 2028, 365*86400+11, mono);
    return true;
}

(:test)
function designSelection(logger) {
    var original = Design.isNeon();
    Design.save(true);
    var neon = Design.url(Design.isNeon());
    Design.save(false);
    var normal = Design.url(Design.isNeon());
    Design.save(original);
    Test.assertEqual("https://2026.newyear.giamat13.com/", neon);
    Test.assertEqual("https://newyear.giamat13.com/", normal);
    return true;
}
