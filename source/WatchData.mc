import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;

// Current readings, as text for a slot and as a percentage for the ring.
class WatchData {
    private var _minute as Number = -1;
    private var _bodyBattery as Number?;
    private var _stress as Number?;

    // Not every watch counts floors or keeps body battery and stress.
    static function isAvailable(type as Number) as Boolean {
        switch (type) {
            case DATA_FLOORS:
                return ActivityMonitor.Info has :floorsClimbed;
            case DATA_BODY_BATTERY:
                return SensorHistory has :getBodyBatteryHistory;
            case DATA_STRESS:
                return SensorHistory has :getStressHistory;
        }
        return true;
    }

    // Call at the start of each draw: sensor history is read again once a minute.
    function refresh(minute as Number) as Void {
        if (minute != _minute) {
            _minute = minute;
            _bodyBattery = null;
            _stress = null;
        }
    }

    // Text for the top slot and the one under the time. An icon replaces the words,
    // but distance keeps its unit.
    function text(type as Number, dateFormat as Number, icon as Boolean) as String {
        if (icon && type != DATA_DATE && type != DATA_DISTANCE && type != DATA_NOTHING) {
            return ringText(type);
        }
        var info = ActivityMonitor.getInfo();
        switch (type) {
            case DATA_DATE:
                return DateText.today(dateFormat);
            case DATA_BODY_BATTERY:
                return "Body " + number(value(type));
            case DATA_STRESS:
                return "Stress " + number(value(type));
            case DATA_HEART_RATE:
                return number(value(type)) + " bpm";
            case DATA_CALORIES:
                return number(value(type)) + " kcal";
            case DATA_FLOORS:
                return number(value(type)) + " floors";
            case DATA_DISTANCE:
                return distance(info.distance);
            case DATA_NOTHING:
                return "";
            default:
                return ringText(type);
        }
    }

    // Just the value, as the ring slot shows it.
    function ringText(type as Number) as String {
        return number(value(type)) + (type == DATA_WATCH_BATTERY ? "%" : "");
    }

    // How full the ring is, 0 to 100, or null without a reading.
    function percent(type as Number) as Number? {
        var info = ActivityMonitor.getInfo();
        var current = value(type);
        if (current == null) {
            return null;
        }
        var goal = 100 as Number?;
        if (type == DATA_STEPS) {
            goal = info.stepGoal;
        } else if (type == DATA_FLOORS) {
            goal = info.floorsClimbedGoal;
        }
        if (goal == null || goal <= 0) {
            return 0;
        }
        var result = current * 100 / goal;
        return result > 100 ? 100 : (result < 0 ? 0 : result);
    }

    private function value(type as Number) as Number? {
        if (!isAvailable(type)) {
            return null;
        }
        switch (type) {
            case DATA_STEPS:
                return ActivityMonitor.getInfo().steps;
            case DATA_FLOORS:
                return ActivityMonitor.getInfo().floorsClimbed;
            case DATA_HEART_RATE:
                return heartRate();
            case DATA_CALORIES:
                return ActivityMonitor.getInfo().calories;
            case DATA_WATCH_BATTERY:
                return Math.round(System.getSystemStats().battery).toNumber();
            case DATA_BODY_BATTERY:
                if (_bodyBattery == null) {
                    _bodyBattery = newest(SensorHistory.getBodyBatteryHistory(
                        {:period => 10, :order => SensorHistory.ORDER_NEWEST_FIRST}));
                }
                return _bodyBattery;
            case DATA_STRESS:
                if (_stress == null) {
                    _stress = newest(SensorHistory.getStressHistory(
                        {:period => 10, :order => SensorHistory.ORDER_NEWEST_FIRST}));
                }
                return _stress;
        }
        return null;
    }

    private function newest(history as SensorHistoryIterator) as Number? {
        var sample = history.next();
        while (sample != null) {
            var data = sample.data;
            if (data != null) {
                return data.toNumber();
            }
            sample = history.next();
        }
        return null;
    }

    private function heartRate() as Number? {
        var activity = Activity.getActivityInfo();
        if (activity != null && activity.currentHeartRate != null) {
            return activity.currentHeartRate;
        }
        var sample = ActivityMonitor.getHeartRateHistory(1, true).next();
        if (sample != null && sample.heartRate != ActivityMonitor.INVALID_HR_SAMPLE) {
            return sample.heartRate;
        }
        return null;
    }

    // Centimeters to km or miles, following the watch's unit setting.
    private function distance(centimeters as Number?) as String {
        var miles = System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
        var unit = miles ? " mi" : " km";
        if (centimeters == null) {
            return "--" + unit;
        }
        return (centimeters / (miles ? 160934.4 : 100000.0)).format("%.1f") + unit;
    }

    private function number(value as Number?) as String {
        if (value == null) {
            return "--";
        }
        if (value < 1000) {
            return value.toString();
        }
        return (value / 1000).toString() + "," + (value % 1000).format("%03d");
    }
}
