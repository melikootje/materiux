// SPDX-License-Identifier: GPL-3.0-or-later
// A horizontal value slider (Revision 3.3 §8):
// drag or tap the track, arrow keys step by 5.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property real from: 0
    property real to: 100
    property real value: 0
    property real stepSize: 5
    property string label: ""
    signal moved(real value)

    implicitHeight: 40
    activeFocusOnTab: true
    Accessible.role: Accessible.Slider
    Accessible.name: label
    Accessible.onIncreaseAction: step(1)
    Accessible.onDecreaseAction: step(-1)
    Keys.onRightPressed: step(1)
    Keys.onUpPressed: step(1)
    Keys.onLeftPressed: step(-1)
    Keys.onDownPressed: step(-1)

    readonly property real position: to > from ? (value - from) / (to - from) : 0
    function setValue(v) {
        const c = Math.max(from, Math.min(to, v))
        if (c !== value) {
            value = c
            moved(c)
        }
    }
    function step(direction) { setValue(value + direction * stepSize) }
    function setFromX(x) { setValue(from + Math.max(0, Math.min(1, (x - 8) / (width - 16))) * (to - from)) }

    // Material 3 Expressive slider: a thick pill track, the active part in
    // primary, a gap, and a slim vertical handle. Flat, no thumb shadow.
    readonly property real handleX: 8 + (width - 16) * position
    Rectangle {   // active part
        x: 8
        width: Math.max(0, root.handleX - 6 - x)
        height: 16
        anchors.verticalCenter: parent.verticalCenter
        radius: 8
        topRightRadius: 3
        bottomRightRadius: 3
        color: Theme.primary
        visible: width > 0
    }
    Rectangle {   // inactive part
        x: root.handleX + 6
        width: Math.max(0, root.width - 8 - x)
        height: 16
        anchors.verticalCenter: parent.verticalCenter
        radius: 8
        topLeftRadius: 3
        bottomLeftRadius: 3
        color: Theme.tonal
        visible: width > 0
    }
    Rectangle {   // handle
        x: root.handleX - width / 2
        width: 4
        height: 34
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.primary
        FocusRing { visible: root.activeFocus; baseRadius: 2 }
    }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        onPressed: mouse => root.setFromX(mouse.x)
        onPositionChanged: mouse => { if (pressed) root.setFromX(mouse.x) }
    }
}
