// SPDX-License-Identifier: GPL-3.0-or-later
// Reading Quickshell objects whose types qmllint cannot see (untyped
// object models, the BlueZ adapter): plain property reads, in one place.
.pragma library

// The list behind an UntypedObjectModel (or a plain list; [] for none).
function values(model) {
    if (!model) return []
    if (Array.isArray(model)) return model
    return model.values || []
}

// A property of an object, or `fallback` when there is no object.
function get(object, name, fallback) {
    return object ? object[name] : fallback
}
