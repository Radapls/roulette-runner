using Toybox.Graphics;
using Toybox.WatchUi;
using Toybox.Math;
using Toybox.System;
using Toybox.Lang;
using Toybox.Timer;

// ponytail: plain data holder, no getters
class RouletteConfettiParticle {
    var x;
    var y;
    var velocityX;
    var velocityY;
    var size;
    var color;
    var life; // remaining ticks; <= 0 means dead and undrawn

    function initialize(particleSize, particleColor) {
        x = 0.0;
        y = 0.0;
        velocityX = 0.0;
        velocityY = 0.0;
        size = particleSize;
        color = particleColor;
        life = 0;
    }
}

// Shown after the wheel stops. The screen is split in two: restart on top,
// back below. The winning distance sits in a pill on the divider between them.
class RouletteSuccessView extends WatchUi.View {
    private var _particles as Lang.Array<RouletteConfettiParticle> = [];
    // ponytail: one shared palette, instead of a fresh literal per burst
    private var _colors as Lang.Array<Lang.Number> = [BRAND_GOLD, BRAND_GREEN, BRAND_RED, Graphics.COLOR_WHITE];
    private var _frame = 0;
    private var _distance as Lang.String;
    private var _choice = 0;        // 0 = restart (top), 1 = back (bottom)
    private var _restartLabel;
    private var _backLabel;

    function initialize(distance as Lang.String) {
        View.initialize();
        _distance = distance;
    }

    function onShow() {
        _restartLabel = WatchUi.loadResource(Rez.Strings.RestartLabel);
        _backLabel = WatchUi.loadResource(Rez.Strings.BackLabel);
        startConfetti();
    }

    function onHide() {
        if (timer != null) {
            timer.stop();
        }
    }

    function current() {
        return _choice;
    }

    function setChoice(index) {
        _choice = index;
        requestUpdate();
    }

    function startConfetti() {
        _particles = [];

        for (var i = 0; i < 36; i++) {
            _particles.add(new RouletteConfettiParticle(
                (Math.rand() % 3) + 2,
                _colors[Math.rand() % _colors.size()]
            ));
        }

        _frame = 0;
        launchBurst();
        if (timer == null) {
            timer = new Timer.Timer();
        }
        timer.start(method(:advanceConfetti), 50, true);
        WatchUi.requestUpdate();
    }

    // Reuse the whole particle pool as one explosion at a random spot.
    // Every particle gets its own color so bursts read as multicolor.
    function launchBurst() {
        var burstX = ((Math.rand() % 101) - 50).toFloat() / 100.0;   // -0.5..0.5
        var burstY = ((Math.rand() % 101) - 70).toFloat() / 100.0;   // -0.7..0.3

        for (var i = 0; i < _particles.size(); i++) {
            var particle = _particles[i];
            var angle = (Math.rand() % 360).toFloat() * Math.PI / 180;
            var speed = ((Math.rand() % 14) + 4).toFloat() / 100.0;

            particle.x = burstX;
            particle.y = burstY;
            particle.velocityX = speed * Math.cos(angle);
            particle.velocityY = speed * Math.sin(angle);
            particle.color = _colors[Math.rand() % _colors.size()];
            particle.life = 35 + (Math.rand() % 20);
        }
    }

    function advanceConfetti() {
        _frame++;

        // Sequential fireworks: a new burst every ~1.8s
        if (_frame % 55 == 0) {
            launchBurst();
        }

        for (var i = 0; i < _particles.size(); i++) {
            var particle = _particles[i];
            if (particle.life > 0) {
                particle.x += particle.velocityX;
                particle.y += particle.velocityY;
                particle.velocityY += 0.004;
                particle.life--;
            }
        }

        WatchUi.requestUpdate();
    }

    function onUpdate(dc) {
        var w = dc.getWidth();
        var h = dc.getHeight();
        var cx = w / 2;
        var cy = h / 2;
        var screenR = w < h ? w / 2 : h / 2;

        dc.setColor(BRAND_INK, BRAND_INK);
        dc.clear();

        // Divider between the two halves
        dc.setColor(BRAND_GOLD_DIM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawLine(0, cy, w, cy);

        // Restart in the top half, back in the bottom half; the selected one is brighter
        drawOption(dc, cx, h * 0.18, h * 0.33, 0, _restartLabel, _choice == 0, h);
        drawOption(dc, cx, h * 0.68, h * 0.82, 3, _backLabel, _choice == 1, h);

        // Winning distance in a bigger green pill on the divider
        var font = Graphics.FONT_SYSTEM_LARGE;
        var pillH = h * 0.18;
        var pillW = dc.getTextWidthInPixels(_distance, font) + pillH * 1.6;
        dc.setColor(BRAND_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(cx - pillW / 2, cy - pillH / 2, pillW, pillH, pillH / 2);
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawRoundedRectangle(cx - pillW / 2, cy - pillH / 2, pillW, pillH, pillH / 2);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, cy, font, _distance, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);

        drawConfetti(dc, cx, cy, screenR);
    }

    // One option: an icon with its label under it
    function drawOption(dc, cx, iconY, labelY, kind, label, selected, h) {
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        RouletteTheme.drawIcon(dc, kind, cx, iconY, h * 0.05);
        dc.setColor(selected ? Graphics.COLOR_WHITE : 0xCFC6B0, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, labelY, Graphics.FONT_SYSTEM_SMALL, label, Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    function drawConfetti(dc, centerX, centerY, screenR) {
        for (var i = 0; i < _particles.size(); i++) {
            var particle = _particles[i];
            if (particle.life <= 0) {
                continue;
            }
            var particleX = (centerX + particle.x * screenR).toNumber();
            var particleY = (centerY + particle.y * screenR).toNumber();
            var halfSize = particle.size;

            // fillRectangle: no per-frame polygon array for each particle
            dc.setColor(particle.color, Graphics.COLOR_TRANSPARENT);
            dc.fillRectangle(particleX - halfSize, particleY - halfSize, halfSize * 2, halfSize * 2);
        }
    }
}

class RouletteSuccessDelegate extends WatchUi.BehaviorDelegate {
    private var _view;

    function initialize(v) {
        BehaviorDelegate.initialize();
        _view = v;
    }

    function onPreviousPage() {
        _view.setChoice(0);
        return true;
    }

    function onNextPage() {
        _view.setChoice(1);
        return true;
    }

    function onSelect() {
        choose(_view.current());
        return true;
    }

    // Touch: the top half restarts, the bottom half goes back; the middle pill does nothing
    function onTap(clickEvent) {
        var y = clickEvent.getCoordinates()[1];
        var h = System.getDeviceSettings().screenHeight;
        if (y < h * 0.42) {
            choose(0);
        } else if (y > h * 0.58) {
            choose(1);
        }
        return true;
    }

    function choose(index) {
        if (index == 0) {
            // Restart: close the success screen and the wheel, back to the start screen
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else {
            // Back: return to the wheel that shows the result
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        }
    }

    function onBack() {
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        return true;
    }
}
