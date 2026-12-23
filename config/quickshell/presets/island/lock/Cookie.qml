import QtQuick
import QtQuick.Shapes

Item {
    id: ck

    property url source: ""
    property color fillColor: "#89b4fa"
    property int lobes: 9
    property real amp: 0.07
    property bool animate: true
    property real phase: 0
    readonly property bool ready: img.status === Image.Ready

    property real a: amp
    Behavior on a { SpringAnimation { spring: 2.6; damping: 0.22; epsilon: 0.0005 } }

    property real bump: 0
    function pulse() { bumpAnim.restart() }
    SequentialAnimation {
        id: bumpAnim
        NumberAnimation { target: ck; property: "bump"; to: 1; duration: 90; easing.type: Easing.OutQuad }
        NumberAnimation { target: ck; property: "bump"; to: 0; duration: 420; easing.type: Easing.OutElastic; easing.amplitude: 1.1; easing.period: 0.5 }
    }

    NumberAnimation on phase {
        from: 0; to: Math.PI * 2
        duration: 26000
        loops: Animation.Infinite
        running: ck.animate && ck.visible
    }

    function outline(a, ph, w) {
        var out = [], n = 240, c = w / 2
        var R = c / (1 + Math.abs(a))
        for (var i = 0; i <= n; i++) {
            var th = (i % n) / n * Math.PI * 2
            var r = R * (1 + a * Math.cos(ck.lobes * th + ph))
            out.push(Qt.point(c + Math.cos(th) * r, c + Math.sin(th) * r))
        }
        return out
    }

    Image {
        id: img
        width: ck.width; height: ck.height
        source: ck.source
        sourceSize.width: 512; sourceSize.height: 512
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
        mipmap: true
    }
    ShaderEffectSource {
        id: tex
        width: ck.width; height: ck.height
        sourceItem: img
        hideSource: true
        textureSize: Qt.size(Math.ceil(ck.width * 2), Math.ceil(ck.height * 2))
        smooth: true
        visible: false
    }

    Shape {
        id: shape
        anchors.fill: parent
        scale: 1 + ck.bump * 0.045
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillColor: ck.ready ? "transparent" : ck.fillColor
            fillItem: ck.ready ? tex : null
            fillTransform: PlanarTransform.fromScale(0.5, 0.5)
            PathPolyline { path: ck.outline(ck.a + ck.bump * 0.03, ck.phase, ck.width) }
        }
    }
}
