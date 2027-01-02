import QtQuick
import qs.sdk

Widget {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property bool burning: previewMode || (main !== null && main.burning)
    readonly property bool touch: main !== null && !editing && !previewMode && !lockScreen
    readonly property real u: Math.min(width / 340, height / 230)

    minWidth: 150
    minHeight: 110
    minAspect: 0.9
    maxAspect: 2.4

    Loader {
        anchors.fill: parent
        active: root.plugin !== null

        sourceComponent: Surface {
            id: card
            plugin: root.plugin

            Column {
                id: words
                x: 20 * root.u
                y: 16 * root.u
                width: parent.width - 40 * root.u

                PluginText {
                    width: parent.width
                    elide: Text.ElideRight
                    font.pixelSize: Math.max(11, 30 * root.u)
                    font.bold: true
                    textFormat: Text.PlainText
                    text: {
                        if (root.previewMode) return "18 min";
                        if (!root.main) return "";
                        if (root.main.burning) return root.main.leftText();
                        if (root.main.resting) return root.plugin.t("cooling", "Break, {n} min left").replace("{n}", Math.ceil((root.main.pause - root.main.now) / 60000));
                        return root.main.burntText();
                    }
                }

                PluginText {
                    width: parent.width
                    visible: root.height > 140 && text !== ""
                    elide: Text.ElideRight
                    font.pixelSize: Math.max(9, 13 * root.u)
                    color: root.plugin.theme.subtext1
                    textFormat: Text.PlainText
                    text: {
                        if (root.previewMode || !root.main) return "";
                        // Anyone can read the lock screen.
                        if (root.main.burning) return root.lockScreen ? "" : root.main.match.label;
                        return root.lockScreen ? "" : root.plugin.t("hint", "Click to strike a match");
                    }
                }
            }

            Box {
                id: box
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 16 * root.u
                width: 220 * root.u
                height: 104 * root.u
                plugin: root.plugin
                burnt: root.previewMode ? 3 : (root.main ? root.main.burnt.length : 0)
                goal: root.plugin.setting("goal", 8)
                brand: root.plugin.t("brand", "Focus")
                small: root.plugin.t("brand_small", "{n} minute matches").replace("{n}", root.plugin.setting("minutes", 25))
            }

            Match {
                id: match

                property real slide: 0

                plugin: root.plugin
                visible: root.burning || striking.running
                width: 236 * root.u
                height: 8.5 * root.u
                x: (parent.width - width) / 2 + slide
                y: (striking.running ? box.y + box.height * 0.92 : 91 * root.u)
                rotation: striking.running ? -5 : 0
                burned: root.previewMode ? 0.28 : (striking.running || !root.main ? 0 : Math.max(0.03, root.main.progress))
                lit: root.previewMode || (root.main !== null && root.main.burning && !striking.running)
                moving: root.touch && root.visible && root.plugin.setting("flicker", true) && !root.plugin.shell.isFullscreen()
            }

            // Along the strip, and up with the flame
            SequentialAnimation {
                id: striking
                NumberAnimation { target: match; property: "slide"; from: -70 * root.u; to: 60 * root.u; duration: 300; easing.type: Easing.InQuad }
                PropertyAction { target: match; property: "slide"; value: 0 }
            }

            // Smoke of the match that went out
            Repeater {
                id: smoke
                model: 3
                Rectangle {
                    id: puff
                    required property int index
                    property real rise: 0
                    x: card.width * 0.3 + index * 9 * root.u + Math.sin(rise * 5 + index) * 7 * root.u
                    y: 86 * root.u - rise * 70 * root.u
                    width: (10 + index * 4 + rise * 16) * root.u
                    height: width
                    radius: width / 2
                    color: root.plugin.theme.overlay1
                    opacity: rise === 0 ? 0 : 0.4 * (1 - rise)
                    SequentialAnimation {
                        id: drift
                        PauseAnimation { duration: puff.index * 180 }
                        NumberAnimation { target: puff; property: "rise"; from: 0.02; to: 1; duration: 1900; easing.type: Easing.OutQuad }
                        PropertyAction { target: puff; property: "rise"; value: 0 }
                    }
                    function start() { drift.restart(); }
                }
            }

            Connections {
                target: root.main
                function onStruck() { if (root.visible) striking.restart(); }
                function onBurningChanged() {
                    if (root.main.burning || !root.visible) return;
                    for (let i = 0; i < smoke.count; i++) smoke.itemAt(i).start();
                }
            }

            TapHandler {
                enabled: root.touch
                onTapped: {
                    if (root.main.burning) root.plugin.popups.toggle("box");
                    else root.main.strike();
                }
            }

            HoverHandler { id: hover; cursorShape: root.touch ? Qt.PointingHandCursor : Qt.ArrowCursor }

            Row {
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12 * root.u
                spacing: 6
                visible: hover.hovered && root.touch && root.width > 200

                PluginIconButton {
                    visible: root.main !== null && root.main.burning
                    icon: "󰈐"
                    accentColor: root.plugin.theme.surface1
                    onClicked: root.main.blowOut()
                }

                PluginIconButton {
                    icon: "󰏪"
                    accentColor: root.plugin.theme.surface1
                    onClicked: root.plugin.popups.toggle("box")
                }
            }
        }
    }
}
