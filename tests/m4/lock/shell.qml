// M4 lock test: a real ext-session-lock-v1 client (Quickshell WlSessionLock).
// M4_UNLOCK_AFTER=<s>: unlock after that many seconds; unset: stay locked.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    WlSessionLock {
        id: lock
        locked: true
        onSecureChanged: console.log("m4-lock secure:", secure)
        WlSessionLockSurface {
            color: "#1f1a24"
            Text {
                anchors.centerIn: parent
                text: "M4 lock test"
                color: "#d1baff"
                font.pixelSize: 28
            }
        }
    }
    Timer {
        interval: (parseInt(Quickshell.env("M4_UNLOCK_AFTER")) || 0) * 1000
        running: interval > 0
        onTriggered: { console.log("m4-lock unlocking"); lock.locked = false }
    }
}
