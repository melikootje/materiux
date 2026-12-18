// SPDX-License-Identifier: GPL-3.0-or-later
// Attended test app: text entry for the physical and on-screen keyboards.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window

Window {
    visible: true
    title: "Typing test"
    color: "#1f1a24"
    // Tapping outside the fields ends editing, which closes the on-screen
    // keyboard (as a phone app would).
    MouseArea {
        anchors.fill: parent
        onClicked: sink.forceActiveFocus()
    }
    Item { id: sink }
    Column {
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
        spacing: 16
        Text { color: "#e8def8"; font.pixelSize: 20; text: "Tap a field and type; tap here to close the keyboard" ; width: parent.width; wrapMode: Text.Wrap }
        Repeater {
            model: 2
            Rectangle {
                id: field
                required property int index
                width: parent.width; height: 64; radius: 16; color: "#342d40"
                TextInput {
                    anchors.fill: parent; anchors.margins: 16
                    color: "#ffffff"; font.pixelSize: 24
                    inputMethodHints: field.index === 1 ? Qt.ImhDigitsOnly : Qt.ImhNone
                    onTextChanged: console.log("typetest field", field.index, JSON.stringify(text))
                }
            }
        }
    }
}
