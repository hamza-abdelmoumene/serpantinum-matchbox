import QtQuick
import qs.sdk
import qs.reusables

// What a widget or a popup stands on. It follows the look of the shell: solid, blurred or liquid glass.
Rectangle {
    id: surface

    property var plugin: null
    property color baseColor: plugin ? plugin.theme.surface0 : "transparent"

    radius: plugin ? plugin.theme.borderRadius : 0
    color: plugin ? Qt.alpha(baseColor, plugin.theme.elementOpacity) : "transparent"

    WallpaperBlur {
        z: -1
        anchors.fill: parent
        radius: parent.radius
    }
}
