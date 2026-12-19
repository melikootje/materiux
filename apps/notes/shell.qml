// SPDX-License-Identifier: GPL-3.0-or-later
// Notes stores plain text locally; it does not claim sync or encryption.
pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import Materiux.Theme
import Materiux.Components
import Materiux.App
import "Notes.js" as Notes

ShellRoot {
    Store {
        id: store
        name: "notes"
        onValueChanged: {
            if (store.value && Array.isArray(store.value.notes))
                win.notes = Notes.sorted(store.value.notes)
            win.loading = false
        }
    }
    Timer {
        interval: 800
        running: true
        onTriggered: win.loading = false
    }
    Timer { id: saveDelay; interval: 300; onTriggered: win.persist() }

    AppWindow {
        id: win
        appTitle: selectedId === "" ? "Notes" : "Edit note"
        canGoBack: selectedId !== ""
        actions: selectedId === "" ? [] : [{ id: "delete", icon: "trash", text: "Delete" }]
        property string selectedId: ""
        property var notes: []
        property var selected: notes.find(note => note.id === selectedId) || null
        property bool loading: true

        function persist() { store.save({ version: 1, notes: win.notes }) }
        function createNote() {
            const id = Date.now().toString(36) + Math.random().toString(36).slice(2, 7)
            win.notes = Notes.upsert(win.notes, { id, title: "", body: "", updated: Date.now() })
            win.selectedId = id
            win.persist()
        }
        function editNote(field, value) {
            if (!win.selected) return
            const note = { id: win.selected.id, title: win.selected.title,
                           body: win.selected.body, updated: Date.now() }
            note[field] = value
            win.notes = Notes.upsert(win.notes, note)
            saveDelay.restart()
        }
        function back() {
            if (win.selectedId !== "") win.selectedId = ""
            else Qt.quit()
        }
        onBackRequested: back()
        onActionClicked: id => {
            if (id === "delete" && win.selectedId !== "") {
                win.notes = Notes.remove(win.notes, win.selectedId)
                win.persist()
                win.selectedId = ""
            }
        }

        Item {
            anchors.fill: parent
            visible: win.selectedId === ""
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.ms(Motion.morph) } }
            EmptyState {
                visible: !win.loading && win.notes.length === 0
                icon: "notes"
                title: "No notes yet"
                explanation: "Create a note to keep a thought nearby. Notes are stored on this device."
            }
            Flickable {
                anchors.fill: parent
                contentHeight: list.implicitHeight + 20
                clip: true
                Column {
                    id: list
                    width: parent.width
                    Repeater {
                        model: win.notes
                        delegate: Rectangle {
                            id: noteRow
                            required property var modelData
                            width: list.width
                            height: 76
                            color: rowTap.pressed ? Theme.tonal : "transparent"
                            radius: rowTap.pressed ? Radius.m : 0
                            Behavior on color { ColorAnimation { duration: Motion.ms(Motion.morph) } }
                            Icon {
                                anchors { left: parent.left; leftMargin: 16; verticalCenter: parent.verticalCenter }
                                name: "notes"
                                size: 23
                            }
                            Column {
                                anchors { left: parent.left; leftMargin: 54; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                                spacing: 3
                                TypeText {
                                    width: parent.width
                                    role: "title"
                                    text: noteRow.modelData.title.trim() || "Untitled note"
                                }
                                TypeText {
                                    width: parent.width
                                    role: "small"
                                    text: noteRow.modelData.title.trim() !== "" ? Notes.preview(noteRow.modelData) : "Add a title to identify this note"
                                }
                            }
                            TapHandler { id: rowTap; onTapped: win.selectedId = noteRow.modelData.id }
                        }
                    }
                }
            }
            Fab {
                anchors { right: parent.right; bottom: parent.bottom; margins: 24 }
                icon: "plus"
                text: "New note"
                onClicked: win.createNote()
            }
        }

        Column {
            anchors { fill: parent; margins: 20; topMargin: 16; bottomMargin: 24 }
            spacing: 12
            visible: win.selectedId !== ""
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Motion.ms(Motion.morph) } }
            Field {
                id: titleField
                width: parent.width
                placeholder: "Title"
                text: win.selected ? win.selected.title : ""
                onTextChanged: if (win.selected && text !== win.selected.title) win.editNote("title", text)
            }
            Rectangle {
                width: parent.width
                height: parent.height - titleField.height - parent.spacing
                radius: Radius.l
                color: Theme.tonal
                TextArea {
                    anchors.fill: parent
                    anchors.margins: 16
                    color: Theme.tonalContent
                    font.family: Type.family
                    font.pixelSize: 16
                    wrapMode: TextEdit.Wrap
                    placeholderText: "Write a note…"
                    text: win.selected ? win.selected.body : ""
                    onTextChanged: if (win.selected && text !== win.selected.body) win.editNote("body", text)
                    background: null
                }
            }
        }
    }
}
