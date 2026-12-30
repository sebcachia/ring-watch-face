import Toybox.Lang;

// Colors for one background and accent choice. All are among the 64 colors every Garmin can show.
class Theme {
    public var background as Number;
    public var text as Number;
    public var muted as Number;
    private var _light as Boolean;
    private var _accent as Number;

    function initialize(backgroundChoice as Number, accentChoice as Number) {
        background = ([0x000000, 0xFFFFFF, 0x000055, 0x005500, 0x550000] as Array<Number>)[backgroundChoice];
        _accent = accentChoice;
        _light = backgroundChoice == 1;
        text = _light ? 0x000000 : 0xFFFFFF;
        muted = _light ? 0x555555 : 0xAAAAAA;
    }

    // Ring and value color. "By level" warns when a battery is low or stress is high.
    function accent(type as Number, percent as Number?) as Number {
        if (percent == null) {
            return muted;
        }
        if (_accent != 0) {
            return color(_accent);
        }
        var room = 100;
        if (type == DATA_BODY_BATTERY || type == DATA_WATCH_BATTERY) {
            room = percent;
        } else if (type == DATA_STRESS) {
            room = 100 - percent;
        }
        return color(room > 50 ? 1 : (room > 25 ? 3 : 4));
    }

    // Darker versions on white so they stay readable.
    private function color(choice as Number) as Number {
        var onDark = [0, 0x55AAFF, 0x55FF55, 0xFFAA00, 0xFF5555, 0xFF55AA, 0xAA55FF, 0xFFFFFF] as Array<Number>;
        var onLight = [0, 0x0055AA, 0x00AA00, 0xAA5500, 0xAA0000, 0xAA0055, 0x5500AA, 0x000000] as Array<Number>;
        return _light ? onLight[choice] : onDark[choice];
    }
}
