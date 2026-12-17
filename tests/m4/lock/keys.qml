// M4: lock surface that logs every key it receives, to test whether
// synthetic input (virtual-keyboard, e.g. wtype) reaches a locked session.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    WlSessionLock {
        locked: true
        onSecureChanged: console.log("m4-lock secure:", secure)
        WlSessionLockSurface {
            color: "#1f1a24"
            Item {
                anchors.fill: parent
                focus: true
                Keys.onPressed: (e) => console.log("m4-lock key:", e.text, e.key)
            }
        }
    }
    Timer { interval: 12000; running: true; onTriggered: Qt.quit() }
}
