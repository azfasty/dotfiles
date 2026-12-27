import QtQuick
import QtQuick.Effects

Item {
    id: root
    default property alias content: face.data
    property real turn: 0
    property real tilt: 0
    property real thickness: 5
    readonly property int slices: thickness > 0 ? Math.ceil(thickness) : 0
    readonly property real distance: 260
    readonly property real lean: Math.min(1, (Math.abs(turn) + Math.abs(tilt)) / 8)

    function move(x, y, z) { return Qt.matrix4x4(1, 0, 0, x, 0, 1, 0, y, 0, 0, 1, z, 0, 0, 0, 1) }
    readonly property matrix4x4 looks: {
        const a = turn * Math.PI / 180, b = tilt * Math.PI / 180
        const ca = Math.cos(a), sa = Math.sin(a), cb = Math.cos(b), sb = Math.sin(b)
        const turned = Qt.matrix4x4(ca, 0, sa, 0, 0, 1, 0, 0, -sa, 0, ca, 0, 0, 0, 0, 1)
        const tilted = Qt.matrix4x4(1, 0, 0, 0, 0, cb, -sb, 0, 0, sb, cb, 0, 0, 0, 0, 1)
        const seen = Qt.matrix4x4(1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, -1 / distance, 1)
        return move(width / 2, height / 2, 0).times(seen).times(tilted).times(turned).times(move(-width / 2, -height / 2, 0))
    }

    Item {
        id: face
        anchors.fill: parent
        visible: false
        layer.enabled: true; layer.smooth: true; layer.mipmap: true
        layer.textureSize: Qt.size(width * 3, height * 3)
    }
    MultiEffect {
        id: side
        anchors.fill: parent
        visible: false
        source: face
        brightness: -0.3
        layer.enabled: root.slices > 0; layer.smooth: true; layer.mipmap: true
        layer.textureSize: Qt.size(width * 3, height * 3)
    }
    Repeater {
        model: root.slices
        ShaderEffect {
            id: slice
            required property int index
            property var source: side
            anchors.fill: parent
            visible: root.lean > 0.02
            transform: Matrix4x4 { matrix: root.looks.times(root.move(0, 0, root.thickness * (slice.index / root.slices - 0.5) * root.lean)) }
        }
    }
    ShaderEffect {
        property var source: face
        anchors.fill: parent
        transform: Matrix4x4 { matrix: root.looks.times(root.move(0, 0, root.thickness / 2 * root.lean)) }
    }
}
