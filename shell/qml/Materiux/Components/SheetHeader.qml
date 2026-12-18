// SPDX-License-Identifier: GPL-3.0-or-later
// A sheet's header row: eyebrow label and a close button.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string label: ""
    signal closeRequested()

    implicitHeight: 28
    TypeText {
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - close.width - 8
        role: "eyebrow"
        text: root.label
    }
    Item {
        id: close
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        width: 28
        height: 28
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Dismiss"
        Accessible.onPressAction: root.closeRequested()
        Keys.onReturnPressed: root.closeRequested()
        Icon {
            anchors.centerIn: parent
            name: "close"
            size: 20
            color: Theme.surfaceContentMuted
        }
        TapHandler { onTapped: root.closeRequested() }
        FocusRing { visible: close.activeFocus; baseRadius: 12 }
    }
}
