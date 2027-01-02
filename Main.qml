import QtQuick
import Quickshell.Io
import qs.sdk

// The match that burns, and the box with the burnt ones. Kept in box.json in the plugin's data folder:
// { match: { start, minutes, label, quiet } or null, pause: ms, days: { "2027-01-01": [{ at, minutes, full, label }] } }
PluginMain {
    id: root

    readonly property int keepDays: 400

    property var match: null
    property real pause: 0
    property var days: ({})
    // False until the file was read, and when it cannot be read: then it is never written over.
    property bool usable: false
    property real now: Date.now()

    readonly property bool burning: match !== null
    readonly property bool resting: !burning && pause > now
    readonly property real endsAt: match ? match.start + match.minutes * 60000 : 0
    readonly property real progress: match ? Math.max(0, Math.min(1, (now - match.start) / (match.minutes * 60000))) : 0
    readonly property string today: dayKey(now)
    readonly property var burnt: days[today] || []
    readonly property int whole: burnt.filter(m => m.minutes >= m.full).length

    signal struck()
    signal burnedDown()

    function dayKey(ms) {
        let d = new Date(ms);
        return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
    }

    function leftText() {
        let seconds = Math.max(0, Math.ceil((endsAt - now) / 1000));
        if (seconds < 60) return plugin.t("left_sec", "{n} s").replace("{n}", seconds);
        return plugin.t("left_min", "{n} min").replace("{n}", Math.ceil(seconds / 60));
    }

    function burntText() {
        return burnt.length === 1 ? plugin.t("burnt_one", "1 burnt today") : plugin.t("burnt_today", "{n} burnt today").replace("{n}", burnt.length);
    }

    function totalText(list) {
        let minutes = Math.round(list.reduce((sum, m) => sum + m.minutes, 0));
        return plugin.t("total", "{h} h {m} min").replace("{h}", Math.floor(minutes / 60)).replace("{m}", minutes % 60);
    }

    function strike(minutes, label) {
        if (!usable || burning) return false;
        now = Date.now();
        pause = 0;
        let quiet = plugin.setting("quiet", false) && plugin.notifications !== null && !plugin.notifications.dnd;
        if (quiet) plugin.notifications.setDnd(true);
        match = { start: now, minutes: Math.max(1, Math.min(120, Math.round(minutes || plugin.setting("minutes", 25)))), label: String(label || "").trim().slice(0, 60), quiet: quiet };
        save();
        struck();
        return true;
    }

    // The match goes into the box of the day it was lit.
    function putBack(minutes) {
        let old = match, key = dayKey(old.start), all = Object.assign({}, days);
        if (old.quiet && plugin.notifications) plugin.notifications.setDnd(false);
        if (minutes >= 1) all[key] = (all[key] || []).concat([{ at: old.start, minutes: minutes, full: old.minutes, label: old.label }]);
        days = all;
        match = null;
        save();
    }

    function blowOut() {
        if (!burning) return false;
        putBack(Math.min(match.minutes, Math.floor((Date.now() - match.start) / 60000)));
        return true;
    }

    function rest() {
        if (burning) return;
        now = Date.now();
        pause = now + plugin.setting("pause", 5) * 60000;
        save();
    }

    function tick() {
        now = Date.now();
        if (burning && now >= endsAt) {
            let old = match;
            putBack(old.minutes);
            burnedDown();
            let text = old.label !== "" ? plugin.t("done_label", "{label}: {min} min. Burnt today: {n}").replace("{label}", old.label) : plugin.t("done_body", "{min} min. Burnt today: {n}");
            plugin.notify(plugin.t("done_title", "Your match has burned down"), text.replace("{min}", old.minutes).replace("{n}", burnt.length), {
                icon: "alarm-symbolic",
                buttons: [
                    { text: plugin.t("take_break", "Take a break"), onClicked: () => root.rest() },
                    { text: plugin.t("again", "Strike another"), onClicked: () => root.strike(old.minutes, old.label) }
                ]
            });
        } else if (!burning && pause > 0 && now >= pause) {
            pause = 0;
            save();
            plugin.notify(plugin.t("break_title", "The break is over"), plugin.t("break_body", "The next match is waiting"), {
                icon: "alarm-symbolic",
                buttons: [{ text: plugin.t("strike", "Strike a match"), onClicked: () => root.strike() }]
            });
        }
    }

    // The match burns on in the file, but nobody is left to end the silence. It comes back with the match.
    onUnloading: if (match && match.quiet && plugin.notifications) plugin.notifications.setDnd(false)

    function save() {
        if (!usable) return;
        let all = {}, keys = Object.keys(days).sort().slice(-keepDays);
        for (let key of keys) all[key] = days[key];
        file.setText(JSON.stringify({ match: match, pause: pause, days: all }));
    }

    // Only while something burns or cools down
    Timer {
        interval: 1000
        running: root.burning || root.pause > 0
        repeat: true
        onTriggered: root.tick()
    }

    // For the change of the day
    Timer {
        interval: 60000
        running: !root.burning && root.pause === 0
        repeat: true
        onTriggered: root.now = Date.now()
    }

    FileView {
        id: file

        path: root.plugin ? root.plugin.dataDir + "/box.json" : ""
        printErrors: false
        atomicWrites: true
        onLoaded: {
            if (root.usable) return;
            try {
                let box = JSON.parse(text());
                if (!box || typeof box.days !== "object" || Array.isArray(box.days)) throw new Error("not a box");
                let clean = {};
                for (let key in box.days) if (Array.isArray(box.days[key])) clean[key] = box.days[key].filter(m => m && m.at > 0 && m.minutes > 0);
                root.days = clean;
                root.pause = Number(box.pause) || 0;
                root.usable = true;
                // It went on burning while the shell was away.
                if (box.match && box.match.start > 0 && box.match.minutes > 0) root.match = box.match;
                root.tick();
                if (root.match && root.match.quiet && root.plugin.notifications) root.plugin.notifications.setDnd(true);
            } catch (e) {
                root.plugin.log.error("box.json: " + e.message);
            }
        }
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound) root.usable = true;
            else root.plugin.log.error("box.json: " + FileViewError.toString(error));
        }
        onSaveFailed: error => root.plugin.log.error("box.json: " + FileViewError.toString(error))
    }

    Ipc {
        // Lights a match, for the usual time or for so many minutes
        function strike(minutes: real): string {
            return root.strike(minutes) ? "burning" : "one is burning already";
        }

        function blow(): string {
            return root.blowOut() ? "out" : "nothing burns";
        }

        function box(): string {
            root.plugin.popups.toggle("box");
            return "ok";
        }

        function status(): string {
            return (root.burning ? root.leftText() + " left, " : (root.resting ? "break, " : "")) + root.burnt.length + " burnt today";
        }
    }
}
