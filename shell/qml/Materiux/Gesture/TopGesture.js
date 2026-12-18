// SPDX-License-Identifier: GPL-3.0-or-later
// The top pull (SHELL_UX_SPEC §7d, owner amendment 2026-12-18): a drag
// down from the status area first reveals notifications and, pulled
// further, the quick settings. As at the bottom edge, the stage under the
// finger is previewed and only a release commits it. Distances are
// fractions of the screen height so they hold on any panel.
.pragma library

var defaults = { notifications: 0.06, controls: 0.32 }

// "", "notifications" or "controls" for a pull of `distance` px.
function stage(distance, screenHeight, params) {
    const p = params || defaults
    if (!(screenHeight > 0) || !(distance > 0)) return ""
    if (distance >= screenHeight * p.controls) return "controls"
    if (distance >= screenHeight * p.notifications) return "notifications"
    return ""
}

// What a release commits. Pulling again while the shade is open never
// takes it back down a stage: a short pull on an open shade keeps it.
function release(distance, screenHeight, current, params) {
    const s = stage(distance, screenHeight, params)
    if (current === "controls") return "controls"
    if (current === "notifications") return s === "controls" ? "controls" : "notifications"
    return s
}
