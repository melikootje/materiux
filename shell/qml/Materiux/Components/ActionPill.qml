// SPDX-License-Identifier: GPL-3.0-or-later
// An action (Revision 3.3 shape rule, docs/VISUAL_DESIGN.md §3): a flat
// pill with an icon and a label, tonal, or primary for the one main action
// of a sheet. Pressing squeezes its corners.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    property bool accent: false
    signal clicked()

    readonly property color contentColor: accent ? Theme.primaryContent : Theme.tonalContent
    implicitHeight: 52
    implicitWidth: row.implicitWidth + 40
    radius: tap.pressed ? Radius.m : height / 2
    color: accent ? Theme.primary : Theme.tonal
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Behavior on radius {
        NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.icon !== ""
            name: root.icon || "grid"
            size: 20
            color: root.contentColor
        }
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            role: "label"
            font.weight: Type.emphasis
            text: root.text
            color: root.contentColor
        }
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.height / 2 }
}
