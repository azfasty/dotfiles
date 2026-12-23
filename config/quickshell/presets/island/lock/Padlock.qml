import QtQuick
import QtQuick.Shapes

Item {
    id: pl
    property real size: 22
    property color color: "white"
    property real open: 0
    width: size; height: size

    Item {
        width: 24; height: 24
        scale: pl.size / 24
        transformOrigin: Item.TopLeft

        Shape {
            id: shackle
            width: 24; height: 24
            preferredRendererType: Shape.CurveRenderer
            transform: [
                Translate { y: -3.5 * pl.open },
                Rotation { origin.x: 7.5; origin.y: 11; angle: -28 * pl.open }
            ]
            ShapePath {
                strokeColor: pl.color; strokeWidth: 2.2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathSvg { path: "M7.5 11 V8 A4.5 4.5 0 0 1 16.5 8 V11" }
            }
        }
        Rectangle {
            x: 4.5; y: 10.5; width: 15; height: 11.5; radius: 3.2
            color: pl.color
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4; width: 2.4; height: 4; radius: 1.2
                color: "#cc000000"
            }
        }
    }
}
