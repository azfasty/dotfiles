import QtQuick
import QtQuick.Effects
import Quickshell.Widgets

Item {
    id: glass

    property Item backdrop: null
    property real radius: height / 2
    property real blurAmount: 0.7
    property color tint: "#1fffffff"
    property color borderColor: "#1fffffff"
    property real borderWidth: 1
    property bool live: true

    readonly property real pad: 40

    function syncRect() {
        if (!backdrop || width <= 0 || height <= 0) return;
        const a = glass.mapToItem(backdrop, -pad, -pad);
        const b = glass.mapToItem(backdrop, width + pad, height + pad);
        src.sourceRect = Qt.rect(a.x, a.y, b.x - a.x, b.y - a.y);
    }

    Component.onCompleted: syncRect()
    onWidthChanged: syncRect()
    onHeightChanged: syncRect()
    onBackdropChanged: syncRect()

    FrameAnimation {
        running: glass.live && glass.visible && glass.backdrop !== null
        onTriggered: glass.syncRect()
    }

    ClippingRectangle {
        anchors.fill: parent
        radius: glass.radius
        color: "transparent"

        Item {
            x: -glass.pad
            y: -glass.pad
            width: glass.width + 2 * glass.pad
            height: glass.height + 2 * glass.pad

            ShaderEffectSource {
                id: src
                anchors.fill: parent
                sourceItem: glass.backdrop
                live: true
                visible: false
            }

            MultiEffect {
                anchors.fill: parent
                source: src
                autoPaddingEnabled: false
                blurEnabled: true
                blur: glass.blurAmount
                blurMax: 48
                saturation: 0.15
                brightness: 0.04
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: glass.radius
        color: glass.tint
        border.width: glass.borderWidth
        border.color: glass.borderColor
        Behavior on border.color { ColorAnimation { duration: 150 } }
    }
}
