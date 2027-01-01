import QtQuick
import qs.sdk

// The open matchbox: the drawer shows the matches of the day, burnt ones first.
Item {
    id: box

    property var plugin: null
    property int burnt: 0
    property int goal: 8
    property string brand: ""
    property string small: ""

    readonly property var theme: plugin.theme
    readonly property int count: Math.max(goal, Math.min(12, burnt))
    readonly property bool lightText: tone(theme.text) > tone(theme.base)
    readonly property color coal: {
        let c = lightText ? theme.crust : theme.text;
        // Liquid glass has white text on light colours, and then no dark one is left.
        return tone(c) < 0.45 ? c : Qt.darker(theme.crust, 5);
    }

    function tone(c) {
        return 0.3 * c.r + 0.59 * c.g + 0.11 * c.b;
    }

    // Drawer
    Rectangle {
        id: drawer
        width: parent.width * 0.94
        x: parent.width * 0.03
        height: parent.height * 0.7
        radius: box.height * 0.035
        color: box.theme.surface2

        Rectangle {
            anchors.fill: parent
            anchors.margins: box.height * 0.035
            radius: parent.radius
            color: box.theme.base
            clip: true

            Row {
                id: row
                readonly property real gap: width / box.count
                anchors.fill: parent
                anchors.leftMargin: gap * 0.2
                anchors.rightMargin: gap * 0.2
                anchors.topMargin: box.height * 0.045

                Repeater {
                    model: box.count

                    Item {
                        id: cell
                        required property int index
                        readonly property bool used: index < box.burnt
                        width: row.width / box.count
                        height: row.height

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: cell.used ? box.height * 0.02 : box.height * 0.035
                            width: Math.min(cell.width * 0.34, box.height * 0.06)
                            height: parent.height
                            radius: width * 0.3
                            rotation: cell.used ? (cell.index % 3 - 1) * 4 : 0
                            color: {
                                if (cell.used) return box.coal;
                                let y = box.theme.yellow, l = box.lightText ? box.theme.text : box.theme.base;
                                return Qt.rgba((y.r + l.r) / 2, (y.g + l.g) / 2, (y.b + l.b) / 2, 1);
                            }
                        }

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: !cell.used
                            width: Math.min(cell.width * 0.56, box.height * 0.1)
                            height: width * 1.45
                            radius: width / 2
                            color: box.theme.red
                        }
                    }
                }
            }
        }
    }

    // Sleeve
    Rectangle {
        id: sleeve
        y: parent.height * 0.4
        width: parent.width
        height: parent.height * 0.6
        radius: box.height * 0.045
        color: box.theme.red

        Column {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -parent.height * 0.09
            width: parent.width * 0.9

            PluginText {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: box.brand
                textFormat: Text.PlainText
                elide: Text.ElideRight
                font.pixelSize: Math.max(8, sleeve.height * 0.34)
                font.bold: true
                color: box.theme.crust
            }

            PluginText {
                width: parent.width
                visible: box.height > 80
                horizontalAlignment: Text.AlignHCenter
                text: box.small
                elide: Text.ElideRight
                font.pixelSize: Math.max(7, sleeve.height * 0.13)
                color: box.theme.crust
            }
        }

        // The strip you strike on
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: parent.height * 0.17
            bottomLeftRadius: sleeve.radius
            bottomRightRadius: sleeve.radius
            color: box.theme.crust
            opacity: 0.55
        }
    }
}
