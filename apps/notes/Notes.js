// SPDX-License-Identifier: GPL-3.0-or-later
.pragma library

function sorted(notes) {
    return notes.slice().sort((a, b) => b.updated - a.updated)
}

function upsert(notes, note) {
    const next = notes.filter(item => item.id !== note.id)
    next.push(note)
    return sorted(next)
}

function remove(notes, id) {
    return notes.filter(item => item.id !== id)
}

function preview(note) {
    const body = (note.body || "").trim().replace(/\s+/g, " ")
    return body || "No additional text"
}
