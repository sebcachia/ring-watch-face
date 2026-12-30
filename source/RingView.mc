import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Positions and sizes are for the 260 x 260 screen of the Forerunner 255 and scaled to others.
class RingView extends WatchUi.WatchFace {
    // Ring: 300 degrees, clockwise from lower left, open at the bottom.
    private const RING_START = 240;
    private const RING_SWEEP = 300;
    private const RING_RADIUS = 122;
    private const RING_WIDTH = 8;

    // Text baselines.
    private const TOP_Y = 68;
    private const TIME_Y = 157;
    private const MIDDLE_Y = 200;
    private const RING_Y = 240;

    // Icons: gap to the text, and how far above the baseline digits are centered.
    private const ICON_GAP = 5;
    private const ICON_RISE = 8;

    // Always-on: where the text moves each minute, and how much smaller the ring gets.
    private const SHIFTS = [[3, -4], [8, 8], [0, 6], [7, -11], [-4, -5]] as Array<Array<Number>>;
    private const RING_SHIFT = 3;

    // Positions in the FontMetrics resource: distance from each font's top to its baseline, then the icon size.
    private enum { TIME, TOP, MIDDLE, RING, ALWAYS_ON, ICON_SIZE }

    private var _metrics as Array<Number>;
    private var _timeFont as FontType;
    private var _topFont as FontType;
    private var _middleFont as FontType;
    private var _ringFont as FontType;
    private var _iconFont as FontType?;
    private var _alwaysOnFont as FontType?;

    private var _data as WatchData = new WatchData();
    private var _theme as Theme = new Theme(0, 0);
    private var _alwaysOnTheme as Theme = new Theme(0, 0);
    private var _top as Number = DATA_DATE;
    private var _middle as Number = DATA_STEPS;
    private var _ring as Number = DATA_BODY_BATTERY;
    private var _ringStyle as Number = STYLE_CLEAN;
    private var _dateFormat as Number = 0;

    private var _scale as Float = 1.0;
    private var _burnIn as Boolean = false;
    private var _asleep as Boolean = false;
    private var _dx as Number = 0;
    private var _dy as Number = 0;

