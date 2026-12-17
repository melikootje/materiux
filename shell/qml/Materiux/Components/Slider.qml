// SPDX-License-Identifier: GPL-3.0-or-later
// A horizontal value slider (the prototype's range input, accent primary):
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

    implicitHeight: 24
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

    Rectangle {
        id: track
        x: 8
        width: root.width - 16
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.surfaceContentMuted
        opacity: 0.35
    }
    Rectangle {
        x: 8
        width: track.width * root.position
        height: 4
        radius: 2
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.primary
    }
    Rectangle {
        x: 8 + track.width * root.position - width / 2
        width: 16
        height: 16
        radius: 8
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.primary
        FocusRing { visible: root.activeFocus; baseRadius: 8 }
    }
    MouseArea {
        anchors.fill: parent
        preventStealing: true
        onPressed: mouse => root.setFromX(mouse.x)
        onPositionChanged: mouse => { if (pressed) root.setFromX(mouse.x) }
    }
}
