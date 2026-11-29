using Toybox.Graphics;
using Toybox.WatchUi;
using Toybox.System;
using Toybox.Math;
using Toybox.Lang;

// Shared picker: a gold pill with an optional icon and a label, chevrons where
// the selection can still move, and touch or button input. The pill grows with
// its label, so longer words in other languages fit. Subclasses fill in the
// items and decide what a choice does.
class RoulettePickerView extends WatchUi.View {
    protected var _index = 0;
    protected var _labels as Lang.Array<Lang.String> = [];
    protected var _icons as Lang.Array<Lang.Number> = [];   // kind 0-2, or -1 for no icon

    // Pill bounds from the last draw, used for touch
    private var _pillX = 0.0;
    private var _pillY = 0.0;
    private var _pillW = 0.0;
    private var _pillH = 0.0;

    // Bold label fonts, created on first draw (system fonts if unavailable)
    private var _big = null;
    private var _small = null;

    function initialize() {
        View.initialize();
    }

    function current() {
        return _index;
    }

    function move(step) {
        var n = _index + step;
        if (n >= 0 && n < _labels.size()) {
            _index = n;
            requestUpdate();
        }
    }

    // True when (x, y) falls inside the pill as it was last drawn
    function inPill(x, y) {
        if (_pillW <= 0) {
            return false;
        }
        return x >= _pillX && x <= _pillX + _pillW && y >= _pillY && y <= _pillY + _pillH;
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;

        RouletteTheme.drawWood(dc, w, h);

        // Size the pill to its label: icon, gap and padding around the text,
        // within half to 90% of the screen width. A label too long for the small
        // font uses the tiny font instead.
        var label = _labels[_index];
        var kind = _icons[_index];
        // Bold font sized to the system font it replaces, so the text keeps its size
        if (_big == null) {
            var sysH = dc.getFontHeight(Graphics.FONT_SYSTEM_SMALL);
            _big = Graphics.getVectorFont({:face => ["RobotoCondensedBold"], :size => (sysH * 1.1).toNumber()});
            _small = Graphics.getVectorFont({:face => ["RobotoCondensedBold"], :size => (sysH * 0.9).toNumber()});
        }
        var font = _big != null ? _big : Graphics.FONT_SYSTEM_SMALL;
        var pillH = h * 0.2;
        var iconS = kind < 0 ? 0 : pillH * 0.22;
        var gap = iconS;
        var pad = pillH * 0.6;
        var maxW = w * 0.9;
        var textW = dc.getTextWidthInPixels(label, font);
        if (textW + iconS * 2 + gap + pad * 2 > maxW) {
            font = _small != null ? _small : Graphics.FONT_SYSTEM_TINY;
            textW = dc.getTextWidthInPixels(label, font);
        }
        var pillW = textW + iconS * 2 + gap + pad * 2;
        if (pillW > maxW) {
            pillW = maxW;
        } else if (pillW < w * 0.5) {
            pillW = w * 0.5;
        }
        var pillX = cx - pillW / 2;
        var pillY = cy - pillH / 2;
        _pillX = pillX;
        _pillY = pillY;
        _pillW = pillW;
        _pillH = pillH;

        // Chip: colored fill with a gold outline
        dc.setColor(chipColor(_index), Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(pillX, pillY, pillW, pillH, pillH / 2);
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(pillX, pillY, pillW, pillH, pillH / 2);

        // Icon (if any) and label, centered as a group
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        var startX = cx - (iconS * 2 + gap + textW) / 2;
        if (kind >= 0) {
            RouletteTheme.drawIcon(dc, kind, startX + iconS, cy, iconS);
        }
        dc.drawText(
            startX + iconS * 2 + gap,
            cy,
            font,
            label,
            Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER
        );

        // Chevrons only where UP or DOWN would move the selection
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(3);
        if (_index > 0) {
            drawChevron(dc, cx, h * 0.2, -1);
        }
        if (_index < _labels.size() - 1) {
            drawChevron(dc, cx, h * 0.8, 1);
        }
        dc.setPenWidth(1);
    }

    // Chips cycle green, red, black by position
    function chipColor(index) {
        var colors = [BRAND_GREEN, BRAND_RED, BRAND_INK];
        return colors[index % 3];
    }

    // Two strokes forming a chevron; dir -1 points up, 1 points down
    function drawChevron(dc, cx, cy, dir) {
        var s = dc.getWidth() * 0.05;
        dc.drawLine(cx - s, cy - dir * s / 2, cx, cy + dir * s / 2);
        dc.drawLine(cx, cy + dir * s / 2, cx + s, cy - dir * s / 2);
    }
}

// Button and touch input for any picker. Subclasses override choose(index).
class RoulettePickerDelegate extends WatchUi.BehaviorDelegate {
    protected var _view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        _view = v;
    }

    function onPreviousPage() {
        _view.move(-1);
        return true;
    }

    function onNextPage() {
        _view.move(1);
        return true;
    }

    function onSelect() {
        choose(_view.current());
        return true;
    }

    // Touch: only the pill is tappable; a tap on it performs the choice
    function onTap(clickEvent) {
        var c = clickEvent.getCoordinates();
        if (_view.inPill(c[0], c[1])) {
            choose(_view.current());
        }
        return true;
    }

    // Touch: swipe up moves to the next choice, swipe down to the previous one
    function onSwipe(swipeEvent) {
        var d = swipeEvent.getDirection();
        if (d == WatchUi.SWIPE_UP) {
            _view.move(1);
        } else if (d == WatchUi.SWIPE_DOWN) {
            _view.move(-1);
        }
        return true;
    }

    function choose(index) {
    }
}
