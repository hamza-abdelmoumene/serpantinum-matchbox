import QtQuick
import QtQuick.Shapes
import qs.sdk

// A match from the left end you hold to the head on the right. `burned` is how much of it is gone, from 0 to 1.
Item {
    id: match

    property var plugin: null
    property real burned: 0
    property bool lit: false
    property bool moving: true

    readonly property var theme: plugin.theme
    readonly property bool lightText: tone(theme.text) > tone(theme.base)
    readonly property color wood: mix(theme.yellow, lightText ? theme.text : theme.base, 0.45)
    readonly property color coal: {
        let c = lightText ? theme.crust : theme.text;
        // Liquid glass has white text on light colours, and then no dark one is left.
        return tone(c) < 0.45 ? c : Qt.darker(theme.crust, 5);
    }
    readonly property real thick: height
    // Where the flame stands
    readonly property real front: width * (1 - 0.9 * burned) - (burned > 0 ? thick : 0)
    readonly property real gone: width - thick * 0.6 - front

    function tone(c) {
        return 0.3 * c.r + 0.59 * c.g + 0.11 * c.b;
    }

    function mix(a, b, t) {
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1);
    }

    Rectangle {
        y: match.thick * 0.18
        width: match.burned > 0 ? match.front : match.width - match.thick * 0.7
        height: match.thick * 0.64
        radius: height * 0.2
        color: match.wood
    }

    Rectangle {
        visible: match.burned === 0
        x: match.width - width
        width: match.thick * 1.7
        height: match.thick
        radius: height / 2
        color: match.theme.red
    }

    // What is burnt is black, thinner, and curls up.
    Shape {
        anchors.fill: parent
        visible: match.burned > 0
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: match.thick * 0.5
            strokeColor: match.coal
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            startX: match.front - match.thick * 0.2
            startY: match.thick * 0.5
            PathQuad {
                x: match.front + match.gone * 0.9
                y: match.thick * 0.5 - match.gone * 0.20
                controlX: match.front + match.gone * 0.62
                controlY: match.thick * 0.6
            }
        }
    }

    // The ember between wood and coal
    Rectangle {
        visible: match.burned > 0 && match.lit
        x: match.front - width * 0.6
        y: match.thick * 0.22
        width: match.thick * 0.9
        height: match.thick * 0.56
        radius: height / 2
        color: match.theme.red
    }

    Flame {
        visible: match.lit
        plugin: match.plugin
        moving: match.moving && visible
        height: match.thick * 6.4
        width: height * 0.52
        x: (match.burned > 0 ? match.front : match.width - match.thick * 0.8) - width / 2
        y: match.thick * 0.55 - height
    }
}
