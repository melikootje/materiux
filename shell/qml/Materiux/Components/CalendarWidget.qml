// SPDX-License-Identifier: GPL-3.0-or-later
// The week on the desktop (Revision 3.3 §8): a flat pink block with the
// month and this week's days; today is a primary scalloped shape. Computed
// from the clock only; events join when a calendar service exists.
pragma ComponentBehavior: Bound
import QtQuick
import Materiux.Theme

Block {
    id: root
    property date date: new Date()
    tone: "pink"
    radius: Radius.xl
    padding: 16
    Accessible.role: Accessible.StaticText
    Accessible.name: Qt.formatDate(date, "dddd d MMMM yyyy")

    // Monday of this week
    readonly property date monday: {
        const d = new Date(date.getFullYear(), date.getMonth(), date.getDate())
        d.setDate(d.getDate() - ((d.getDay() + 6) % 7))
        return d
    }
    // The desktop arriving: today's marker unfolds from a circle into its
    // scalloped shape with a small turn.
    property string todayKind: "cookie9"
    property real todaySpin: 0
    function bloom() {
        if (Motion.reduced) return
        todayKind = "circle"
        todayKind = "cookie9"
        spinIn.restart()
    }
    NumberAnimation { id: spinIn; target: root; property: "todaySpin"; from: -40; to: 0; duration: Motion.bloom; easing.type: Easing.OutBack; easing.overshoot: 1.2 }

    TypeText { role: "title"; text: Qt.formatDate(root.date, "MMMM"); color: root.contentColor }
    Item { width: 1; height: 10 }
    Row {
        width: parent.width
        Repeater {
            model: 7
            delegate: Column {
                id: day
                required property int index
                readonly property date d: new Date(root.monday.getFullYear(), root.monday.getMonth(), root.monday.getDate() + index)
                readonly property bool today: d.getDate() === root.date.getDate() && d.getMonth() === root.date.getMonth()
                width: parent.width / 7
                spacing: 4
                TypeText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    role: "small"
                    muted: false
                    text: Qt.formatDate(day.d, "ddd").charAt(0)
                    color: root.contentColor
                }
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 36; height: 36
                    DecorativeShape { anchors.fill: parent; visible: day.today; kind: root.todayKind; spin: root.todaySpin; color: Theme.primary }
                    Text {
                        anchors.centerIn: parent
                        text: day.d.getDate()
                        font.family: Type.family
                        font.pixelSize: 15
                        font.weight: day.today ? 700 : 500
                        color: day.today ? Theme.primaryContent : root.contentColor
                    }
                }
            }
        }
    }
}
