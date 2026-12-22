import Toybox.Lang;
import Toybox.WatchUi;

// Common race distances plus a custom option that opens a value menu.
class RacePaceDistanceMenu extends WatchUi.Menu2 {
    public function initialize() {
        Menu2.initialize({:title => "Race Distance"});
        addItem(new WatchUi.MenuItem("5K", null, :d5k, {}));
        addItem(new WatchUi.MenuItem("10K", null, :d10k, {}));
        addItem(new WatchUi.MenuItem("Half Marathon", null, :dHalf, {}));
        addItem(new WatchUi.MenuItem("Marathon", null, :dFull, {}));
        addItem(new WatchUi.MenuItem("Custom", null, :dCustom, {}));
    }
}

class RacePaceDistanceMenuDelegate extends WatchUi.Menu2InputDelegate {
    public function initialize() {
        Menu2InputDelegate.initialize();
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        var id = menuItem.getId();
        if (id == :d5k) {
            RacePaceCalc.setRaceDistanceM(5000.0);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :d10k) {
            RacePaceCalc.setRaceDistanceM(10000.0);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :dHalf) {
            RacePaceCalc.setRaceDistanceM(21097.5);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :dFull) {
            RacePaceCalc.setRaceDistanceM(42195.0);
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :dCustom) {
            openCustom();
        }
    }

    (:fullOnly)
    private function openCustom() as Void {
        WatchUi.pushView(new RacePaceCustomDistanceMenu(), new RacePaceCustomDistanceMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }

    // 32 KB watches: whole km/mi only, from one list, because the
    // units-and-tenths picker doesn't fit in their memory. Tenths can
    // still be set from the phone.
    (:liteOnly)
    private function openCustom() as Void {
        var whole = (RacePaceCalc.getRaceDistanceM() / RacePaceCalc.unitDistanceMeters()).toNumber();
        WatchUi.pushView(
            new RacePaceValueMenu("Distance (" + RacePaceCalc.unitLabel() + ")", 1, 200, whole, "%d"),
            new RacePaceValueMenuDelegate(method(:onCustomPicked)),
            WatchUi.SLIDE_IMMEDIATE
        );
    }

    // Public: see RacePaceTimeMenu.onHoursPicked for why.
    (:liteOnly)
    public function onCustomPicked(value as Number) as Void {
        RacePaceCalc.setRaceDistanceM(value * RacePaceCalc.unitDistanceMeters());
    }
}
