// SPDX-License-Identifier: GPL-3.0-or-later
// The desktop's primary clock widget (Revision 3.3 §8): a large flat
// lavender block, the time in oversized display type, the floral analogue
// clock tucked into its corner. No container inside the block.
import QtQuick
import Materiux.Theme

Block {
    id: root
    property date time: new Date()
    property string workspaceName: ""
    property bool live: true

    tone: "lavender"
    radius: Radius.xxl
    tight: ["bottomLeft"]
    padding: 20
    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.formatDateTime(time, "dddd d MMMM, hh:mm")

    TypeText {
        width: parent.width
        role: "title"
        text: Qt.formatDate(root.time, "dddd d MMMM")
        color: root.contentColor
    }
    RollingText {
        role: "display"
        text: Qt.formatTime(root.time, "hh:mm")
        color: root.contentColor
    }
    Item {
        width: parent.width
        height: clock.height - 34
        TypeText {
            anchors.bottom: parent.bottom
            width: parent.width - clock.width
            role: "label"
            visible: root.workspaceName !== ""
            text: root.workspaceName + " workspace"
            color: root.contentColor
        }
        FlowerClock {
            id: clock
            width: 112
            height: 112
            anchors.right: parent.right
            anchors.rightMargin: -6
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -6
            time: root.time
            live: false
            petalColor: Theme.accent("pink").fill
            discColor: Theme.dark ? root.contentColor : Theme.primary
            handColor: root.color
        }
    }

    // The desktop arriving: the floral clock blooms.
    function bloom() { clock.bloom() }

    Timer {
        interval: 30000
        repeat: true
        running: root.live && root.visible
        onTriggered: root.time = new Date()
    }
}
