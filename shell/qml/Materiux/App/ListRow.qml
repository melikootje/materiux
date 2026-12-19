// SPDX-License-Identifier: GPL-3.0-or-later
// One row of an app list: a leading icon or Avatar, title and subtitle,
// and trailing text (a value, a time, a size). Tapping raises clicked();
// holding (pressing and not releasing) raises pressAndHold(), the Material
// row's context action (open, preview). The row shows the tonal level
// while pressed, nothing otherwise: lists stay flat.
import QtQuick
import Materiux.Theme
import Materiux.Components

Rectangle {
    id: root
    property string icon: ""
    property string avatar: ""      // a person name; replaces the icon
    property string title: ""
    property string subtitle: ""
    property string trailing: ""
    signal clicked()
    signal pressAndHold()

    implicitHeight: 64
    color: tap.pressed ? Theme.tonal : "transparent"
    radius: tap.pressed ? Radius.m : 0
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: subtitle !== "" ? title + ", " + subtitle : title
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()

    Item {
        id: lead
        anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
        width: root.avatar !== "" ? avatarView.width : glyph.width
        Icon {
            id: glyph
            anchors.verticalCenter: parent.verticalCenter
            visible: root.avatar === "" && root.icon !== ""
            name: root.icon
            size: 24
            color: Theme.surfaceContent
        }
        Avatar {
            id: avatarView
            anchors.verticalCenter: parent.verticalCenter
            visible: root.avatar !== ""
            name: root.avatar
        }
    }
    Column {
        anchors { left: lead.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
        width: Math.max(0, root.width - lead.x - lead.width - trailingView.width - 40)
        spacing: 2
        TypeText {
            width: parent.width
            role: "title"
            text: root.title
        }
        TypeText {
            width: parent.width
            visible: root.subtitle !== ""
            role: "small"
            text: root.subtitle
        }
    }
    TypeText {
        id: trailingView
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        role: "small"
        // Trailing text may be a value worth reading at full strength.
        muted: false
        horizontalAlignment: Text.AlignRight
        text: root.trailing
    }
    TapHandler {
        id: tap
        longPressThreshold: 0.5
        property bool holding: false
        onLongPressed: {
            tap.holding = true
            root.pressAndHold()
        }
        onTapped: {
            if (!tap.holding) root.clicked()
            tap.holding = false
        }
    }
    Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
}
