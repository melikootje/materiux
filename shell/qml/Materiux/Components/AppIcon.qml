// SPDX-License-Identifier: GPL-3.0-or-later
// One application (Revision 3.3 §8): its icon on a flat shape in the app's
// accent tone, an optional Android badge, its name, an optional type line
// and the running indicator. The focused app is shown by shape (the circle
// morphs to a scalloped cookie and the dot to a pill), not by an outline or
// glow. Shows the app's own icon (source) when it has one.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string name: ""
    property string icon: "grid"
    property url source: ""
    property string tone: Theme.toneFor(name)
    property bool android: false
    property bool running: false
    property bool focused: false
    property string typeLabel: ""
    signal clicked()

    readonly property var family: Theme.accent(tone)
    implicitWidth: 72
    implicitHeight: column.implicitHeight + 4
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: name + (android ? ", Android app" : "") + (focused ? ", focused" : running ? ", running" : "")
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Column {
        id: column
        y: 2
        width: parent.width
        spacing: 6
        Item {
            width: Space.appIcon
            height: Space.appIcon
            anchors.horizontalCenter: parent.horizontalCenter
            MorphShape {
                anchors.fill: parent
                kind: tap.pressed ? "squircle" : root.focused ? "cookie9" : "circle"
                color: root.family.fill
            }
            Image {
                anchors.centerIn: parent
                width: 26
                height: 26
                sourceSize: Qt.size(52, 52)
                source: root.source
                visible: root.source.toString() !== ""
            }
            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: 24
                color: root.family.content
                visible: root.source.toString() === ""
            }
            Rectangle {
                visible: root.android
                width: 17
                height: 17
                radius: 8.5
                x: parent.width - 14
                y: parent.height - 14
                color: Theme.androidBadge
                Text {
                    anchors.centerIn: parent
                    text: "A"
                    font.family: Type.family
                    font.pixelSize: 10
                    font.weight: 750
                    color: Theme.androidBadgeContent
                }
            }
        }
        TypeText {
            width: parent.width
            role: "small"
            muted: false
            font.weight: root.focused ? Type.emphasis : 400
            horizontalAlignment: Text.AlignHCenter
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 10
            text: root.name
        }
        TypeText {
            width: parent.width
            visible: root.typeLabel !== ""
            role: "small"
            font.pixelSize: 10
            horizontalAlignment: Text.AlignHCenter
            text: root.typeLabel
        }
        RunningDot {
            anchors.horizontalCenter: parent.horizontalCenter
            running: root.running
            focused: root.focused
        }
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: Radius.l }
}
