// SPDX-License-Identifier: GPL-3.0-or-later
// SecondaryActionButton (Revision 3.3.1 §6): a compact flat capsule with
// an icon and a label (Controls, Layouts). Same height, padding and corners
// for every instance; pressing squeezes the corners.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: ""
    property string text: ""
    signal clicked()

    readonly property color contentColor: Theme.tonalContent
    implicitHeight: Space.secondaryActionHeight
    implicitWidth: row.implicitWidth + 40
    radius: tap.pressed ? Radius.secondaryActionPressed : height / 2
    color: Theme.tonal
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
