// SPDX-License-Identifier: GPL-3.0-or-later
// PrimaryNavigationButton (Revision 3.3.1 §6): a large flat rounded
// rectangle with an icon and a label, for the Gesture Deck's Desktop and
// Workspaces and the overview's Return to desktop. Every instance has the
// same height, corners and padding; only the colour role differs
// ("primary" or "container"). Pressing squeezes the corners, the same for
// all.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: "home"
    property string text: ""
    property string role: "container"       // "primary" | "container"
    signal clicked()

    readonly property bool primaryRole: role === "primary"
    readonly property color contentColor: primaryRole ? Theme.primaryContent : Theme.primaryContainerContent
    implicitHeight: Space.navButtonHeight
    implicitWidth: row.implicitWidth + 40
    radius: tap.pressed ? Radius.navButtonPressed : Radius.navButton
    color: primaryRole ? Theme.primary : Theme.primaryContainer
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
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            size: 24
            color: root.contentColor
        }
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 18 - 24 - 10 - 14
            role: "title"
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 13
            text: root.text
            color: root.contentColor
        }
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: Radius.navButton }
}
