// SPDX-License-Identifier: GPL-3.0-or-later
// Native applications from XDG desktop entries (Quickshell's DesktopEntries),
// as launcher items and launch contexts. Pure functions, so the session
// passes in what Quickshell provides (entries, icon lookup, home).
.pragma library

// Launcher items: { id, name, icon, source, type }. `iconPath(name)` gives
// the themed icon's URL, or "" when the theme has none (the launcher then
// draws its glyph). Hidden entries and the ids in `exclude` are left out.
// Sorted by name (case-insensitive), so the order does not follow the
// order of the asynchronous directory scan.
function toLauncher(entries, iconPath, exclude) {
    const skip = exclude || []
    const out = []
    for (let i = 0; i < entries.length; i++) {
        const e = entries[i]
        if (!e || e.noDisplay || skip.indexOf(e.id) >= 0) continue
        out.push({ id: "desktop:" + e.id, name: e.name, icon: "grid",
                   source: e.icon ? iconPath(e.icon) : "", type: "Linux" })
    }
    // QML's JavaScript ignores localeCompare's options: fold case first.
    out.sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()))
    return out
}

// What to start for an entry: its parsed command in its own scope, in
// its own working directory or else the user's home (not the shell's
// own, which is /).
function launchContext(entry, home, stamp) {
    return { command: scoped(entry.command, entry.id, stamp),
             workingDirectory: entry.workingDirectory || home }
}

// A command run in its own transient systemd scope under the user's
// manager (app-materiux-<id>-<stamp>.scope, the freedesktop naming), so
// an app outlives a restart of the shell that started it. The scope keeps
// the shell's environment and working directory. Unit names allow
// [A-Za-z0-9:_.-]; anything else in the id becomes "_".
function scoped(command, appId, stamp) {
    const id = String(appId).replace(/[^A-Za-z0-9:_.-]/g, "_").slice(0, 80) || "app"
    return ["systemd-run", "--user", "--scope", "--collect", "--quiet",
            "--unit=app-materiux-" + id + "-" + stamp, "--"].concat(command)
}
