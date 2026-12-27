import QtQuick
import qs.core.services

DropArea {
    id: d
    property bool counted: false
    readonly property bool mine: containsDrag && !Shelf.dragging
    onMineChanged: { if (mine && !counted) { counted = true; Shelf.over++ } else if (!mine && counted) { counted = false; Shelf.over-- } }
    Component.onDestruction: if (counted) Shelf.over--
    onEntered: e => { if (Shelf.dragging || !e.hasUrls) e.accepted = false; else e.accept(Qt.CopyAction) }
    onDropped: e => { if (e.hasUrls && !Shelf.dragging) { Shelf.add(e.urls); e.accept(Qt.CopyAction) } }
}
