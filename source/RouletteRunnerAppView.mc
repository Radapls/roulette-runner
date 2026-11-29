using Toybox.Graphics;
using Toybox.WatchUi;
using Toybox.Math;
using Toybox.System;
using Toybox.Application;
using Toybox.Lang;


public var rouletteNumbers as Lang.Array<Lang.String> = [];
public var itemSize as Lang.Number = 0;

// Wheel shape is precomputed once per distance profile as unit vectors around
// the circle. Each frame the wheel is drawn by rotating those vectors by
// wheelRotation, so the spin needs no per-frame trig or geometry rebuild.
// Layout, outside in: number track, slot ring (where the ball lands), hub.
class RouletteRunnerView extends WatchUi.View {
    private var _centerX = 0;
    private var _centerY = 0;
    private var _wheelR = 0;
    private var _numIn = 0;      // inner edge of the number track
    private var _numOut = 0;     // outer edge of the number track (the wooden rail sits outside it)
    private var _slotOut = 0;    // outer edge of the slot ring
    private var _slotIn = 0;     // inner edge of the slot ring
    private var _hubR = 0;
    private var _labelR = 0;
    private var _slotMid = 0.0;  // where the ball settles, mid slot ring
    private var _segAngle = 0.0;
    private var _steps = 2;
    private var _hubRef = null;   // cached hub bitmap
    private var _hubSize = 0;
    private var _quad as Lang.Array<Lang.Array<Lang.Float>> = [[0.0, 0.0], [0.0, 0.0], [0.0, 0.0], [0.0, 0.0]];   // reused polygon, no per-wedge allocation
    private var _ptCos as Lang.Array<Lang.Float> = [];   // per segment, per sub-step boundary (index i * (_steps + 1) + s)
    private var _ptSin as Lang.Array<Lang.Float> = [];
    private var _labCos as Lang.Array<Lang.Float> = [];  // per segment: label direction
    private var _labSin as Lang.Array<Lang.Float> = [];
    private var _labDeg as Lang.Array<Lang.Float> = [];  // per segment: label angle, degrees
    private var _labelFont as Graphics.VectorFont or Null = null;                        // vector font for radial labels
    private var _geomStale = true;

    function initialize() {
        View.initialize();
    }

    function onShow() {
        var app = Application.getApp();
        rouletteNumbers = app.getSelectedRouletteData();

        if (rouletteNumbers == null || rouletteNumbers.size() == 0) {
            // Fallback to default if nothing selected
            rouletteNumbers = Application.loadResource(Rez.JsonData.fiveKm);
        }

        itemSize = rouletteNumbers.size();
    }

    function onLayout(dc) {
        setLayout(Rez.Layouts.MainLayout(dc));
    }

    function getPositionAngle(pos) {
        return (pos * 360.0 / itemSize) - 90;
    }

    function buildGeometry(dc) {
        _centerX = dc.getWidth() / 2;
        _centerY = dc.getHeight() / 2;
        var screenR = dc.getWidth() < dc.getHeight() ? dc.getWidth() / 2 : dc.getHeight() / 2;
        _wheelR = screenR - 1;
        _numIn = (screenR * 0.60).toNumber();
        _numOut = _wheelR - 14;
        _slotOut = _numIn - 2;
        _slotIn = (screenR * 0.34).toNumber();
        _hubR = (screenR * 0.30).toNumber();
        _labelR = (screenR * 0.80).toNumber();
        _slotMid = screenR * 0.45;
        _segAngle = 360.0 / itemSize;

        // Two sub-polygons per segment is enough for the chord to stay under
        // the 2px gold ring (three only for segments wider than 60 degrees).
        _steps = _segAngle > 60.0 ? 3 : 2;

        _ptCos = [];
        _ptSin = [];
        _labCos = [];
        _labSin = [];
        _labDeg = [];
        _labelFont = Graphics.getVectorFont({
            :face => ["RobotoCondensedBold", "RobotoCondensedRegular"],
            :size => (screenR * 0.12).toNumber()
        });

        for (var i = 0; i < itemSize; i++) {
            _labDeg.add(getPositionAngle(i));
            var startDeg = getPositionAngle(i) - _segAngle / 2;
            var stepDeg = _segAngle / _steps;
            for (var s = 0; s <= _steps; s++) {
                var a = (startDeg + s * stepDeg) * Math.PI / 180;
                _ptCos.add(Math.cos(a));
                _ptSin.add(Math.sin(a));
            }

            var labRad = getPositionAngle(i) * Math.PI / 180;
            _labCos.add(Math.cos(labRad));
            _labSin.add(Math.sin(labRad));
        }
    }

