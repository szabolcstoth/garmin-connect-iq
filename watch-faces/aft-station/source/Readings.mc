import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.Math;
import Toybox.SensorHistory;
import Toybox.System;
import Toybox.Time;
import Toybox.UserProfile;
import Toybox.Weather;

// Where the numbers come from, and how they are written on the panels.
module Readings {

    // tools/make_settings.py reads these numbers for the phone settings, and finds
    // the name in strings.xml from the constant: FIELD_HEART_RATE is HeartRate.
    // The numbers have no gaps. Do not change one: watches store them.
    const FIELD_HEART_RATE = 0;
    const FIELD_STEPS = 1;
    const FIELD_BATTERY = 2;
    const FIELD_CALORIES = 3;
    const FIELD_DISTANCE = 4;
    const FIELD_FLOORS = 5;
    const FIELD_BODY_BATTERY = 6;
    const FIELD_TEMPERATURE = 7;
    const FIELD_STRESS = 8;
    const FIELD_INTENSITY_MINUTES = 9;
    const FIELD_RAIN_CHANCE = 10;
    const FIELD_RECOVERY_TIME = 11;
    const FIELD_SUN = 12;

    // Hides the panel. Not next in line, so that readings can still be added.
    const PANEL_OFF = 100;

    // The readings that a side of the ring can show. These have a natural end: a
    // goal or 100. tools/make_settings.py reads this list too.
    const RING_FIELDS = [
        FIELD_STEPS, FIELD_BATTERY, FIELD_BODY_BATTERY, FIELD_STRESS,
        FIELD_RAIN_CHANCE, FIELD_FLOORS, FIELD_INTENSITY_MINUTES
    ] as Array<Number>;

    const NO_VALUE = "--";
    const LOW_BATTERY = 20; // also for Body Battery
    const HIGH_STRESS = 75;
    const WEATHER_MAX_AGE = 3 * 3600; // seconds
    const HISTORY_MAX_AGE = 3600;
    const HEART_RATE_MAX_AGE = 600; // it changes faster than the others

    typedef Samples as interface {
        function next() as SensorHistory.SensorSample?;
    };

    // What one redraw shows. It reads the heart rate and the sun times only once, so
    // that the parts of the screen that use them always match.
    class Snapshot {
        var info as ActivityMonitor.Info;
        var heartRate as Number?;
        private var _sunEvent as [String, Number?]?;

        function initialize() {
            info = ActivityMonitor.getInfo();
            heartRate = Readings.heartRate();
        }

        // Read only when a panel shows it.
        function sunEvent() as [String, Number?] {
            var event = _sunEvent;
            if (event == null) {
                event = nextSunEvent();
                _sunEvent = event;
            }
            return event;
        }
    }

    // Some watches do not have every reading, and asking for a missing one
    // crashes. monkey.jungle lists them, for the phone settings.
    function isAvailable(field as Number) as Boolean {
        switch (field) {
            case FIELD_FLOORS: return ActivityMonitor.getInfo() has :floorsClimbed;
            case FIELD_RECOVERY_TIME: return ActivityMonitor.getInfo() has :timeToRecovery;
        }
        return true;
    }

    function heartRate() as Number? {
        var activity = Activity.getActivityInfo();
        if (activity != null && activity.currentHeartRate != null) {
            return activity.currentHeartRate;
        }
        return newestValue(SensorHistory.getHeartRateHistory(newestFirst(HEART_RATE_MAX_AGE)),
            Time.now(), HEART_RATE_MAX_AGE);
    }

    function battery() as Number {
        return System.getSystemStats().battery.toNumber();
    }

    function bodyBattery() as Number? {
        return newestValue(SensorHistory.getBodyBatteryHistory(newestFirst(HISTORY_MAX_AGE)),
            Time.now(), HISTORY_MAX_AGE);
    }

