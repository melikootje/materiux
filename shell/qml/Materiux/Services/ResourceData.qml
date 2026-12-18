// SPDX-License-Identifier: GPL-3.0-or-later
// Memory and CPU activity for the desktop widgets, read from /proc every
// few seconds while `active` (the desktop is on screen); nothing is read
// while an app covers it. Unknown stays unknown ("" / -1).
import QtQuick
import Quickshell.Io
import "Resources.js" as Resources

QtObject {
    id: root
    property bool active: false
    property int interval: 3000

    property string memoryValue: ""
    property real memoryFraction: -1
    property string memoryLabel: "Memory"
    property string cpuValue: ""
    property real cpuFraction: -1
    property string cpuLabel: "CPU"
    property var lastCpu: null

    function readMemory(text) {
        const m = Resources.memory(text)
        if (!m) return
        memoryValue = Resources.gigabytes(m.usedKiB)
        memoryFraction = m.usedKiB / m.totalKiB
        memoryLabel = "Memory · " + Math.round(m.totalKiB * 1024 / 1e9) + " GB"
    }
    function readCpu(text) {
        const now = Resources.cpuTimes(text)
        const load = Resources.cpuLoad(lastCpu, now)
        lastCpu = now
        if (now) cpuLabel = "CPU · " + now.cores + " cores"
        if (load === null) return
        cpuValue = Math.round(load * 100) + "%"
        cpuFraction = load
    }

    property FileView meminfo: FileView {
        path: "/proc/meminfo"
        onLoaded: root.readMemory(text())
    }
    property FileView stat: FileView {
        path: "/proc/stat"
        onLoaded: root.readCpu(text())
    }
    property Timer tick: Timer {
        interval: root.interval
        repeat: true
        triggeredOnStart: true
        running: root.active
        onTriggered: { root.meminfo.reload(); root.stat.reload() }
    }
    onActiveChanged: if (!active) lastCpu = null     // a load over a long gap means nothing
}