    // Point at radius r on a unit vector (c, s), rotated by the wheel angle (cr, sr)
    function ptX(c, s, r, cr, sr) {
        return _centerX + r * (c * cr - s * sr);
    }

    function ptY(c, s, r, cr, sr) {
        return _centerY + r * (s * cr + c * sr);
    }

    // Filled sector of segment i between radii rIn and rOut
    function fillBand(dc, i, per, rIn, rOut, cr, sr) {
        var q = _quad;
        for (var s = 0; s < _steps; s++) {
            var a = i * per + s;
            var b = a + 1;
            q[0][0] = ptX(_ptCos[a], _ptSin[a], rIn, cr, sr);
            q[0][1] = ptY(_ptCos[a], _ptSin[a], rIn, cr, sr);
            q[1][0] = ptX(_ptCos[a], _ptSin[a], rOut, cr, sr);
            q[1][1] = ptY(_ptCos[a], _ptSin[a], rOut, cr, sr);
            q[2][0] = ptX(_ptCos[b], _ptSin[b], rOut, cr, sr);
            q[2][1] = ptY(_ptCos[b], _ptSin[b], rOut, cr, sr);
            q[3][0] = ptX(_ptCos[b], _ptSin[b], rIn, cr, sr);
            q[3][1] = ptY(_ptCos[b], _ptSin[b], rIn, cr, sr);
            dc.fillPolygon(q);
        }
    }

    // Divider spoke between radii rIn and rOut at the start of segment i
    function drawSpoke(dc, i, per, rIn, rOut, cr, sr) {
        var a = i * per;
        dc.drawLine(
            ptX(_ptCos[a], _ptSin[a], rIn, cr, sr), ptY(_ptCos[a], _ptSin[a], rIn, cr, sr),
            ptX(_ptCos[a], _ptSin[a], rOut, cr, sr), ptY(_ptCos[a], _ptSin[a], rOut, cr, sr)
        );
    }