    // Options for the history of the last `maxAge` seconds.
    function newestFirst(maxAge as Number)
            as { :period as Time.Duration, :order as SensorHistory.Order } {
        return {
            :period => new Time.Duration(maxAge),
            :order => SensorHistory.ORDER_NEWEST_FIRST
        };
    }

    // The newest sample can be empty although an earlier one has a value, for
    // example while moving. `samples` starts with the newest.
    function newestValue(samples as Samples, now as Time.Moment, maxAge as Number) as Number? {
        var sample = samples.next();
        while (sample != null && isRecent(sample.when, now, maxAge)) {
            var data = sample.data;
            if (data != null) {
                return data.toNumber();
            }
            sample = samples.next();
        }
        return null;
    }

    // Local air temperature in Celsius. It comes from the phone, so it is
    // missing or old when the watch has not synced for a while.
    function temperature() as Numeric? {
        var weather = recentWeather();
        return weather == null ? null : weather.temperature;
    }

    function rainChance() as Number? {
        var weather = recentWeather();
        return weather == null ? null : weather.precipitationChance;
    }

    function recentWeather() as Weather.CurrentConditions? {
        var weather = Weather.getCurrentConditions();
        if (weather == null || !isRecent(weather.observationTime, Time.now(), WEATHER_MAX_AGE)) {
            return null;
        }
        return weather;
    }

    function isRecent(observed as Time.Moment?, now as Time.Moment, maxAge as Number) as Boolean {
        return observed != null && now.value() - observed.value() <= maxAge;
    }

    // The watch cannot always measure stress, for example while moving, so
    // this falls back to the last score.
    function stress(info as ActivityMonitor.Info) as Number? {
        var score = info.stressScore;
        if (score != null) {
            return score;
        }
        return newestValue(SensorHistory.getStressHistory(newestFirst(HISTORY_MAX_AGE)),
            Time.now(), HISTORY_MAX_AGE);
    }

    // This week's total, like Garmin's weekly goal. The watch has already
    // counted vigorous minutes twice.
    function intensityMinutes(info as ActivityMonitor.Info) as Number? {
        var week = info.activeMinutesWeek;
        return week == null ? null : week.total;
    }

    // Sunrise or sunset, whichever comes next. The watch knows both by itself, so
    // this needs no position.
    function nextSunEvent() as [String, Number?] {
        var clock = System.getClockTime();
        return nextOf(sunTime(Complications.COMPLICATION_TYPE_SUNRISE),
            sunTime(Complications.COMPLICATION_TYPE_SUNSET),
            clock.hour * 3600 + clock.min * 60 + clock.sec);
    }

    // Seconds since midnight, or null if the watch has no time.
    function sunTime(type as Complications.Type) as Number? {
        try {
            var time = Complications.getComplication(new Complications.Id(type)).value;
            return time instanceof Number ? time : null;
        } catch (e instanceof Complications.ComplicationNotFoundException) {
            return null;
        }
    }

    // The label and time of the next event. All times are seconds since midnight.
    // In a northern summer the sun can set after midnight, so this does not assume
    // that sunrise comes first.
    function nextOf(sunrise as Number?, sunset as Number?, now as Number) as [String, Number?] {
        if (sunrise == null && sunset == null) {
            return ["SUN", null];
        }
        return secondsUntil(sunrise, now) < secondsUntil(sunset, now)
            ? ["SUNRISE", sunrise] : ["SUNSET", sunset];
    }

    // An event that is happening right now counts as past.
    function secondsUntil(time as Number?, now as Number) as Number {
        var day = 24 * 3600;
        return time == null ? day + 1 : (time - now + day - 1) % day + 1;
    }

