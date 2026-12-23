import Quickshell
import Quickshell.Io
import QtQuick
import qs.presets.island.wall
import qs.presets.island.island
import qs.presets.island.launcher
import qs.presets.island.overview
import qs.presets.island.desk

Scope {
    id: preset

    property bool deskOn: false
    FileView {
        path: Quickshell.shellPath("shared/rice.conf")
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: preset.deskOn = /^widgets=1$/m.test(text())
        onLoadFailed: preset.deskOn = false
    }
    IpcHandler {
        target: "desk"
        function set(on: bool): void { preset.deskOn = on }
        function enabled(): bool { return preset.deskOn }
    }

    Wall {}
    Island {}
    Launcher {}
    Overview {}
    LazyLoader {
        active: preset.deskOn
        Desk {}
    }
}