    function onUpdate(dc) {
        View.onUpdate(dc);
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        if (_geomStale) {
            buildGeometry(dc);
            _geomStale = false;
        }

        // Wheel rotation applied once per frame to the precomputed vectors
        var rot = wheelRotation * Math.PI / 180;
        var cr = Math.cos(rot);
        var sr = Math.sin(rot);
        var per = _steps + 1;

        // Hub: the wood dish and gold cap come from a cached bitmap, drawn first so
        // the wedges sit over its corners. Spokes, spinner arms and center turn live.
        if (_hubRef == null) {
            buildHub();
        }
        var c = _hubSize / 2;
        dc.drawBitmap(_centerX - c, _centerY - c, _hubRef.get());

        var hr = _hubR - 1;
        dc.setColor(BRAND_GOLD_DIM, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);
        for (var k = 0; k < 10; k++) {
            var sa = (k * 36 + wheelRotation) * Math.PI / 180;
            dc.drawLine(
                _centerX + hr * 0.4 * Math.cos(sa), _centerY + hr * 0.4 * Math.sin(sa),
                _centerX + hr * Math.cos(sa), _centerY + hr * Math.sin(sa)
            );
        }

        // Five spinner arms with knobs, then the gold center ball
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(5);
        var arms = [-90, -18, 54, 126, 198];
        for (var a = 0; a < arms.size(); a++) {
            var rad = (arms[a] + wheelRotation) * Math.PI / 180;
            var tx = _centerX + hr * 0.8 * Math.cos(rad);
            var ty = _centerY + hr * 0.8 * Math.sin(rad);
            dc.drawLine(_centerX, _centerY, tx, ty);
            dc.fillCircle(tx.toNumber(), ty.toNumber(), 5);
        }
        dc.setPenWidth(1);
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(_centerX, _centerY, (hr * 0.2).toNumber());
        dc.setColor(0xFBE58F, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((_centerX - hr * 0.06).toNumber(), (_centerY - hr * 0.06).toNumber(), 3);


        // Number track: alternating colors like a roulette.
        // Highlight only once the ball has stopped (isAnimating false).
        for (var i = 0; i < itemSize; i++) {
            dc.setColor(i % 2 == 0 ? BRAND_RED : BRAND_INK, Graphics.COLOR_TRANSPARENT);
            fillBand(dc, i, per, _numIn, _numOut, cr, sr);
        }

        // Slot ring: green pockets, where the ball stops
        dc.setColor(BRAND_GREEN_DARK, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < itemSize; i++) {
            fillBand(dc, i, per, _slotIn, _slotOut, cr, sr);
        }

        // Gold rings between the bands, and around the hub
        dc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawCircle(_centerX, _centerY, _wheelR);
        dc.drawCircle(_centerX, _centerY, _numIn);
        dc.drawCircle(_centerX, _centerY, _slotOut);
        dc.drawCircle(_centerX, _centerY, _slotIn);
        dc.drawCircle(_centerX, _centerY, _hubR);

        // Dividers between number sectors and between slots
        for (var i = 0; i < itemSize; i++) {
            drawSpoke(dc, i, per, _numIn, _numOut, cr, sr);
            drawSpoke(dc, i, per, _slotIn, _slotOut, cr, sr);
        }
        dc.setPenWidth(1);

        // Labels on the number track, set radially and rotating with the wheel
        for (var i = 0; i < itemSize; i++) {
            dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);

            var lx = ptX(_labCos[i], _labSin[i], _labelR, cr, sr);
            var ly = ptY(_labCos[i], _labSin[i], _labelR, cr, sr);
            if (_labelFont != null) {
                // Numbers read radially like a real table: the baseline runs tangent,
                // so glyph tops point outward. Angle is CCW from 3 o'clock; the wheel's
                // screen angle is clockwise, hence the sign flip, and -90 turns the baseline tangent.
                var baseDeg = -(_labDeg[i] + wheelRotation) - 90;
                dc.drawAngledText(
                    lx, ly, _labelFont, rouletteNumbers[i],
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                    baseDeg
                );
            } else {
                dc.drawText(
                    lx, ly, Graphics.FONT_SYSTEM_XTINY, rouletteNumbers[i],
                    Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER
                );
            }
        }

        // Ball track: the ball starts on the rail at the outer edge, drops to the
        // slot ring as it slows (ballDrop).
        // Wooden rail: a 14px brown band on the outer edge, with thin grain rings
        var railR = _wheelR - 7;
        dc.setPenWidth(14);
        dc.setColor(BRAND_WOOD, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(_centerX, _centerY, railR);
        dc.setPenWidth(1);
        dc.setColor(BRAND_WOOD_DARK, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(_centerX, _centerY, railR - 4);
        dc.drawCircle(_centerX, _centerY, railR + 4);

        // The ball's angle is fixed to the screen, so it moves over the spinning wheel.
        var ballRad = (wheelOffset - 90) * Math.PI / 180;
        var ballR = railR - (railR - _slotMid) * ballDrop;
        var bx = (_centerX + ballR * Math.cos(ballRad)).toNumber();
        var by = (_centerY + ballR * Math.sin(ballRad)).toNumber();
        // Shaded steel sphere: dark rim, mid-tone body, light falloff, specular spot
        dc.setColor(0x3A3A3A, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(bx, by, 10);
        dc.setColor(0x8C8C8C, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(bx, by, 9);
        dc.setColor(0xD0D0D0, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(bx - 2, by - 2, 6);
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(bx - 3, by - 3, 2);

    }

    // Static hub parts, drawn once into a square bitmap. Its corners are black,
    // the same as the gap between the hub and the slot ring they sit in.
    function buildHub() {
        _hubSize = (_hubR * 2 + 2).toNumber();
        _hubRef = Graphics.createBufferedBitmap({:width => _hubSize, :height => _hubSize});
        var bdc = _hubRef.get().getDc();
        var c = _hubSize / 2;
        var hr = _hubR - 1;
        bdc.setColor(0x000000, 0x000000);
        bdc.clear();
        bdc.setColor(BRAND_WOOD, Graphics.COLOR_TRANSPARENT);
        bdc.fillCircle(c, c, hr);
        bdc.setColor(BRAND_WOOD_DARK, Graphics.COLOR_TRANSPARENT);
        bdc.drawCircle(c, c, (hr * 0.7).toNumber());
        bdc.setColor(BRAND_GOLD_DIM, Graphics.COLOR_TRANSPARENT);
        bdc.fillCircle(c, c, (hr * 0.36).toNumber());
        bdc.setColor(BRAND_GOLD, Graphics.COLOR_TRANSPARENT);
        bdc.fillCircle(c, c, (hr * 0.32).toNumber());
    }

    function updateDistanceData() {
        var app = Application.getApp();
        rouletteNumbers = app.getSelectedRouletteData();

        if (rouletteNumbers == null || rouletteNumbers.size() == 0) {
            rouletteNumbers = Application.loadResource(Rez.JsonData.fiveKm);
        }

        itemSize = rouletteNumbers.size();
        _geomStale = true; // rebuild geometry for the new profile

        requestUpdate();
    }

}
