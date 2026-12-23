import Quickshell
import Quickshell.Io
import QtQuick
import qs.core
import qs.presets.capsule
import qs.presets.island
import qs.presets.mono

ShellRoot {
    id: shell

    property string active: ""
    FileView {
        path: Quickshell.shellPath("shared/preset")
        blockLoading: true
        printErrors: false
        onLoaded: shell.active = text().trim()
        onLoadFailed: shell.active = "island"
    }

    PresetPicker { current: shell.active }

    LazyLoader { active: shell.active === "capsule"; PresetCapsule {} }
    LazyLoader { active: shell.active === "island"; PresetIsland {} }
    LazyLoader { active: shell.active === "mono"; PresetMono {} }
}
