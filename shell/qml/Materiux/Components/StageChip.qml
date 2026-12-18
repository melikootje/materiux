// SPDX-License-Identifier: GPL-3.0-or-later
// Feedback during the edge gesture: which stage a release would commit
// (Revision 3.2). All three dim when a release would commit nothing.
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string stage: ""
    readonly property var stages: [["dock", "Dock"], ["deck", "Deck"], ["desktop", "Desktop"]]

    function appear() { popIn.restart() }
    ParallelAnimation {
        id: popIn
        NumberAnimation { target: root; property: "scale"; from: Motion.reduced ? 1 : 0.85; to: 1; duration: Motion.ms(Motion.pop); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
        NumberAnimation { target: root; property: "opacity"; from: Motion.reduced ? 1 : 0; to: 1; duration: Motion.ms(Motion.stage) }
    }

    implicitWidth: row.implicitWidth + 8
    implicitHeight: row.implicitHeight + 8
    radius: height / 2
    color: Theme.surface
    Accessible.role: Accessible.StaticText
    Accessible.name: stage === "" ? "Release to cancel" : "Release for " + stage

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 3
        Repeater {
            model: root.stages
            delegate: Rectangle {
                id: seg
                required property var modelData
                readonly property bool on: modelData[0] === root.stage
                width: label.implicitWidth + 24
                height: label.implicitHeight + 12
                radius: on ? height / 2 : Radius.s
                color: on ? Theme.primary : Theme.tonal
                opacity: root.stage === "" ? 0.45 : 1
                Behavior on color { ColorAnimation { duration: Motion.ms(Motion.stage) } }
                Behavior on radius { NumberAnimation { duration: Motion.ms(Motion.stage) } }
                TypeText {
                    id: label
                    anchors.centerIn: parent
                    role: "small"
                    font.weight: Type.emphasis
                    text: seg.modelData[1]
                    color: seg.on ? Theme.primaryContent : Theme.tonalContent
                }
            }
        }
    }
}
