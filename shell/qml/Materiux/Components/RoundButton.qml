// SPDX-License-Identifier: GPL-3.0-or-later
// A round icon-only button (Revision 3.3.1 §6): a flat circle, primary when
// it is the accent, else tonal or an accent family. `morphed` is a state
// (for example playing): the circle becomes a rounded square, the same for
// every round button. Pressing squeezes it.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: "grid"
    property real iconSize: 22
    property bool accent: false
    property string tone: ""
    property bool morphed: false
    property string label: ""
    signal clicked()

    readonly property color contentColor: accent ? Theme.primaryContent : tone !== "" ? Theme.accent(tone).content : Theme.tonalContent
    implicitWidth: Space.roundButton
    implicitHeight: Space.roundButton
    radius: tap.pressed ? width * 0.22 : morphed ? width * 0.32 : width / 2
    color: accent ? Theme.primary : tone !== "" ? Theme.accent(tone).fill : Theme.tonal
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()
    Behavior on radius {
        NumberAnimation { duration: Motion.ms(Motion.shapeMorph); easing.type: Easing.OutBack; easing.overshoot: Motion.springOvershoot }
    }

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.contentColor
    }
    TapHandler { id: tap; onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.width / 2 }
}
