// SPDX-License-Identifier: GPL-3.0-or-later
// Attended test app: draws every touch point with its window coordinates,
// for touch mapping before and after rotation.
import QtQuick
import QtQuick.Window

Window {
    id: win
    visible: true
    title: "Touch test"
    color: "#101014"
    Text {
        anchors.centerIn: parent
        color: "#9a90a8"; font.pixelSize: 20
        text: win.width + " x " + win.height + "\ntouch anywhere"
        horizontalAlignment: Text.AlignHCenter
    }
    Rectangle { x: 0; y: 0; width: 40; height: 40; color: "#d1baff" }   // top-left marker
    MultiPointTouchArea {
        anchors.fill: parent
        touchPoints: [TouchPoint { id: a }, TouchPoint { id: b }]
        onPressed: points => { for (const p of points) console.log("touchtest down", Math.round(p.x), Math.round(p.y)) }
    }
    Repeater {
        model: [a, b]
        Item {
            required property var modelData
            visible: modelData.pressed
            x: modelData.x; y: modelData.y
            Rectangle { x: -30; y: -30; width: 60; height: 60; radius: 30; color: "transparent"; border.color: "#efb6d2"; border.width: 3 }
            Text { x: 36; y: -12; color: "#ffffff"; font.pixelSize: 20; text: Math.round(parent.x) + ", " + Math.round(parent.y) }
        }
    }
}
