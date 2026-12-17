// SPDX-License-Identifier: GPL-3.0-or-later
// The universal search entry (.search) as a button that opens the
// launcher; the launcher has the editable field.
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string placeholder: "Apps, files, commands…"
    signal activated()

    implicitHeight: 41
    radius: Radius.search
    color: Theme.surfaceRaised
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Search: " + placeholder
    Accessible.onPressAction: root.activated()
    Keys.onReturnPressed: root.activated()

    Row {
        x: 13
        anchors.verticalCenter: parent.verticalCenter
        spacing: 9
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 18
            color: Theme.primary
        }
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 13 - 18 - 9 - 13
            role: "label"
            muted: true
            text: root.placeholder
        }
    }
    TapHandler { onTapped: root.activated() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
