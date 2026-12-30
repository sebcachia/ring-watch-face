import Toybox.Lang;
import Toybox.Time;

module DateText {
    const FORMAT_COUNT = 7;

    // Today in one of the formats. Saved by number: add new ones at the end.
    function today(format as Number) as String {
        var now = Time.now();
        var words = Time.Gregorian.info(now, Time.FORMAT_MEDIUM);
        var numbers = Time.Gregorian.info(now, Time.FORMAT_SHORT);
        var day = numbers.day.format("%02d");
        var month = (numbers.month as Number).format("%02d");
        switch (format) {
            case 1:
                return words.day_of_week + " " + words.day + " " + words.month;
            case 2:
                return words.day + " " + words.month;
            case 3:
                return words.day_of_week + " " + day + "." + month + ".";
            case 4:
                return day + "." + month + "." + numbers.year;
            case 5:
                return month + "/" + day;
            case 6:
                return numbers.year + "-" + month + "-" + day;
            default:
                return words.day_of_week + " " + words.day;
        }
    }
}