    function initialize() {
        WatchFace.initialize();
        _metrics = WatchUi.loadResource(Rez.JsonData.FontMetrics) as Array<Number>;
        _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont) as FontType;
        _topFont = WatchUi.loadResource(Rez.Fonts.TopFont) as FontType;
        _middleFont = WatchUi.loadResource(Rez.Fonts.MiddleFont) as FontType;
        _ringFont = WatchUi.loadResource(Rez.Fonts.RingFont) as FontType;
        // AMOLED screens stay on dimmed and can burn in, so they get their own version.
        _burnIn = System.getDeviceSettings().requiresBurnInProtection;
        if (_burnIn) {
            _alwaysOnFont = WatchUi.loadResource(Rez.Fonts.AlwaysOnFont) as FontType;
        }
    }

    function onLayout(dc as Dc) as Void {
        _scale = dc.getWidth() / 260.0;
    }

    // Also runs when returning from the settings menu.
    function onShow() as Void {
        var accent = Settings.get(Settings.ACCENT);
        _theme = new Theme(Settings.get(Settings.BACKGROUND), accent);
        _alwaysOnTheme = new Theme(0, accent);
        _top = Settings.get(Settings.TOP);
        _middle = Settings.get(Settings.MIDDLE);
        _ring = Settings.get(Settings.RING);
        _ringStyle = Settings.get(Settings.RING_STYLE);
        var icons = Settings.get(Settings.ICONS);
        _iconFont = null;
        if (icons == ICONS_OUTLINE) {
            _iconFont = WatchUi.loadResource(Rez.Fonts.IconsOutline) as FontType;
        } else if (icons == ICONS_SOLID) {
            _iconFont = WatchUi.loadResource(Rez.Fonts.IconsSolid) as FontType;
        }
        _dateFormat = Settings.get(Settings.DATE_FORMAT);
    }

    function onEnterSleep() as Void {
        _asleep = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _asleep = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        var clock = System.getClockTime();
        _data.refresh(clock.min);
        dc.setAntiAlias(true);
        var alwaysOnFont = _alwaysOnFont;
        if (_burnIn && _asleep && alwaysOnFont != null) {
            drawAlwaysOn(dc, clock, alwaysOnFont);
        } else {
            drawFull(dc, clock);
        }
    }

    private function drawFull(dc as Dc, clock as System.ClockTime) as Void {
        _dx = 0;
        _dy = 0;
        dc.setColor(_theme.background, _theme.background);
        dc.clear();

        var percent = _data.percent(_ring);
        var accent = _theme.accent(_ring, percent);
        drawRing(dc, percent, accent);
        var icons = _iconFont != null;
        drawData(dc, _topFont, TOP_Y, TOP, _top, _data.text(_top, _dateFormat, icons), _theme.muted);
        drawCentered(dc, _timeFont, TIME_Y, TIME, formatTime(clock), _theme.text);
        drawData(dc, _middleFont, MIDDLE_Y, MIDDLE, _middle, _data.text(_middle, _dateFormat, icons), _theme.text);
        // An icon plus five digits only fits between the ring's ends in the smaller size.
        var ringText = _data.ringText(_ring);
        var small = icons && ringText.length() > 5;
        drawData(dc, small ? _topFont : _ringFont, RING_Y, small ? TOP : RING, _ring, ringText, accent);
    }

    // Thin lines on black: the time, the top slot and a hairline ring. Everything moves a little each
    // minute, and only every other row of pixels is lit. The rows swap each minute, so no pixel is
    // ever on for two minutes in a row.
    private function drawAlwaysOn(dc as Dc, clock as System.ClockTime, font as FontType) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        var step = clock.min % SHIFTS.size();
        _dx = scaled(SHIFTS[step][0]);
        _dy = scaled(SHIFTS[step][1]);

        var percent = _data.percent(_ring);
        if (percent != null && percent > 0) {
            dc.setPenWidth(scaled(1.5));
            drawArc(dc, RING_RADIUS - step * RING_SHIFT, percent, _alwaysOnTheme.accent(_ring, percent));
        }
        drawData(dc, _topFont, TOP_Y, TOP, _top, _data.text(_top, _dateFormat, _iconFont != null), 0xAAAAAA);
        drawCentered(dc, font, TIME_Y, ALWAYS_ON, formatTime(clock), 0xFFFFFF);

        dc.setAntiAlias(false);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        for (var y = clock.min % 2; y < dc.getHeight(); y += 2) {
            dc.fillRectangle(0, y, dc.getWidth(), 1);
        }
    }

    private function drawRing(dc as Dc, percent as Number?, color as Number) as Void {
        var filled = percent == null ? 0 : percent;
        if (_ringStyle == STYLE_LINE) {
            dc.setPenWidth(scaled(2));
            drawArc(dc, RING_RADIUS, 100, _theme.muted);
        } else if (_ringStyle == STYLE_DOTS) {
            // One dot every 10%, only where the ring has not reached.
            dc.setColor(_theme.muted, Graphics.COLOR_TRANSPARENT);
            var center = dc.getWidth() / 2;
            var radius = RING_RADIUS * _scale;
            for (var i = filled == 0 ? 0 : filled + 1; i <= 100; i++) {
                if (i % 10 == 0) {
                    var angle = Math.toRadians(RING_START - i * RING_SWEEP / 100);
                    dc.fillCircle(center + radius * Math.cos(angle), center - radius * Math.sin(angle), scaled(3));
                }
            }
        }
        // Equal start and end angles would draw a full circle, so skip an empty ring.
        if (filled > 0) {
            dc.setPenWidth(scaled(RING_WIDTH));
            drawArc(dc, RING_RADIUS, filled, color);
        }
    }

    private function drawArc(dc as Dc, radius as Number, percent as Number, color as Number) as Void {
        var center = dc.getWidth() / 2;
        var end = (RING_START - percent * RING_SWEEP / 100 + 360) % 360;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(center, center, scaled(radius), Graphics.ARC_CLOCKWISE, RING_START, end);
    }

    // A slot's text, centered together with its icon when icons are on.
    private function drawData(dc as Dc, font as FontType, baseline as Number, metric as Number, type as Number,
                              text as String, color as Number) as Void {
        var iconFont = _iconFont;
        if (iconFont == null || type == DATA_DATE || type == DATA_NOTHING) {
            drawCentered(dc, font, baseline, metric, text, color);
            return;
        }
        var icon = type.toString();
        var iconWidth = dc.getTextWidthInPixels(icon, iconFont) + scaled(ICON_GAP);
        var x = (dc.getWidth() - iconWidth - dc.getTextWidthInPixels(text, font)) / 2 + _dx;
        var iconTop = scaled(baseline - ICON_RISE) - _metrics[ICON_SIZE] / 2 + _dy;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, iconTop, iconFont, icon, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(x + iconWidth, top(baseline, metric), font, text, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawCentered(dc as Dc, font as FontType, baseline as Number, metric as Number, text as String,
                                  color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2 + _dx, top(baseline, metric), font, text, Graphics.TEXT_JUSTIFY_CENTER);
    }

    // Where a text has to start so that it stands on the baseline.
    private function top(baseline as Number, metric as Number) as Number {
        return scaled(baseline) - _metrics[metric] + _dy;
    }

    private function scaled(value as Numeric) as Number {
        return Math.floor(value * _scale + 0.5).toNumber();
    }

    // Follows the watch's own 12/24-hour setting.
    private function formatTime(clock as System.ClockTime) as String {
        var minutes = clock.min.format("%02d");
        if (System.getDeviceSettings().is24Hour) {
            return clock.hour.format("%02d") + ":" + minutes;
        }
        var hour = clock.hour % 12;
        return (hour == 0 ? 12 : hour).toString() + ":" + minutes;
    }
}
