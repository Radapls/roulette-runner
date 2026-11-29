using Toybox.Graphics;
using Toybox.Math;

// Shared look: the wood-table background used on the picker and the success screen
module RouletteTheme {
    // Wood table: a warm light falloff from the upper left, then grain lines
    function drawWood(dc, w, h) {
        dc.setColor(0x3E220E, 0x3E220E);
        dc.clear();

        // Concentric layers, each lighter and smaller, centered up-left
        var glow = [0x46280F, 0x4E2D13, 0x573316];
        for (var i = 0; i < glow.size(); i++) {
            dc.setColor(glow[i], Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(w * 0.4, h * 0.35, w * (0.9 - 0.25 * i));
        }

        // Grain: wavy lines across the board, a dark line with a light line beside it
        for (var k = 0; k < 7; k++) {
            var y0 = h * (0.08 + 0.13 * k);
            var x1 = 0.0;
            var y1 = y0;
            for (var s = 1; s <= 12; s++) {
                var x2 = w * s / 12;
                var y2 = y0 + 5 * Math.sin(s * 0.9 + k * 1.7);
                dc.setColor(0x3E220E, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(x1, y1, x2, y2);
                dc.setColor(0x9A6A3A, Graphics.COLOR_TRANSPARENT);
                dc.drawLine(x1, y1 + 2, x2, y2 + 2);
                x1 = x2;
                y1 = y2;
            }
        }
    }


    // Icon per kind: 0 = spin/restart (two arrows around a circle), 1 = distance (ruler),
    // 2 = exit (cross), 3 = back (arrow pointing left)
    function drawIcon(dc, kind, x, y, s) {
        dc.setPenWidth(2);
        if (kind == 0) {
            drawTurnArrow(dc, x, y, s, 165, 30);
            drawTurnArrow(dc, x, y, s, 345, 210);
        } else if (kind == 1) {
            dc.drawRectangle(x - s, y - s * 0.4, s * 2, s * 0.8);
            for (var k = 1; k < 4; k++) {
                var tx = x - s + k * s * 0.5;
                var len = k == 2 ? s * 0.5 : s * 0.3;
                dc.drawLine(tx, y - s * 0.4, tx, y - s * 0.4 + len);
            }
        } else if (kind == 3) {
            dc.drawLine(x - s, y, x + s, y);
            dc.drawLine(x - s, y, x - s * 0.3, y - s * 0.7);
            dc.drawLine(x - s, y, x - s * 0.3, y + s * 0.7);
        } else {
            dc.drawLine(x - s * 0.7, y - s * 0.7, x + s * 0.7, y + s * 0.7);
            dc.drawLine(x - s * 0.7, y + s * 0.7, x + s * 0.7, y - s * 0.7);
        }
    }

    // Thick clockwise arc from angle "from" down to "to" (degrees, screen angles),
    // with a filled triangle head at its end
    function drawTurnArrow(dc, x, y, s, from, to) {
        var rOut = s;
        var rIn = s * 0.74;
        var n = 14;
        var pts = [];
        for (var i = 0; i <= n; i++) {
            var a = (from + (to - from) * i / n) * Math.PI / 180;
            pts.add([x + rOut * Math.cos(a), y - rOut * Math.sin(a)]);
        }
        for (var i = n; i >= 0; i--) {
            var a = (from + (to - from) * i / n) * Math.PI / 180;
            pts.add([x + rIn * Math.cos(a), y - rIn * Math.sin(a)]);
        }
        dc.fillPolygon(pts);

        // Head at the end: tip ahead along the clockwise tangent, base across the band
        var e = to * Math.PI / 180;
        var rm = (rOut + rIn) / 2;
        var mx = x + rm * Math.cos(e);
        var my = y - rm * Math.sin(e);
        var tx = Math.sin(e);
        var ty = Math.cos(e);
        var nx = Math.cos(e);
        var ny = -Math.sin(e);
        var hw = s * 0.36;
        var bx = mx - tx * s * 0.1;
        var by = my - ty * s * 0.1;
        dc.fillPolygon([
            [mx + tx * s * 0.5, my + ty * s * 0.5],
            [bx + nx * hw, by + ny * hw],
            [bx - nx * hw, by - ny * hw]
        ]);
    }

}
