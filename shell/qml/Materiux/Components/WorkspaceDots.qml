// SPDX-License-Identifier: GPL-3.0-or-later
// Workspace indicators (.dots): small dots, the current one a morphing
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
    color: Theme.surfaceRaised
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
                width: selectedDot ? 25 : 13
                height: 13
                radius: 6.5
                color: selectedDot ? Theme.primary : "transparent"
                Accessible.role: Accessible.PageTab
                Accessible.name: root.names[index] !== undefined ? root.names[index] : "Workspace " + (index + 1)
                Accessible.selected: selectedDot
                Behavior on width { NumberAnimation { duration: Motion.ms(Motion.morph); easing.type: Easing.BezierSpline; easing.bezierCurve: Motion.emphasized } }
                Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
                Rectangle {
                    anchors.centerIn: parent
                    width: 5
                    height: 5
                    radius: 2.5
                    color: Theme.surfaceContentMuted
                    visible: !dot.selectedDot
                }
                Text {
                    anchors.centerIn: parent
                    visible: dot.selectedDot
                    text: dot.index + 1
                    font.family: Type.family
                    font.pixelSize: 9
                    font.weight: Type.emphasis
                    color: Theme.primaryContent
                }
                TapHandler { onTapped: root.selected(dot.index) }
            }
        }
    }
}
