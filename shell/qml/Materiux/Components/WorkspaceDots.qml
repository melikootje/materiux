// SPDX-License-Identifier: GPL-3.0-or-later
// Workspace indicators: flat dots on the wallpaper, the current one a morphing
// pill with its number (spec §3).
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property int count: 0
    property int current: 0
    property var names: []
    signal selected(int index)

    implicitWidth: row.implicitWidth + 6
    implicitHeight: 19
    radius: height / 2
    color: "transparent"
    Accessible.role: Accessible.PageTabList
    Accessible.name: "Workspaces"

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 4
        Repeater {
            model: root.count
            delegate: Rectangle {
                id: dot
                required property int index
                readonly property bool selectedDot: index === root.current
                width: selectedDot ? 28 : 13
                height: 15
                radius: 7.5
                color: selectedDot ? Theme.primary : "transparent"
                Accessible.role: Accessible.PageTab
                Accessible.name: root.names[index] !== undefined ? root.names[index] : "Workspace " + (index + 1)
                Accessible.selected: selectedDot
                Behavior on width { NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot } }
                Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
                Rectangle {
                    anchors.centerIn: parent
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.surfaceContentMuted
                    visible: !dot.selectedDot
                }
                Text {
                    anchors.centerIn: parent
                    visible: dot.selectedDot
                    text: dot.index + 1
                    font.family: Type.family
                    font.pixelSize: 10
                    font.weight: Type.emphasis
                    color: Theme.primaryContent
                }
                TapHandler { onTapped: root.selected(dot.index) }
            }
        }
    }
}
