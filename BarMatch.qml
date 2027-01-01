import QtQuick
import qs.sdk

BarFace {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property bool burning: main !== null && main.burning

    tooltip: {
        if (!main) return "";
        if (burning) return plugin.t("bar_burning", "{left} left").replace("{left}", main.leftText());
        return plugin.t("bar_idle", "Matchbox: {n} burnt today").replace("{n}", main.burnt.length);
    }
    onClicked: root.togglePopup("box")
    onRightClicked: if (main && !isPreview) burning ? main.blowOut() : main.strike()

    Grid {
        columns: root.isVertical ? 1 : 2
        spacing: root.s(6)
        horizontalItemAlignment: Grid.AlignHCenter
        verticalItemAlignment: Grid.AlignVCenter

        PluginIcon {
            text: root.burning ? "󰈸" : "󰝘"
            font.pixelSize: root.s(15)
            color: !root.plugin ? "white" : (root.burning ? root.plugin.theme.peach : root.plugin.theme.text)
        }

        PluginText {
            text: !root.main ? "—" : (root.burning ? root.main.leftText() : root.main.burnt.length)
            font.pixelSize: root.s(root.isVertical ? 10 : 13)
            font.bold: true
        }
    }
}
