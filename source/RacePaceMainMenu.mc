import Toybox.Lang;
import Toybox.WatchUi;

class RacePaceMainMenu extends WatchUi.Menu2 {
    public function initialize() {
        Menu2.initialize({:title => "RacePace Settings"});
        addItem(new WatchUi.MenuItem("Race Distance", RacePaceCalc.formatDistance(RacePaceCalc.getRaceDistanceM()), :distance, {}));
        addItem(new WatchUi.MenuItem("Finish Time", RacePaceCalc.formatDuration(RacePaceCalc.getFinishTimeSec()), :finishTime, {}));
        addItem(new WatchUi.MenuItem("Units", unitsLabel(), :units, {}));
        addLayoutItem();
        // Same setting as Pace Alerts in the phone settings.
        addItem(new WatchUi.ToggleMenuItem("Pace Alerts", {:enabled => "On", :disabled => "Off"}, :alerts, RacePaceCalc.getAlertsEnabled(), {}));
    }

    // Layout is picked on the watch only on the full screen. The 32 KB
    // watches don't have the memory for the menu, so there it's set from
    // the phone.
    (:fullOnly)
    private function addLayoutItem() as Void {
        addItem(new WatchUi.MenuItem("Layout", RacePaceLayoutMenu.NAMES[RacePaceCalc.getLayout()], :layout, {}));
    }

    (:liteOnly)
    private function addLayoutItem() as Void {
    }

    (:fullOnly)
    private function refreshLayoutItem() as Void {
        var i = findItemById(:layout);
        if (i >= 0) {
            getItem(i).setSubLabel(RacePaceLayoutMenu.NAMES[RacePaceCalc.getLayout()]);
        }
    }

    (:liteOnly)
    private function refreshLayoutItem() as Void {
    }

    private function unitsLabel() as String {
        return (RacePaceCalc.getUnits() == RacePaceCalc.UNITS_MILES) ? "Miles" : "Kilometers";
    }

    // Sub-labels are set once at construction; refresh them whenever this
    // menu becomes visible again (e.g. returning from the distance
    // submenu, finish time picker, or units menu) so they don't show
    // stale values.
    public function onShow() as Void {
        var distanceItem = getItem(0);
        if (distanceItem != null) {
            distanceItem.setSubLabel(RacePaceCalc.formatDistance(RacePaceCalc.getRaceDistanceM()));
        }
        var finishItem = getItem(1);
        if (finishItem != null) {
            finishItem.setSubLabel(RacePaceCalc.formatDuration(RacePaceCalc.getFinishTimeSec()));
        }
        var unitsItem = getItem(2);
        if (unitsItem != null) {
            unitsItem.setSubLabel(unitsLabel());
        }
        refreshLayoutItem();
        // Keep the toggle in sync if the phone changed it meanwhile. Found
        // by id, since the Layout row above isn't on every watch.
        var alertsItem = getItem(findItemById(:alerts));
        if (alertsItem instanceof WatchUi.ToggleMenuItem) {
            alertsItem.setEnabled(RacePaceCalc.getAlertsEnabled());
        }
    }
}

class RacePaceMainMenuDelegate extends WatchUi.Menu2InputDelegate {
    public function initialize() {
        Menu2InputDelegate.initialize();
    }

    public function onSelect(menuItem as WatchUi.MenuItem) as Void {
        var id = menuItem.getId();
        if (id == :distance) {
            WatchUi.pushView(new RacePaceDistanceMenu(), new RacePaceDistanceMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :finishTime) {
            WatchUi.pushView(new RacePaceTimeMenu(), new RacePaceTimeMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :units) {
            WatchUi.pushView(new RacePaceUnitsMenu(), new RacePaceUnitsMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :layout) {
            openLayoutMenu();
        } else if (id == :alerts && menuItem instanceof WatchUi.ToggleMenuItem) {
            RacePaceCalc.setAlertsEnabled(menuItem.isEnabled());
        }
    }

    (:fullOnly)
    private function openLayoutMenu() as Void {
        WatchUi.pushView(new RacePaceLayoutMenu(), new RacePaceLayoutMenuDelegate(), WatchUi.SLIDE_IMMEDIATE);
    }

    (:liteOnly)
    private function openLayoutMenu() as Void {
    }
}
