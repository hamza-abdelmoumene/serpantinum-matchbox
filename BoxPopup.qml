import QtQuick
import QtQuick.Layouts
import qs.sdk

Popup {
    id: root

    readonly property var main: plugin ? plugin.main : null
    readonly property var theme: plugin.theme
    // The last 14 days, oldest first
    readonly property var fortnight: {
        if (!main || !shown) return [];
        let list = [];
        for (let i = 13; i >= 0; i--) {
            let d = new Date(main.now);
            d.setHours(12, 0, 0, 0);
            d.setDate(d.getDate() - i);
            list.push({ date: d, matches: main.days[main.dayKey(d.getTime())] || [] });
        }
        return list;
    }

    function light() {
        main.strike(minutes.value, label.text);
        label.text = "";
        close();
    }

    Surface {
        plugin: root.plugin
        anchors.fill: parent
        baseColor: root.theme.base

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: root.plugin.s(16)
            spacing: root.plugin.s(12)

            PluginText {
                text: root.plugin.t("name", "Matchbox")
                font.pixelSize: root.plugin.s(16)
                font.bold: true
            }

            // Burning
            PluginCard {
                Layout.fillWidth: true
                Layout.preferredHeight: root.plugin.s(108)
                visible: root.main !== null && root.main.burning

                PluginText {
                    x: root.plugin.s(14)
                    y: root.plugin.s(10)
                    width: parent.width - root.plugin.s(28)
                    elide: Text.ElideRight
                    textFormat: Text.PlainText
                    text: root.main && root.main.burning ? root.main.leftText() + (root.main.match.label !== "" ? ", " + root.main.match.label : "") : ""
                    font.pixelSize: root.plugin.s(15)
                    font.bold: true
                }

                Match {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: root.plugin.s(84)
                    width: parent.width * 0.8
                    height: root.plugin.s(7)
                    plugin: root.plugin
                    lit: true
                    moving: root.shown && root.plugin.setting("flicker", true)
                    burned: root.main ? Math.max(0.03, root.main.progress) : 0
                }
            }

            PluginButton {
                Layout.fillWidth: true
                visible: root.main !== null && root.main.burning
                text: root.plugin.t("blow", "Blow it out")
                icon: "󰈐"
                onClicked: root.main.blowOut()
            }

            // Ready to strike
            PluginInput {
                id: label
                Layout.fillWidth: true
                visible: root.main !== null && !root.main.burning
                placeholderText: root.plugin.t("what_for", "What is this match for?")
                onAccepted: root.light()
            }

            RowLayout {
                Layout.fillWidth: true
                visible: label.visible
                spacing: root.plugin.s(12)

                PluginSlider {
                    id: minutes
                    Layout.fillWidth: true
                    from: 1
                    to: 120
                    stepSize: 5
                }

                // The slider sets its own value when it is moved, which would end a plain binding.
                Binding {
                    target: minutes
                    property: "value"
                    value: root.plugin.setting("minutes", 25)
                }

                PluginText {
                    Layout.preferredWidth: root.plugin.s(54)
                    horizontalAlignment: Text.AlignRight
                    text: root.plugin.t("left_min", "{n} min").replace("{n}", Math.round(minutes.value))
                }
            }

            PluginButton {
                Layout.fillWidth: true
                visible: label.visible
                text: root.plugin.t("strike", "Strike a match")
                icon: "󰈸"
                accentColor: root.theme.red
                textColor: root.theme.crust
                onClicked: root.light()
            }

            RowLayout {
                Layout.fillWidth: true
                PluginText { Layout.fillWidth: true; text: root.plugin.t("today", "Today"); color: root.theme.subtext0; font.pixelSize: root.plugin.s(12) }
                PluginText { text: root.main ? root.main.totalText(root.main.burnt) : ""; color: root.theme.subtext0; font.pixelSize: root.plugin.s(12) }
            }

            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: root.plugin.s(4)
                boundsBehavior: Flickable.StopAtBounds
                model: root.main && root.shown ? root.main.burnt.slice().reverse() : []

                delegate: PluginCard {
                    id: entry
                    required property var modelData
                    width: list.width
                    height: root.plugin.s(38)

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: root.plugin.s(12)
                        anchors.rightMargin: root.plugin.s(12)
                        PluginText {
                            text: Qt.formatTime(new Date(entry.modelData.at), root.plugin.shell.is12Hour ? "h:mm AP" : "HH:mm")
                            color: root.theme.subtext0
                            font.pixelSize: root.plugin.s(12)
                        }
                        PluginText {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            textFormat: Text.PlainText
                            text: entry.modelData.label || root.plugin.t("no_label", "Focus")
                        }
                        PluginText {
                            color: root.theme.subtext0
                            font.pixelSize: root.plugin.s(12)
                            text: entry.modelData.minutes < entry.modelData.full ? root.plugin.t("blown", "blown out after {n} min").replace("{n}", entry.modelData.minutes) : root.plugin.t("left_min", "{n} min").replace("{n}", entry.modelData.minutes)
                        }
                    }
                }

                PluginText {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: root.plugin.t("empty", "No matches burnt yet")
                    color: root.theme.subtext0
                }
            }

            PluginText { text: root.plugin.t("days", "The last two weeks"); color: root.theme.subtext0; font.pixelSize: root.plugin.s(12) }

            // One pile of burnt matches for each day
            PluginCard {
                Layout.fillWidth: true
                Layout.preferredHeight: root.plugin.s(104)

                Row {
                    id: piles
                    anchors.fill: parent
                    anchors.margins: root.plugin.s(10)

                    Repeater {
                        model: root.fortnight

                        Item {
                            id: pile
                            required property var modelData
                            width: piles.width / 14
                            height: piles.height

                            Column {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: date.top
                                anchors.bottomMargin: root.plugin.s(5)
                                spacing: root.plugin.s(1.6)

                                Repeater {
                                    model: Math.min(12, pile.modelData.matches.length)
                                    Rectangle {
                                        required property int index
                                        width: pile.width * 0.66
                                        height: root.plugin.s(3.6)
                                        radius: height / 2
                                        rotation: (index * 37 + 11) % 9 - 4
                                        color: pile.modelData.date.toDateString() === new Date(root.main.now).toDateString() ? root.theme.red : root.theme.subtext0
                                    }
                                }
                            }

                            PluginText {
                                id: date
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                text: pile.modelData.date.getDate()
                                color: root.theme.subtext0
                                font.pixelSize: root.plugin.s(10)
                            }
                        }
                    }
                }
            }
        }
    }
}
