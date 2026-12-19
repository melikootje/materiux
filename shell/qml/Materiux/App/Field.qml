// SPDX-License-Identifier: GPL-3.0-or-later
// A single-line text field (spec §15 fields): the flat tonal level,
// radius 16, with a placeholder while empty. The on-screen or hardware
// keyboard edits it; Enter raises accepted() so the app can act on the
// value. inputMethodHints tells the input system what to expect.
import QtQuick
import Materiux.Theme
import Materiux.Components

Rectangle {
    id: root
    property string placeholder: ""
    property int inputMethodHints: 0
    property bool readOnly: false
    signal accepted()

    // Live two-way with the field's text.
    property alias text: input.text

    implicitHeight: 56
    radius: Radius.l
    color: Theme.tonal

    TypeText {
        id: hint
        anchors { left: input.left; verticalCenter: parent.verticalCenter }
        role: "body"
        text: root.placeholder
        visible: root.text === ""
        z: 1
    }
    TextInput {
        id: input
        anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16 }
        anchors.verticalCenter: parent.verticalCenter
        color: Theme.tonalContent
        font.family: Type.family
        font.pixelSize: 16
        inputMethodHints: root.inputMethodHints
        readOnly: root.readOnly
        Keys.onEnterPressed: root.accepted()
        Keys.onReturnPressed: root.accepted()
    }
}
