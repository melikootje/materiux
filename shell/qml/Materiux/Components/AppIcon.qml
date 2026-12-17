// SPDX-License-Identifier: GPL-3.0-or-later
// One application (.app-item): icon container, optional Android badge,
// focus outline, name, optional type line and running dot. Shows the app's
// own icon (source) when it has one, else a line icon.
import QtQuick
import Materiux.Theme

Item {
    id: root
    property string name: ""
    property string icon: "grid"
    property url source: ""
    property color tint: Theme.primary
    property bool android: false
    property bool running: false
    property bool focused: false
    property string typeLabel: ""
    signal clicked()

    implicitWidth: 64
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

            Rectangle {
                anchors.fill: parent
                anchors.margins: -2
                radius: Radius.appIcon + 2
                color: "transparent"
                border.width: 2
                border.color: Theme.primary
                visible: root.focused
            }
            Rectangle {
                anchors.fill: parent
                radius: Radius.appIcon
                color: Theme.surfaceRaised
                Image {
                    anchors.centerIn: parent
                    width: 23
                    height: 23
                    sourceSize: Qt.size(46, 46)
                    source: root.source
                    visible: root.source.toString() !== ""
                }
                Icon {
                    anchors.centerIn: parent
                    name: root.icon
                    size: 23
                    color: Theme.dark ? root.tint : Theme.primary   // the prototype's light theme draws icons in primary
                    visible: root.source.toString() === ""
                }
            }
            Rectangle {
                visible: root.android
                width: 13
                height: 13
                radius: 7
                x: parent.width - 11
                y: parent.height - 11
                color: Theme.androidBadge
                Text {
                    anchors.centerIn: parent
                    text: "A"
                    font.family: Type.family
                    font.pixelSize: 8
                    font.weight: 750
                    color: Theme.androidBadgeContent
                }
            }
        }
        TypeText {
            width: parent.width
            role: "small"
            muted: false
            horizontalAlignment: Text.AlignHCenter
            text: root.name
        }
        TypeText {
            width: parent.width
            visible: root.typeLabel !== ""
            role: "small"
            font.pixelSize: 9
            horizontalAlignment: Text.AlignHCenter
            text: root.typeLabel
        }
        RunningDot {
            anchors.horizontalCenter: parent.horizontalCenter
            running: root.running
            focused: root.focused
        }
    }
    TapHandler { onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: Radius.appIcon }
}
