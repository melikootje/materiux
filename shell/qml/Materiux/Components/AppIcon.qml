// SPDX-License-Identifier: GPL-3.0-or-later
// ApplicationIcon (Revision 3.3.1 §6): one application, the same wherever
// it appears (Gesture Deck strip, launcher, overview, contextual dock): a
// flat rounded-square container in the app's colour, an optional Android
// badge, its name, an optional type line and the running indicator. The
// focused app's container morphs to a circle and its dot to a pill, the
// same for every app. `compact` leaves out the labels (contextual dock).
// Shows the app's own icon (source) when it has one.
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
    property bool compact: false
    signal clicked()

    readonly property var family: Theme.accent(tone)
    implicitWidth: compact ? Space.appIconCompact : 72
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
        spacing: root.compact ? 4 : 6
        Rectangle {
            id: container
            readonly property real size: root.compact ? Space.appIconCompact : Space.appIcon
            readonly property real scale_: size / Space.appIcon
            width: size
            height: size
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.family.fill
            radius: tap.pressed ? Radius.appIconPressed * scale_
                  : root.focused ? size / 2 : Radius.appIcon * scale_
            Behavior on radius {
                NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
            }
            Image {
                anchors.centerIn: parent
                width: root.compact ? 22 : 26
                height: width
                sourceSize: Qt.size(52, 52)
                source: root.source
                visible: root.source.toString() !== ""
            }
            Icon {
                anchors.centerIn: parent
                name: root.icon
                size: root.compact ? 21 : 24
                color: root.family.content
                visible: root.source.toString() === ""
                scale: tap.pressed ? 0.86 : 1
                Behavior on scale { NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot } }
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
            visible: !root.compact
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
            visible: root.typeLabel !== "" && !root.compact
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
    FocusRing { visible: root.activeFocus; baseRadius: Radius.appIcon }
}
