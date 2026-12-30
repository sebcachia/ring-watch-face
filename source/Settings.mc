import Toybox.Application;
import Toybox.Lang;

// What a slot can show. Saved on the watch by number: add new ones at the end, never renumber.
enum DataType {
    DATA_DATE = 0,
    DATA_STEPS = 1,
    DATA_BODY_BATTERY = 2,
    DATA_HEART_RATE = 3,
    DATA_WATCH_BATTERY = 4,
    DATA_CALORIES = 5,
    DATA_DISTANCE = 6,
    DATA_FLOORS = 7,
    DATA_STRESS = 8,
    DATA_NOTHING = 9
}

// How the empty part of the ring looks. Saved by number, like DataType.
enum RingStyle {
    STYLE_CLEAN = 0,
    STYLE_LINE = 1,
    STYLE_DOTS = 2
}

// Icons next to the data. Saved by number, like DataType.
enum IconStyle {
    ICONS_NONE = 0,
    ICONS_OUTLINE = 1,
    ICONS_SOLID = 2
}

// The user's choices, kept in the app's storage on the watch.
module Settings {
    const BACKGROUND = "background";
    const ACCENT = "accent";
    const TOP = "top";
    const MIDDLE = "middle";
    const RING = "ring";
    const RING_STYLE = "ringStyle";
    const ICONS = "icons";
    const DATE_FORMAT = "dateFormat";

    // Every choice this watch can offer, as [saved number, label]. The first is the default.
    function options(key as String) as Array<Array> {
        var all = allOptions(key);
        if (!key.equals(TOP) && !key.equals(MIDDLE) && !key.equals(RING)) {
            return all;
        }
        var available = [] as Array<Array>;
        for (var i = 0; i < all.size(); i++) {
            if (WatchData.isAvailable(all[i][0] as Number)) {
                available.add(all[i]);
            }
        }
        return available;
    }

    function allOptions(key as String) as Array<Array> {
        if (key.equals(BACKGROUND)) {
            return [[0, "Black"], [1, "White"], [2, "Navy"], [3, "Forest"], [4, "Burgundy"]] as Array<Array>;
        } else if (key.equals(ACCENT)) {
            return [[0, "By level"], [1, "Blue"], [2, "Green"], [3, "Orange"], [4, "Red"],
                    [5, "Pink"], [6, "Purple"], [7, "Plain"]] as Array<Array>;
        } else if (key.equals(RING)) {
            // Only data with a natural 0 to 100%.
            return [[DATA_BODY_BATTERY, "Body battery"], [DATA_STEPS, "Steps to goal"],
                    [DATA_FLOORS, "Floors to goal"], [DATA_STRESS, "Stress"],
                    [DATA_WATCH_BATTERY, "Watch battery"]] as Array<Array>;
        } else if (key.equals(RING_STYLE)) {
            return [[STYLE_CLEAN, "Clean"], [STYLE_LINE, "Thin line"], [STYLE_DOTS, "Dots"]] as Array<Array>;
        } else if (key.equals(ICONS)) {
            return [[ICONS_NONE, "None"], [ICONS_OUTLINE, "Outline"], [ICONS_SOLID, "Solid"]] as Array<Array>;
        } else if (key.equals(DATE_FORMAT)) {
            var all = [] as Array<Array>;
            for (var i = 0; i < DateText.FORMAT_COUNT; i++) {
                all.add([i, DateText.today(i)] as Array);
            }
            return all;
        }
        var first = key.equals(TOP) ? [DATA_DATE, "Date"] : [DATA_STEPS, "Steps"];
        var second = key.equals(TOP) ? [DATA_STEPS, "Steps"] : [DATA_DATE, "Date"];
        return [first, second, [DATA_BODY_BATTERY, "Body battery"], [DATA_HEART_RATE, "Heart rate"],
                [DATA_CALORIES, "Calories"], [DATA_DISTANCE, "Distance"], [DATA_FLOORS, "Floors"],
                [DATA_STRESS, "Stress"], [DATA_WATCH_BATTERY, "Watch battery"],
                [DATA_NOTHING, "Nothing"]] as Array<Array>;
    }

    function get(key as String) as Number {
        var all = options(key);
        var saved = Application.Storage.getValue(key);
        for (var i = 0; i < all.size(); i++) {
            if (all[i][0] == saved) {
                return saved as Number;
            }
        }
        return all[0][0] as Number;
    }

    function label(key as String) as String {
        var all = options(key);
        var value = get(key);
        for (var i = 0; i < all.size(); i++) {
            if (all[i][0] == value) {
                return all[i][1] as String;
            }
        }
        return "";
    }

    function set(key as String, value as Number) as Void {
        Application.Storage.setValue(key, value);
    }
}
