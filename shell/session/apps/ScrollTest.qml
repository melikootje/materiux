// SPDX-License-Identifier: GPL-3.0-or-later
// Attended test app: vertical and horizontal scrolling near the bottom
// edge. A scroll here must never open the dock or deck (spec §7a).
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window

Window {
    visible: true
    title: "Scroll test"
    color: "#1f1a24"
    ListView {
        id: rows
        anchors { top: parent.top; left: parent.left; right: parent.right; bottom: strip.top }
        model: 200
        delegate: Rectangle {
            id: row
            required property int index
            width: rows.width; height: 64
            color: index % 2 ? "#2a2433" : "#241f2c"
            Text { anchors.verticalCenter: parent.verticalCenter; x: 20; color: "#e8def8"; font.pixelSize: 22; text: "Row " + row.index }
        }
    }
    ListView {   // horizontal, right above the edge: the hardest case
        id: strip
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 140
        orientation: ListView.Horizontal
        model: 60
        delegate: Rectangle {
            id: cell
            required property int index
            width: 120; height: strip.height
            color: ["#493779", "#5b3f6e", "#3d4a7a"][cell.index % 3]
            Text { anchors.centerIn: parent; color: "#ffffff"; font.pixelSize: 26; text: cell.index }
        }
    }
}
