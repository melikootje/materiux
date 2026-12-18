// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Services

TestCase {
    name: "DesktopApps"

    function icons(name) { return name === "foot" ? "image://icon/foot" : "" }

    function test_launcher_items() {
        const entries = [
            { id: "org.codeberg.dnkl.foot", name: "Foot", icon: "foot" },
            { id: "Waydroid", name: "Waydroid", icon: "waydroid" },
            { id: "hidden", name: "Hidden", icon: "foot", noDisplay: true },
            { id: "plain", name: "Plain", icon: "" },
            { id: "missing", name: "Missing", icon: "no-such-icon" }
        ]
        const items = DesktopApps.toLauncher(entries, icons, ["Waydroid"])
        compare(items.map(i => i.name).join(), "Foot,Missing,Plain")
        compare(items[0].id, "desktop:org.codeberg.dnkl.foot")
        compare(items[0].source, "image://icon/foot")
        compare(items[0].type, "Linux")
        compare(items[2].source, "")       // no icon name: the glyph
        compare(items[1].source, "")       // not in the theme: the glyph
        compare(items[1].icon, "grid")
    }

    function test_order_is_by_name_whatever_the_scan_order() {
        const a = [{ id: "z", name: "zeta" }, { id: "b", name: "Beta" }, { id: "a", name: "alpha" }]
        const names = DesktopApps.toLauncher(a, icons).map(i => i.name).join()
        compare(names, "alpha,Beta,zeta")
        compare(DesktopApps.toLauncher(a.slice().reverse(), icons).map(i => i.name).join(), names)
    }

    function test_launch_starts_in_home_unless_the_entry_says_otherwise() {
        const cmd = ["foot"]
        let c = DesktopApps.launchContext({ command: cmd, workingDirectory: "" }, "/home/u")
        compare(c.workingDirectory, "/home/u")
        compare(c.command, cmd)
        c = DesktopApps.launchContext({ command: cmd, workingDirectory: "/srv" }, "/home/u")
        compare(c.workingDirectory, "/srv")
    }
}
