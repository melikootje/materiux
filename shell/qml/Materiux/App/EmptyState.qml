// SPDX-License-Identifier: GPL-3.0-or-later
// The honest empty state (project rule: no control without a data source
// shows fake data): what is missing, in one centred group of icon, title
// and explanation. Used when a store is empty or a device is absent.
import QtQuick
import Materiux.Theme
import Materiux.Components

Column {
    id: root
    property string icon: "info"
    property string title: ""
    property string explanation: ""

    anchors.centerIn: parent
    spacing: Space.gap + 4
    width: Math.min(420, parent.width - 2 * Space.sheetPadding)

    Icon {
        anchors.horizontalCenter: parent.horizontalCenter
        name: root.icon
        size: 40
        color: Theme.surfaceContentMuted
    }
    TypeText {
        anchors.horizontalCenter: parent.horizontalCenter
        role: "title"
        horizontalAlignment: Text.AlignHCenter
        width: parent.width
        text: root.title
    }
    TypeText {
        anchors.horizontalCenter: parent.horizontalCenter
        role: "body"
        horizontalAlignment: Text.AlignHCenter
        width: parent.width
        text: root.explanation
    }
}
