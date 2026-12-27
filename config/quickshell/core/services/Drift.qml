pragma Singleton

import QtQuick

QtObject {
    id: d
    property bool on: false
    property real x: 0
    property real y: 0
    property real sx: x
    property real sy: y
    readonly property real reach: 0.0085
    readonly property vector2d shift: on ? Qt.vector2d(-sx * reach, -sy * reach) : Qt.vector2d(0, 0)
    property real zoom: on ? 1.036 : 1
    function rest() { x = 0; y = 0 }
    Behavior on sx { SmoothedAnimation { velocity: -1; duration: 650 } }
    Behavior on sy { SmoothedAnimation { velocity: -1; duration: 650 } }
    Behavior on zoom { NumberAnimation { duration: 500; easing.type: Easing.InOutCubic } }
}
