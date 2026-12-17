// SPDX-License-Identifier: GPL-3.0-or-later
// A 36 px round icon button (.round); accent = primary filled.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string icon: "grid"
    property real iconSize: 22
    property bool accent: false
    property string label: ""
    signal clicked()

    implicitWidth: Space.roundButton
    implicitHeight: Space.roundButton
    radius: width / 2
    color: accent ? Theme.primary : Theme.surfaceRaised
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: root.clicked()
    Keys.onReturnPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.accent ? Theme.primaryContent : Theme.surfaceContent
    }
    TapHandler { onTapped: root.clicked() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
