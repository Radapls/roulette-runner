using Toybox.Application;
using Toybox.Lang;
using Toybox.WatchUi;
using Toybox.Timer;

// Brand palette (from success_badge.svg), shared by the wheel and the success screen
public const BRAND_INK = 0x111111;
public const BRAND_GOLD = 0xF2C62D;
public const BRAND_GOLD_DIM = 0x6B5510;
public const BRAND_GREEN = 0x00AA00;
public const BRAND_GREEN_DARK = 0x05531A;
public const BRAND_RED = 0xCC0000;
public const BRAND_WOOD = 0x6B3F1D;
public const BRAND_WOOD_DARK = 0x3E220E;

class RouletteRunnerApp extends Application.AppBase {
    private var _selectedRouletteData = null;

    function initialize() {
        AppBase.initialize();
    }

    function getSelectedRouletteData() {
        if (_selectedRouletteData == null) {
            _selectedRouletteData = Application.loadResource(Rez.JsonData.fiveKm);
        }
        return _selectedRouletteData;
    }

    function setSelectedRouletteData(data) {
        _selectedRouletteData = data;
    }

    function getInitialView() {
        var view = new RouletteStartView();
        return [view, new RouletteStartDelegate(view)];
    }
}