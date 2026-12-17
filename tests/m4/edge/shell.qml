// M4: the Materiux edge strip as a layer surface: bottom, 15 px tall,
// no exclusive zone (applications keep their full height), input only
// inside the strip.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    PanelWindow {
        anchors { left: true; right: true; bottom: true }
        implicitHeight: 15
        exclusiveZone: 0
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "materiux-edge"
        color: "transparent"
        Rectangle { anchors.centerIn: parent; width: 72; height: 4; radius: 2; color: "#d1baff" }
        MouseArea {
            anchors.fill: parent
            onPressed: console.log("m4-edge pressed", mouse.x, mouse.y)
        }
    }
}
