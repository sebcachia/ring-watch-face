import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {
    function initialize() {
        Menu2.initialize({:title => "Ring"});
        add("Background", Settings.BACKGROUND);
        add("Accent color", Settings.ACCENT);
        add("Top", Settings.TOP);
        add("Under time", Settings.MIDDLE);
        add("Ring", Settings.RING);
        add("Ring style", Settings.RING_STYLE);
        add("Icons", Settings.ICONS);
        add("Date format", Settings.DATE_FORMAT);
    }

    private function add(title as String, key as String) as Void {
        addItem(new WatchUi.MenuItem(title, Settings.label(key), key, null));
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var key = item.getId() as String;
        var all = Settings.options(key);
        var current = Settings.get(key);
        var menu = new WatchUi.Menu2({:title => item.getLabel()});
        for (var i = 0; i < all.size(); i++) {
            var value = all[i][0] as Number;
            menu.addItem(new WatchUi.MenuItem(all[i][1] as String, value == current ? "Selected" : null, value, null));
            if (value == current) {
                menu.setFocus(i);
            }
        }
        WatchUi.pushView(menu, new ChoiceDelegate(key, item), WatchUi.SLIDE_LEFT);
    }
}

class ChoiceDelegate extends WatchUi.Menu2InputDelegate {
    private var _key as String;
    private var _parent as MenuItem;

    function initialize(key as String, parent as MenuItem) {
        Menu2InputDelegate.initialize();
        _key = key;
        _parent = parent;
    }

    function onSelect(item as MenuItem) as Void {
        Settings.set(_key, item.getId() as Number);
        _parent.setSubLabel(item.getLabel());
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}
