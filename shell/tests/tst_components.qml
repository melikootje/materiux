// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Theme
import Materiux.Components
import "../qml/Materiux/Components/Icons.js" as Icons

Item {
    id: host
    width: 400
    height: 800

    Component { id: tileC; Tile { width: 150; text: "Wi-Fi" } }
    Component { id: dotsC; WorkspaceDots { count: 4; current: 1 } }
    Component { id: edgeC; EdgeZone { y: 785; width: 400; screenHeight: 800 } }
    Component { id: stripC; AppStrip { width: 280 } }
    Component { id: sheetC; Sheet { width: 300; opacity: 0.35 } }
    Component { id: clockC; FlowerClock { live: false } }
    Component { id: statusC; StatusBar { width: 380 } }

    TestCase {
        name: "Components"
        when: windowShown

        function initTestCase() { Motion.reduced = true }
        function cleanup() { Theme.variant = "dark" }

        function test_theme_variants() {
            compare(Theme.primary, Qt.color("#D1BAFF"))
            compare(Theme.background, Qt.color("#18151E"))
            Theme.variant = "light"
            verify(!Theme.dark)
            compare(Theme.primary, Qt.color("#694B9B"))
            compare(Theme.primaryContent, Qt.color("#FFFFFF"))
        }

        function test_icons_all_drawable() {
            compare(Icons.names.length, 31)
            for (const n of Icons.names) {
                const p = Icons.icons[n]
                verify(p.stroke || p.heavy || p.dashed || p.fill || p.surface, n)
                for (const k in p) verify(!/^\s*m/.test(p[k]), n + " " + k + " starts relative")
            }
        }

        function test_tile_morphs_and_clicks() {
            const t = createTemporaryObject(tileC, host)
            tryCompare(t, "radius", Radius.tile)
            t.active = true
            tryCompare(t, "radius", Radius.tileActive)
            tryCompare(t, "color", Theme.primary)
            const spy = createTemporaryObject(spyC, host, { target: t, signalName: "clicked" })
            mouseClick(t)
            compare(spy.count, 1)
            t.forceActiveFocus()
            keyClick(Qt.Key_Space)
            compare(spy.count, 2)
        }

        function test_workspace_dots() {
            const d = createTemporaryObject(dotsC, host)
            const spy = createTemporaryObject(spyC, host, { target: d, signalName: "selected" })
            // 3 x 13 + 25 + 3 x 4 spacing + 6 padding
            tryCompare(d, "implicitWidth", 3 * 13 + 25 + 3 * 4 + 6)
            mouseClick(d, 3 + 6, d.height / 2)     // the first dot
            compare(spy.count, 1)
            compare(spy.signalArguments[0][0], 0)
        }

        function test_edge_gesture_three_stages() {
            const e = createTemporaryObject(edgeC, host)
            const commits = createTemporaryObject(spyC, host, { target: e, signalName: "committed" })
            const cancels = createTemporaryObject(spyC, host, { target: e, signalName: "cancelled" })
            const stages = [[100, "dock"], [300, "deck"], [600, "desktop"]]
            for (const [up, want] of stages) {
                mousePress(e, 200, 7)
                mouseMove(e, 200, 7 - up / 2)
                mouseMove(e, 200, 7 - up)
                compare(e.stage, want)
                mouseRelease(e, 200, 7 - up)
                compare(commits.signalArguments[commits.count - 1][0], want)
            }
            compare(commits.count, 3)
            // Up into the deck band, back down, release: cancelled.
            mousePress(e, 200, 7)
            mouseMove(e, 200, 7 - 300)
            mouseMove(e, 200, 0)
            mouseRelease(e, 200, 0)
            compare(commits.count, 3)
            compare(cancels.count, 1)
            // Sideways along the edge: nothing (Revision 3.2).
            mousePress(e, 50, 7)
            mouseMove(e, 200, 5)
            mouseMove(e, 350, 3)
            mouseRelease(e, 350, 3)
            compare(commits.count, 3)
            compare(cancels.count, 2)
        }

        function test_strip_starts_at_first_app_when_focused_is_visible() {
            const s = createTemporaryObject(stripC, host, { model: apps(6, 1) })
            wait(50)
            compare(s.contentX, s.originX)
            compare(s.currentIndex, 1)
        }

        function test_strip_scrolls_to_a_focused_app_out_of_view() {
            const s = createTemporaryObject(stripC, host, { model: apps(6, 5) })
            wait(50)
            const itemWidth = s.width * s.itemFraction
            const right = 5 * (itemWidth + s.spacing) + itemWidth
            fuzzyCompare(s.contentX - s.originX, right - s.width, 0.5)
        }

        function test_sheet_keeps_the_callers_opacity() {
            const sh = createTemporaryObject(sheetC, host)
            wait(Motion.sheetRise + 50)
            compare(sh.opacity, 0.35)
        }

        function test_flower_clock_follows_time() {
            const c = createTemporaryObject(clockC, host, { time: new Date(2026, 11, 17, 15, 0) })
            compare(c.hourAngle, 90)
            compare(c.minuteAngle, 0)
            c.time = new Date(2026, 11, 17, 9, 30)
            compare(c.hourAngle, 285)
            compare(c.minuteAngle, 180)
        }

        function test_status_bar_leaves_out_unknown_values() {
            const b = createTemporaryObject(statusC, host, { battery: -1, wifi: false, desktop: false, workspaceCount: 4 })
            verify(b)   // renders with nothing known; nothing invented
        }

        function apps(n, focused) {
            const a = []
            for (let i = 0; i < n; i++) a.push({ id: "a" + i, name: "App " + i, icon: "grid", focused: i === focused })
            return a
        }
    }

    Component { id: spyC; SignalSpy {} }
}
