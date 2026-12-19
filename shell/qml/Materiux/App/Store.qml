// SPDX-License-Identifier: GPL-3.0-or-later
// An app's JSON store: $HOME/.local/share/materiux/<name>.json, read
// through a Quickshell FileView and written atomically. The directory is
// created once with a Process whose fixed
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
    property bool directoryReady: false
    property string pendingText: ""
    property bool pendingWrite: false
    property bool blockWrites: false
    signal writeFailed()

    readonly property bool valid: /^[a-z][a-z0-9-]*$/.test(store.name)
    readonly property string dir: valid ? Quickshell.env("HOME") + "/.local/share/materiux" : ""
    readonly property string path: valid ? dir + "/" + name + ".json" : ""

    property Process dirMake: Process {
        command: ["mkdir", "-p", store.dir]
        running: store.valid
        onExited: code => {
            store.directoryReady = code === 0
            if (!store.directoryReady) {
                console.warn("materiux: cannot create store directory for " + store.name)
                store.writeFailed()
            } else if (store.pendingWrite) {
                store.pendingWrite = false
                store.file.setText(store.pendingText)
            }
        }
    }
    property FileView file: FileView {
        path: store.valid ? "file://" + store.path : ""
        atomicWrites: true
        blockWrites: store.blockWrites
        onLoaded: store.parsed()
        // Missing or unreadable file: an honest empty, never a guess.
        onLoadFailed: store.value = null
        onSaveFailed: {
            console.warn("materiux: store " + store.name + " not written")
            store.writeFailed()
        }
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
        const text = JSON.stringify(v)
        if (store.directoryReady) store.file.setText(text)
        else { store.pendingText = text; store.pendingWrite = true }
        return true
    }
}
