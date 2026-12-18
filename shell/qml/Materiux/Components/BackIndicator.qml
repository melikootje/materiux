// SPDX-License-Identifier: GPL-3.0-or-later
// The side-edge gesture's indicator: a flat tonal circle with an arrow
// that slides out from the edge with the finger. When a release would go
// back (or forward) it fills with the primary colour and springs larger;
// on release it slips back to the edge. No shadow, no glow.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string side: "left"
    property real progress: 0            // 0..1, from the gesture
    property bool armed: false
    property real fingerY: 0
    property bool active: false

    readonly property real size: 44
    width: size
    height: size
    y: fingerY - size / 2
    // Slides in from just beyond the edge.
    readonly property real travel: shown * (size + 26)
    x: side === "left" ? -size + travel : parent.width - travel
    property real shown: active ? Math.max(progress, 0.15) : 0
    Behavior on shown { enabled: !root.active; NumberAnimation { duration: Motion.ms(Motion.sheetLeave); easing.type: Easing.InCubic } }
    visible: shown > 0.01

    Rectangle {
        anchors.centerIn: parent
        width: root.size
        height: root.size
        radius: width / 2
        color: root.armed ? Theme.primary : Theme.tonal
        scale: root.armed ? 1.12 : 0.88 + 0.12 * root.progress
        Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
        Behavior on scale { NumberAnimation { duration: Motion.ms(Motion.pop); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot } }
        Icon {
            anchors.centerIn: parent
            name: root.side === "left" ? "back" : "forward"
            size: 22
            color: root.armed ? Theme.primaryContent : Theme.tonalContent
        }
    }
}
