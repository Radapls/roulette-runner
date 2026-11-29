using Toybox.WatchUi;
using Toybox.Application;

// Distance picker: marathon, half, 10K, 5K. Uses the shared picker layout.
class RouletteDistanceView extends RoulettePickerView {
    function initialize() {
        RoulettePickerView.initialize();
    }

    function onShow() {
        _labels = [
            WatchUi.loadResource(Rez.Strings.DistanceMarathon),
            WatchUi.loadResource(Rez.Strings.DistanceHalfMarathon),
            WatchUi.loadResource(Rez.Strings.DistanceTenKm),
            WatchUi.loadResource(Rez.Strings.DistanceFiveKm)
        ];
        _icons = [-1, -1, -1, -1];   // no icon: the labels get the full pill
    }
}

class RouletteDistanceDelegate extends RoulettePickerDelegate {
    private var _wheel;

    // wheel is the open wheel view, or null when picking from the start screen
    function initialize(v, wheel) {
        RoulettePickerDelegate.initialize(v);
        _wheel = wheel;
    }

    function choose(index) {
        var data = [Rez.JsonData.marathon, Rez.JsonData.halfMarathon, Rez.JsonData.tenKm, Rez.JsonData.fiveKm];
        Application.getApp().setSelectedRouletteData(Application.loadResource(data[index]));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        if (_wheel != null) {
            _wheel.updateDistanceData();
        } else {
            // Picked from the start screen: go straight to the spin
            var wheel = new RouletteRunnerView();
            WatchUi.pushView(wheel, new RouletteRunnerDelegate(wheel), WatchUi.SLIDE_IMMEDIATE);
            wheel.onShow();
            new RouletteRunnerMenuDelegate(wheel).startRouletteSpin();
        }
    }
}
