// SPDX-License-Identifier: GPL-3.0-or-later
// Notes model ordering, edits, deletion and empty previews.
import QtQuick
import QtTest
import "../notes/Notes.js" as Notes

Item {
    width: 100
    height: 100

    TestCase {
        name: "Notes"

        function test_upsert_and_sort() {
            const first = { id: "a", title: "First", body: "", updated: 1 }
            const second = { id: "b", title: "Second", body: "", updated: 2 }
            const notes = Notes.upsert([first, second], { id: "a", title: "Edited", body: "", updated: 3 })
            compare(notes.length, 2)
            compare(notes[0].id, "a")
            compare(notes[0].title, "Edited")
            compare(notes[1].id, "b")
        }

        function test_remove() {
            const notes = Notes.remove([{ id: "a" }, { id: "b" }], "a")
            compare(notes.length, 1)
            compare(notes[0].id, "b")
        }

        function test_preview() {
            compare(Notes.preview({ body: "  a\n  thought  " }), "a thought")
            compare(Notes.preview({ body: "  " }), "No additional text")
        }
    }
}