    function label(field as Number, snapshot as Snapshot) as String {
        switch (field) {
            case FIELD_HEART_RATE: return "HR";
            case FIELD_STEPS: return "STEPS";
            case FIELD_BATTERY: return "BATT";
            case FIELD_CALORIES: return "KCAL";
            case FIELD_DISTANCE: return usesMiles() ? "MI" : "KM";
            case FIELD_FLOORS: return "FLOORS";
            case FIELD_BODY_BATTERY: return "BODY";
            case FIELD_TEMPERATURE: return "TEMP";
            case FIELD_STRESS: return "STRESS";
            case FIELD_INTENSITY_MINUTES: return "INTENS";
            case FIELD_RAIN_CHANCE: return "RAIN";
            case FIELD_RECOVERY_TIME: return "RECOV";
            case FIELD_SUN: return snapshot.sunEvent()[0];
        }
        return "";
    }

    // The value as the watch gives it: distance in centimetres, temperature in
    // Celsius, sunrise and sunset in seconds since midnight.
    function value(field as Number, snapshot as Snapshot) as Numeric? {
        if (!isAvailable(field)) {
            return null;
        }
        var info = snapshot.info;
        switch (field) {
            case FIELD_HEART_RATE: return snapshot.heartRate;
            case FIELD_STEPS: return info.steps;
            case FIELD_BATTERY: return battery();
            case FIELD_CALORIES: return info.calories;
            case FIELD_DISTANCE: return info.distance;
            case FIELD_FLOORS: return info.floorsClimbed;
            case FIELD_BODY_BATTERY: return bodyBattery();
            case FIELD_TEMPERATURE: return temperature();
            case FIELD_STRESS: return stress(info);
            case FIELD_INTENSITY_MINUTES: return intensityMinutes(info);
            case FIELD_RAIN_CHANCE: return rainChance();
            case FIELD_RECOVERY_TIME: return info.timeToRecovery;
            case FIELD_SUN: return snapshot.sunEvent()[1];
        }
        return null;
    }

    // The value as it is written on a panel.
    function text(field as Number, value as Numeric?) as String {
        switch (field) {
            case FIELD_DISTANCE: return formatDistance(value, usesMiles());
            case FIELD_TEMPERATURE: return formatTemperature(value, usesFahrenheit());
            case FIELD_BATTERY:
            case FIELD_RAIN_CHANCE: return withUnit(value, "%");
            case FIELD_RECOVERY_TIME: return withUnit(value, "h");
            case FIELD_SUN: return formatTimeOfDay(value, System.getDeviceSettings().is24Hour);
        }
        return withUnit(value, "");
    }

    // Whether the value is shown in red.
    function isAlert(field as Number, value as Numeric?) as Boolean {
        if (value == null) {
            return false;
        }
        switch (field) {
            case FIELD_BATTERY:
            case FIELD_BODY_BATTERY: return value <= LOW_BATTERY;
            case FIELD_STRESS: return value > HIGH_STRESS;
        }
        return false;
    }

    // How many of `count` segments a side of the ring lights for this value.
    function ringSegments(field as Number, value as Numeric?, info as ActivityMonitor.Info,
            count as Number) as Number {
        switch (field) {
            case FIELD_STEPS: return goalSegments(value, info.stepGoal, count);
            case FIELD_INTENSITY_MINUTES:
                return goalSegments(value, info.activeMinutesWeekGoal, count);
            case FIELD_FLOORS:
                return isAvailable(field) ? goalSegments(value, info.floorsClimbedGoal, count) : 0;
        }
        return percentSegments(value, count);
    }

    // The first segment that is red in an alert. A low battery is red as a whole,
    // high stress only at the top.
    function firstRedSegment(field as Number, count as Number) as Number {
        return field == FIELD_STRESS ? percentSegments(HIGH_STRESS, count) : 0;
    }

    // The ring and the panels show the battery themselves, so the icon is only for
    // when neither does.
    function needsBatteryIcon(shown as Array<Number>, battery as Number) as Boolean {
        return isAlert(FIELD_BATTERY, battery) && shown.indexOf(FIELD_BATTERY) == -1;
    }

    // Notifications on the watch as text, or null if there are none.
    function notificationText(count as Number) as String? {
        if (count <= 0) {
            return null;
        }
        return count > 99 ? "99+" : count.toString();
    }

