import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

class RingView extends WatchUi.WatchFace {
    // Ring: 300 degrees, clockwise from lower left, open at the bottom.
    private const RING_START = 240;
    private const RING_SWEEP = 300;
    private const RING_RADIUS = 122;
    private const RING_WIDTH = 8;

    // Text baselines on the 260 x 260 screen.
    private const TOP_Y = 68;
    private const TIME_Y = 157;
    private const MIDDLE_Y = 200;
    private const RING_Y = 240;

    // "base" printed by tools/make_fonts.py, the distance from a font's top to its baseline.
    private const TOP_BASE = 20;
    private const TIME_BASE = 55;
    private const MIDDLE_BASE = 22;
    private const RING_BASE = 20;

    // Icons: line height, gap to the text, and how far above the baseline digits are centered.
    private const ICON_SIZE = 24;
    private const ICON_GAP = 5;
    private const ICON_RISE = 8;

    private var _timeFont as FontType;
    private var _topFont as FontType;
    private var _middleFont as FontType;
    private var _ringFont as FontType;
    private var _iconFont as FontType?;

    private var _data as WatchData = new WatchData();
    private var _theme as Theme = new Theme(0, 0);
    private var _top as Number = DATA_DATE;
    private var _middle as Number = DATA_STEPS;
    private var _ring as Number = DATA_BODY_BATTERY;
    private var _ringStyle as Number = STYLE_CLEAN;
    private var _dateFormat as Number = 0;

    function initialize() {
        WatchFace.initialize();
        _timeFont = WatchUi.loadResource(Rez.Fonts.TimeFont) as FontType;
        _topFont = WatchUi.loadResource(Rez.Fonts.TopFont) as FontType;
        _middleFont = WatchUi.loadResource(Rez.Fonts.MiddleFont) as FontType;
        _ringFont = WatchUi.loadResource(Rez.Fonts.RingFont) as FontType;
    }

    // Also runs when returning from the settings menu.
    function onShow() as Void {
        _theme = new Theme(Settings.get(Settings.BACKGROUND), Settings.get(Settings.ACCENT));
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

    function onUpdate(dc as Dc) as Void {
        var clock = System.getClockTime();
        _data.refresh(clock.min);

        dc.setColor(_theme.background, _theme.background);
        dc.clear();
        dc.setAntiAlias(true);

        var percent = _data.percent(_ring);
        var accent = _theme.accent(_ring, percent);
        drawRing(dc, percent, accent);
        var icons = _iconFont != null;
        drawData(dc, _topFont, TOP_Y, TOP_BASE, _top, _data.text(_top, _dateFormat, icons), _theme.muted);
        drawCentered(dc, _timeFont, TIME_Y - TIME_BASE, formatTime(clock), _theme.text);
        drawData(dc, _middleFont, MIDDLE_Y, MIDDLE_BASE, _middle, _data.text(_middle, _dateFormat, icons), _theme.text);
        // An icon plus five digits only fits between the ring's ends in the smaller size.
        var ringText = _data.ringText(_ring);
        var small = icons && ringText.length() > 5;
        drawData(dc, small ? _topFont : _ringFont, RING_Y, small ? TOP_BASE : RING_BASE, _ring, ringText, accent);
    }

    private function drawRing(dc as Dc, percent as Number?, color as Number) as Void {
        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var filled = percent == null ? 0 : percent;

        dc.setColor(_theme.muted, Graphics.COLOR_TRANSPARENT);
        if (_ringStyle == STYLE_LINE) {
            dc.setPenWidth(2);
            dc.drawArc(cx, cy, RING_RADIUS, Graphics.ARC_CLOCKWISE, RING_START, RING_START - RING_SWEEP + 360);
        } else if (_ringStyle == STYLE_DOTS) {
            // One dot every 10%, only where the ring has not reached.
            for (var i = filled == 0 ? 0 : filled + 1; i <= 100; i++) {
                if (i % 10 == 0) {
                    var angle = Math.toRadians(RING_START - i * RING_SWEEP / 100);
                    dc.fillCircle(cx + RING_RADIUS * Math.cos(angle), cy - RING_RADIUS * Math.sin(angle), 3);
                }
            }
        }

        // Equal start and end angles would draw a full circle, so skip an empty ring.
        if (filled > 0) {
            var end = (RING_START - filled * RING_SWEEP / 100 + 360) % 360;
            dc.setPenWidth(RING_WIDTH);
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
            dc.drawArc(cx, cy, RING_RADIUS, Graphics.ARC_CLOCKWISE, RING_START, end);
        }
    }

    // A slot's text, centered together with its icon when icons are on.
    private function drawData(dc as Dc, font as FontType, baseline as Number, base as Number, type as Number,
                              text as String, color as Number) as Void {
        var iconFont = _iconFont;
        if (iconFont == null || type == DATA_DATE || type == DATA_NOTHING) {
            drawCentered(dc, font, baseline - base, text, color);
            return;
        }
        var icon = type.toString();
        var iconWidth = dc.getTextWidthInPixels(icon, iconFont) + ICON_GAP;
        var x = (dc.getWidth() - iconWidth - dc.getTextWidthInPixels(text, font)) / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(x, baseline - ICON_RISE - ICON_SIZE / 2, iconFont, icon, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(x + iconWidth, baseline - base, font, text, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawCentered(dc as Dc, font as FontType, top as Number, text as String, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, top, font, text, Graphics.TEXT_JUSTIFY_CENTER);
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
