using Toybox.Time;
using Toybox.Time.Gregorian;

// Work in civil dates, with no hard-coded UTC offset or dependency on the phone.
class Countdown {
    var year;
    var remaining;
    private var _date = 0;
    private var _midnight;

    function update() {
        var local = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        at(local.year, local.month, local.day, local.hour, local.min, local.sec);
    }

    function at(y, m, d, hour, minute, second) {
        var date = y * 10000 + m * 100 + d;
        if (_date != date) {
            _date = date;
            year = y + 1;
            var lengths = [31,28,31,30,31,30,31,31,30,31,30,31];
            if (y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)) {
                lengths[1] = 29;
            }
            var days = 1 - d;
            for (var i = m - 1; i < 12; ++i) {
                days += lengths[i];
            }
            _midnight = days * 86400;
            // Match the website, including reopening the app later on January 1.
            if (m == 1 && d == 1) {
                year = y;
                _midnight = 0;
            }
        }
        remaining = _midnight == 0 ? 0 : _midnight - hour * 3600 - minute * 60 - second;
    }
}