    // Whether the watch looks for its phone and cannot find it.
    function phoneIsAway() as Boolean {
        var bluetooth = System.getDeviceSettings().connectionInfo[:bluetooth];
        return bluetooth != null && isAway(bluetooth.state);
    }

    // CONNECTION_STATE_NOT_INITIALIZED should mean that Bluetooth is off or no phone was
    // ever paired. The Forerunner 955 reports NOT_CONNECTED even when its phone
    // connection is turned off, so the icon also has a switch in the settings.
    function isAway(state as System.ConnectionState) as Boolean {
        return state == System.CONNECTION_STATE_NOT_CONNECTED;
    }

    function halfOfDay(hour as Number) as String {
        return hour < 12 ? "AM" : "PM";
    }

    function usesMiles() as Boolean {
        return System.getDeviceSettings().distanceUnits == System.UNIT_STATUTE;
    }

    function usesFahrenheit() as Boolean {
        return System.getDeviceSettings().temperatureUnits == System.UNIT_STATUTE;
    }

    function withUnit(number as Numeric?, unit as String) as String {
        return number == null ? NO_VALUE : number + unit;
    }

    function formatTimeOfDay(seconds as Numeric?, is24Hour as Boolean) as String {
        if (seconds == null) {
            return NO_VALUE;
        }
        var minutes = seconds.toNumber() / 60;
        return formatClock(minutes / 60, minutes % 60, is24Hour);
    }

    function formatClock(hour as Number, minute as Number, is24Hour as Boolean) as String {
        if (is24Hour) {
            return hour.format("%02d") + ":" + minute.format("%02d");
        }
        return (hour % 12 == 0 ? 12 : hour % 12) + ":" + minute.format("%02d");
    }

    // From 100 up there is no room for the decimal. 99.95 already rounds to 100.0.
    function formatDistance(centimeters as Numeric?, miles as Boolean) as String {
        if (centimeters == null) {
            return NO_VALUE;
        }
        var distance = centimeters / (miles ? 160934.4 : 100000.0);
        return distance.format(distance < 99.95 ? "%.1f" : "%.0f");
    }

    function formatTemperature(celsius as Numeric?, fahrenheit as Boolean) as String {
        if (celsius == null) {
            return NO_VALUE;
        }
        var degrees = fahrenheit ? celsius * 1.8 + 32 : celsius;
        return Math.round(degrees).toNumber() + "°";
    }

    // Heart rate zone 0-5, where 0 is below zone 1. `zones` holds the lower
    // limit of zone 1 followed by the upper limits of zones 1 to 5.
    function heartRateZone(rate as Number?, zones as Array<Number>) as Number {
        if (rate == null || rate < zones[0]) {
            return 0;
        }
        for (var zone = 1; zone < 5; zone++) {
            if (rate <= zones[zone]) {
                return zone;
            }
        }
        return 5;
    }

    function currentZone(rate as Number?) as Number {
        return heartRateZone(rate,
            UserProfile.getHeartRateZones(UserProfile.HR_ZONE_SPORT_GENERIC));
    }

    // A segment lights only once it is earned, so a full arc means the goal is
    // reached.
    function goalSegments(value as Numeric?, goal as Number?, count as Number) as Number {
        if (value == null || goal == null || goal <= 0) {
            return 0;
        }
        return value >= goal ? count : (value.toFloat() * count / goal).toNumber();
    }

    // Move bar levels 1-5 as one to three strikes: 1, 2-3 and 4-5.
    function moveStrikes(level as Number?) as Number {
        return level == null || level <= 0 ? 0 : level / 2 + 1;
    }

    // Rounds up, so the arc is empty only at 0% or without a value.
    function percentSegments(percent as Numeric?, count as Number) as Number {
        return percent == null ? 0 : (percent.toNumber() * count + 99) / 100;
    }
}
