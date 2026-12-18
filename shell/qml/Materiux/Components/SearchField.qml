// SPDX-License-Identifier: GPL-3.0-or-later
// The universal search entry as a button that opens the launcher; the
// launcher has the editable field. A flat tonal pill (Revision 3.3 §8).
import QtQuick
import Materiux.Theme

Rectangle {
    id: root
    property string placeholder: "Apps, files, commands…"
    signal activated()

    implicitHeight: Space.searchHeight
    radius: height / 2
    color: Theme.tonal
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: "Search: " + placeholder
    Accessible.onPressAction: root.activated()
    Keys.onReturnPressed: root.activated()

    Row {
        x: 18
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10
        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "search"
            size: 20
            color: Theme.tonalContent
        }
        TypeText {
            anchors.verticalCenter: parent.verticalCenter
            width: root.width - 18 - 20 - 10 - 18
            role: "body"
            muted: true
            text: root.placeholder
        }
    }
    TapHandler { onTapped: root.activated() }
    FocusRing { visible: root.activeFocus; baseRadius: root.radius }
}
