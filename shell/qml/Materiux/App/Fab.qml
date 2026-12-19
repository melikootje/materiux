// SPDX-License-Identifier: GPL-3.0-or-later
// A floating action button (spec §15's expressive accent): the primary
// container block that starts the screen's main action. Radius 16 for
// every instance; pressing squeezes the corners like every other control.
import QtQuick
import Materiux.Theme
import Materiux.Components

Rectangle {
    id: root
    property string icon: "plus"
    property string text: ""
    signal clicked()

    implicitHeight: 56
    implicitWidth: Math.max(56, content.implicitWidth + 36)
    radius: tap.pressed ? Radius.m : Radius.l
    color: Theme.primaryContainer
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
        id: content
        anchors.centerIn: parent
        spacing: 8
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 22
            color: Theme.primaryContainerContent
        }
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.text !== ""
            role: "label"
            font.weight: Type.emphasis
            text: root.text
            color: Theme.primaryContainerContent
        }
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
