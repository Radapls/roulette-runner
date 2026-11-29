using Toybox.Attention;
using Toybox.Math;
using Toybox.System;
using Toybox.WatchUi;

public var randomIndex = 3;
public var timer;
public var isAnimating = false;
public var animationFinished = false;
public var interval = 50;        // Connect IQ's minimum timer interval (50 ms, about 20 fps)
public var wheelOffset = 0.0;    // ball angle in degrees
public var ballDrop = 0.0;       // 0 = ball on the outer rail, 1 = ball in the slot ring
public var wheelRotation = 0.0;  // wheel angle in degrees; turns opposite to the ball

// Both the ball and the wheel follow a cubic ease-out over the same SPIN_TICKS:
// fast at launch, then slowing smoothly until they stop. The ball lands exactly
// in the chosen pocket and the wheel ends with that pocket under it.
public const SPIN_TICKS = 240;   // about 8 seconds at 33 ms

public var spinBallStart = 0.0;  // ball angle when the spin starts
public var spinTarget = 0.0;     // ball angle where it stops
public var spinDistance = 1.0;   // total ball travel for this spin
public var spinIndex = 0;        // pocket the ball lands in
public var spinRotStart = 0.0;   // wheel angle when the spin starts
public var spinRotTravel = 0.0;  // total wheel travel (negative: opposite to the ball)
public var spinTick = 0;         // ticks since the spin started

class RouletteRunnerMenuDelegate extends WatchUi.MenuInputDelegate {
	var mainView;

	function initialize(v) {
		MenuInputDelegate.initialize();
		mainView = v;
	}

	// Wrap an angle into [0, 360)
	function wrapDeg(a) {
		var r = a - 360.0 * (a / 360.0).toNumber();
		if (r < 0) { r += 360.0; }
		return r;
	}

	// Smooth 0..1 ramp between edges a and b
	function smooth(a, b, x) {
		var t = (x - a) / (b - a);
		if (t < 0) { t = 0.0; }
		if (t > 1) { t = 1.0; }
		return t * t * (3.0 - 2.0 * t);
	}

	function startRouletteSpin() {
        isAnimating = true;
        animationFinished = false;
        spinTick = 0;

        // Every spin launches from the same point at the top of the rail
        spinBallStart = 0.0;
        wheelOffset = spinBallStart;
        ballDrop = 0.0;

        // Pick the pocket first, then roll 3-4 full laps to reach it
        var segAngle = 360.0 / itemSize;
        spinIndex = Math.rand() % itemSize;
        var pocketAngle = spinIndex * segAngle;
        var delta = wrapDeg(pocketAngle - wheelOffset);
        var laps = 3 + Math.rand() % 2;
        spinDistance = laps * 360.0 + delta;
        spinTarget = spinBallStart + spinDistance;

        // Wheel turns the other way: 2-3 laps, ending with the chosen pocket under the ball
        spinRotStart = wheelRotation;
        var wheelDelta = wrapDeg(spinRotStart - (spinTarget - pocketAngle));
        var wheelLaps = 2 + Math.rand() % 2;
        spinRotTravel = -(wheelLaps * 360.0 + wheelDelta);

        timer.start(method(:spinRoulette), interval, true);
    }

    function spinRoulette() {
        spinTick++;
        var t = spinTick.toFloat() / SPIN_TICKS;
        if (t > 1.0) { t = 1.0; }
        var ease = 1.0 - Math.pow(1.0 - t, 3);

        // Ball: cubic ease-out across the spin, so it decelerates into the pocket
        wheelOffset = spinBallStart + spinDistance * ease;

        // The ball stays on the rail while fast, then drops into the slot ring as it slows
        ballDrop = smooth(0.55, 0.95, t);

        // Wheel turns the other way with the same ease
        wheelRotation = spinRotStart + spinRotTravel * ease;

        if (spinTick >= SPIN_TICKS) {
            finishSpin();
            return;
        }

        WatchUi.requestUpdate();
    }

    function finishSpin() {
        timer.stop();
        isAnimating = false;
        animationFinished = true;
        wheelOffset = spinTarget;
        wheelRotation = spinRotStart + spinRotTravel;
        mainView.requestUpdate();
        var success = new RouletteSuccessView(rouletteNumbers[spinIndex]);
        WatchUi.pushView(success, new RouletteSuccessDelegate(success), WatchUi.SLIDE_IMMEDIATE);
    }

	function onMenuItem( item ) {
		if ( item == :spin ) {
			startRouletteSpin();
        }
		else if (item == :distance) {
        var picker = new RouletteDistanceView();
        WatchUi.pushView(picker, new RouletteDistanceDelegate(picker, mainView), WatchUi.SLIDE_IMMEDIATE);
		} else if ( item == :exit ) {
			System.exit();
		}
	}
}
