// SPDX-License-Identifier: GPL-3.0-or-later
// An app's JSON store: $HOME/.local/share/materiux/<name>.json, read
// through a Quickshell FileView (watched, so another app's change —
// Phone and Messages both read the contacts store — arrives), written
// atomically. The directory is created once with a Process whose fixed
// argv is [mkdir, -p, dir] (no shell, and `name` must be a plain id,
// so no user text ever reaches argv). value is the parsed JSON (null
// when the file is missing or unreadable); save(v) writes JSON text.
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: store
    // The app's store id: lower-case letters, digits and dashes only.
    property string name: ""
    // Parsed content of the file: object, array, or null when absent.
    property var value: null

    readonly property bool valid: /^[a-z][a-z0-9-]*$/.test(store.name)
    readonly property string dir: valid ? Quickshell.env("HOME") + "/.local/share/materiux" : ""
    readonly property string path: valid ? dir + "/" + name + ".json" : ""

    property Process dirMake: Process {
        command: ["mkdir", "-p", store.dir]
        running: store.valid
    }
    property FileView file: FileView {
        path: store.valid ? "file://" + store.path : ""
        atomicWrites: true
        onLoaded: store.parsed()
        // Missing or unreadable file: an honest empty, never a guess.
        onLoadFailed: store.value = null
        onSaveFailed: console.warn("materiux: store " + store.name + " not written")
    }

    function parsed() {
        const t = store.file.text()
        if (t === "") { store.value = null; return }
        try {
            store.value = JSON.parse(t)
        } catch (e) {
            // A corrupt file reads as empty, but is not overwritten
            // until the app actually saves.
            store.value = null
        }
    }
    function save(v) {
        if (!store.valid) return false
        store.file.setText(JSON.stringify(v))
        return true
    }
}
