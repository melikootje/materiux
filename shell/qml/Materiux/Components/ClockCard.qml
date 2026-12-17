// SPDX-License-Identifier: GPL-3.0-or-later
// The desktop's primary clock widget (.clock-card).
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property date time: new Date()
    property string workspaceName: ""
    property bool live: true

    color: Theme.primaryContainer
    radius: Radius.clockCard
    implicitHeight: Math.max(text.implicitHeight, clock.height) + 34
    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.formatDateTime(time, "dddd d MMMM, hh:mm")

    Column {
        id: text
        x: 15
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 30 - clock.width - 8
        TypeText {
            width: parent.width
            role: "eyebrow"
            muted: false
            opacity: 0.72
            text: Qt.formatDate(root.time, "ddd · d MMMM")
        }
        TypeText {
            width: parent.width
            role: "clock"
            text: Qt.formatTime(root.time, "hh:mm")
        }
        TypeText {
            width: parent.width
            role: "label"
            opacity: 0.8
            visible: root.workspaceName !== ""
            text: root.workspaceName + " workspace"
        }
    }
    FlowerClock {
        id: clock
        anchors.right: parent.right
        anchors.rightMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        time: root.time
        live: false
    }
    Timer {
        interval: 30000
        repeat: true
        running: root.live && root.visible
        onTriggered: root.time = new Date()
    }
}
