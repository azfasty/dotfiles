import QtQuick
import qs.core.services

ShaderEffect {
    property var source
    property real zoom: Drift.zoom
    property vector2d shift: Drift.shift
    fragmentShader: Qt.resolvedUrl("../shaders/drift.frag.qsb")
}
