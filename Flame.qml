import QtQuick
import QtQuick.Shapes
import qs.sdk

// A flame that stands on the middle of its lower edge
Item {
    id: flame

    property var plugin: null
    property bool moving: true
    property real lean: 0
    property real tall: 1

    readonly property var theme: plugin.theme
    readonly property color bright: theme.text.hslLightness > theme.base.hslLightness ? theme.text : theme.base

    // Light around it
    Shape {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: flame.height * 0.12
        width: flame.height * 2.1
        height: width
        ShapePath {
            strokeWidth: -1
            fillGradient: RadialGradient {
                centerX: flame.height * 1.05
                centerY: flame.height * 1.05
                centerRadius: flame.height * (0.98 + 0.07 * flame.tall)
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0; color: Qt.alpha(flame.theme.peach, 0.34) }
                GradientStop { position: 0.45; color: Qt.alpha(flame.theme.peach, 0.11) }
                GradientStop { position: 1; color: Qt.alpha(flame.theme.peach, 0) }
            }
            PathRectangle { width: flame.height * 2.1; height: flame.height * 2.1 }
        }
    }

    Item {
        anchors.fill: parent
        transformOrigin: Item.Bottom
        transform: [
            Scale { origin.x: flame.width / 2; origin.y: flame.height; yScale: flame.tall; xScale: 2 - flame.tall },
            Rotation { origin.x: flame.width / 2; origin.y: flame.height; angle: flame.lean }
        ]

        Repeater {
            // size and place of the three parts, drawn in a box of 52 by 100
            model: [{ s: 1, c: flame.theme.peach }, { s: 0.68, c: flame.theme.yellow }, { s: 0.34, c: flame.bright }]

            Shape {
                required property var modelData
                anchors.fill: parent
                opacity: modelData.s < 0.5 ? 0.85 : 1
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillColor: modelData.c
                    scale: Qt.size(flame.width / 52 * modelData.s, flame.height / 100 * modelData.s)
                    PathSvg {
                        // Moved so that each part stands on the same foot
                        path: {
                            let s = modelData.s, x = 26 / s - 26, y = 100 / s - 100 - (1 - s) * 7 / s;
                            return "M" + (26 + x) + " " + y + " C" + (30 + x) + " " + (26 + y) + " " + (52 + x) + " " + (44 + y) + " " + (52 + x) + " " + (70 + y)
                                + " C" + (52 + x) + " " + (90 + y) + " " + (40 + x) + " " + (100 + y) + " " + (26 + x) + " " + (100 + y)
                                + " C" + (12 + x) + " " + (100 + y) + " " + x + " " + (90 + y) + " " + x + " " + (70 + y)
                                + " C" + x + " " + (48 + y) + " " + (20 + x) + " " + (34 + y) + " " + (26 + x) + " " + y + " Z";
                        }
                    }
                }
            }
        }
    }

    // A few steps a second are enough for a flame, and cost far less than a smooth animation.
    Timer {
        interval: 130
        running: flame.moving
        repeat: true
        onTriggered: {
            flame.lean = flame.lean * 0.5 + (Math.random() - 0.5) * 9;
            flame.tall = 0.93 + Math.random() * 0.13;
        }
    }
}
