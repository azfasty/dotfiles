import QtQuick
import QtQuick.Shapes

Item {
    id: ic

    property string name: "wifi"
    property color color: "white"
    property real size: 22
    property int level: 3
    property bool spinning: false

    width: size
    height: size

    NumberAnimation on rotation {
        from: 0; to: 360; duration: 900
        loops: Animation.Infinite
        running: ic.spinning
    }
    onSpinningChanged: if (!spinning) rotation = 0

    readonly property color dim: Qt.rgba(color.r, color.g, color.b, 0.28)

    Shape {
        visible: ic.name === "wifi"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.level >= 3 ? ic.color : ic.dim
            strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M3.16 10.16 A12.5 12.5 0 0 1 20.84 10.16" }
        }
        ShapePath {
            strokeColor: ic.level >= 2 ? ic.color : ic.dim
            strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M5.99 12.99 A8.5 8.5 0 0 1 18.01 12.99" }
        }
        ShapePath {
            strokeColor: ic.level >= 1 ? ic.color : ic.dim
            strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M8.82 15.82 A4.5 4.5 0 0 1 15.18 15.82" }
        }
        ShapePath {
            fillColor: ic.color; strokeColor: "transparent"
            PathSvg { path: "M12 17.6 A1.4 1.4 0 1 1 12 20.4 A1.4 1.4 0 1 1 12 17.6 Z" }
        }
    }

    Shape {
        visible: ic.name === "bluetooth"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color; strokeWidth: 1.9; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M7 8 L16.5 16 L11.5 20.5 L11.5 3.5 L16.5 8 L7 16" }
        }
    }

    Shape {
        visible: ic.name === "lock"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: ic.color; strokeColor: "transparent"
            PathSvg { path: "M6.5 11 H17.5 A1.5 1.5 0 0 1 19 12.5 V19 A1.5 1.5 0 0 1 17.5 20.5 H6.5 A1.5 1.5 0 0 1 5 19 V12.5 A1.5 1.5 0 0 1 6.5 11 Z" }
        }
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M8.5 11 V8 A3.5 3.5 0 0 1 15.5 8 V11" }
        }
    }

    Shape {
        visible: ic.name === "back"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2.4; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M15 5 L8 12 L15 19" }
        }
    }

    Shape {
        visible: ic.name === "check"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2.4; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M5 12.5 L10 17.5 L19 7" }
        }
    }

    Shape {
        visible: ic.name === "refresh"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M19 12 A7 7 0 1 1 16.95 7.05" }
        }
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2; fillColor: "transparent"
            capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M17.5 3.5 V7.5 H13.5" }
        }
    }

    Shape {
        visible: ic.name === "spinner"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: ic.color; strokeWidth: 2.4; fillColor: "transparent"; capStyle: ShapePath.RoundCap
            PathSvg { path: "M12 3.5 A8.5 8.5 0 0 1 20.5 12" }
        }
    }

    Item {
        visible: ic.name === "gear"
        width: 24; height: 24
        scale: ic.size / 24
        transformOrigin: Item.TopLeft

        Repeater {
            model: 8
            Rectangle {
                required property int index
                width: 3.6; height: 5.2; radius: 1.1
                x: 12 - width / 2; y: 1.6
                color: ic.color
                transform: Rotation { origin.x: 1.8; origin.y: 10.4; angle: index * 45 }
            }
        }
        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                fillColor: ic.color; strokeColor: "transparent"
                fillRule: ShapePath.OddEvenFill
                PathSvg { path: "M12 5.2 A6.8 6.8 0 1 1 11.99 5.2 Z M12 9 A3 3 0 1 0 12.01 9 Z" }
            }
        }
    }
}
