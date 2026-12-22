import Toybox.Lang;
import Toybox.WatchUi;

// Layout picker: the presets plus Custom (the per-value placements set
// in Garmin Connect). Item ids are the RacePaceCalc.LAYOUT_* values.
// Full screen only (see RacePaceMainMenu.addLayoutItem()).
(:fullOnly)
class RacePaceLayoutMenu extends WatchUi.Menu2 {
    // Indexed by RacePaceCalc.LAYOUT_*.
    static const NAMES = ["Race", "Training", "Power", "Custom"] as Array<String>;

    public function initialize() {
        Menu2.initialize({:title => "Layout"});
        for (var i = 0; i < NAMES.size(); i += 1) {
            addItem(new WatchUi.MenuItem(NAMES[i], null, i, {}));
        }
        setFocus(RacePaceCalc.getLayout());
    }
}

(:fullOnly)
class RacePaceLayoutMenuDelegate extends WatchUi.Menu2InputDelegate {
    public function initialize() {
        Menu2InputDelegate.initialize();
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        RacePaceCalc.setLayout(menuItem.getId() as Number);
        // The field rebuilds its rows on the next update.
        RacePaceCalc.settingsVersion += 1;
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
    }
}
