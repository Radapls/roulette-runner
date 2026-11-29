using Toybox.WatchUi;
using Toybox.System;

// First screen: Spin, Distance or Exit. The shared picker draws it.
class RouletteStartView extends RoulettePickerView {
    function initialize() {
        RoulettePickerView.initialize();
    }

    function onShow() {
        _labels = [
            WatchUi.loadResource(Rez.Strings.SpinMenuLabel),
            WatchUi.loadResource(Rez.Strings.DistancesMenuLabel),
            WatchUi.loadResource(Rez.Strings.ExitMenuLabel)
        ];
        _icons = [0, 1, 2];
    }
}

class RouletteStartDelegate extends RoulettePickerDelegate {
    function initialize(v) {
        RoulettePickerDelegate.initialize(v);
    }

    function choose(index) {
        if (index == 0) {
            startSpin();
        } else if (index == 1) {
            var picker = new RouletteDistanceView();
            WatchUi.pushView(picker, new RouletteDistanceDelegate(picker, null), WatchUi.SLIDE_IMMEDIATE);
        } else {
            System.exit();
        }
    }

    // Show the wheel and start its spin straight away
    function startSpin() {
        var wheel = new RouletteRunnerView();
        WatchUi.pushView(wheel, new RouletteRunnerDelegate(wheel), WatchUi.SLIDE_IMMEDIATE);
        wheel.onShow();   // loads the chosen distance, so the spin knows the pocket count
        new RouletteRunnerMenuDelegate(wheel).startRouletteSpin();
    }
}
