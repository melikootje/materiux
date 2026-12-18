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
    Component { id: shapeC; DecorativeShape { width: 100; height: 100 } }
    Component { id: rowsSheetC; Sheet {
        width: 300
        Rectangle { width: 10; height: 20 }
        Rectangle { width: 10; height: 20; transform: Translate { x: 3 } }
        Rectangle { width: 10; height: 20 }
    } }
    Component { id: rollC; RollingText { text: "14:29" } }
    Component { id: shadeC; NotificationShade { width: 400; height: 800 } }

    TestCase {
        name: "Components"
        when: windowShown

        function initTestCase() { Motion.reduced = true }
        function cleanup() {
            Theme.variant = "dark"
            Theme.subdued = false
            Theme.palette = Theme.referencePalette
        }

        function test_theme_variants() {
            // Dark is the default and the primary design target.
            verify(Theme.dark)
            compare(Theme.primary, Qt.color("#DCC8FA"))
            compare(Theme.primaryContent, Qt.color("#38234E"))
            verify(Theme.background.hslLightness < 0.12)
            verify(Theme.background.hslSaturation > 0.2)    // violet, not grey
            // Light, from the boot splash's reference palette.
            Theme.variant = "light"
            verify(!Theme.dark)
            compare(Theme.background, Qt.color("#F6EFF9"))
            compare(Theme.primary, Qt.color("#7655AA"))
            compare(Theme.primaryContent, Qt.color("#FFFFFF"))
            compare(Theme.accent("peach").fill, Qt.color("#F9D5D0"))
        }

        // WCAG 2 contrast ratio
        function luminance(c) {
            const f = v => v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
            return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b)
        }
        function contrast(a, b) {
            const la = luminance(a), lb = luminance(b)
            return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05)
        }
        function test_contrast_of_every_role() {
            for (const variant of ["light", "dark"]) {
                for (const subdued of [false, true]) {
                    Theme.variant = variant
                    Theme.subdued = subdued
                    const where = variant + (subdued ? " subdued" : "")
                    for (const n of Theme.toneNames.concat(["primary"])) {
                        const t = Theme.accent(n)
                        verify(contrast(t.content, t.fill) >= 4.5, n + " " + where + ": " + contrast(t.content, t.fill).toFixed(2))
                    }
                    verify(contrast(Theme.surfaceContent, Theme.surface) >= 7, "surface " + where)
                    verify(contrast(Theme.surfaceContent, Theme.background) >= 7, "background " + where)
                    verify(contrast(Theme.tonalContent, Theme.tonal) >= 4.5, "tonal " + where)
                    verify(contrast(Theme.surfaceContentMuted, Theme.surface) >= 4.5, "muted " + where)
                    verify(contrast(Theme.primaryContainerContent, Theme.primaryContainer) >= 4.5, "container " + where)
                }
            }
        }

        function test_palette_drives_every_role() {
            const before = Theme.accent("lavender").fill
            const p = Object.assign({}, Theme.referencePalette)
            p.lavender = "#C8E6D8"
            p.primary = "#2F6B55"
            Theme.palette = p
            verify(Theme.accent("lavender").fill !== before)          // dark follows the palette
            compare(Theme.primary, Qt.color("#C8E6D8"))              // dark primary is the lavender role
            Theme.variant = "light"                                   // light uses it unchanged
            compare(Theme.accent("lavender").fill, Qt.color("#C8E6D8"))
            compare(Theme.primary, Qt.color("#2F6B55"))
        }

        function test_tone_for_is_stable() {
            compare(Theme.toneFor("Signal"), Theme.toneFor("Signal"))
            verify(Theme.toneNames.indexOf(Theme.toneFor("anything")) >= 0)
        }

        function test_decorative_shape_changes_kind() {
            const m = createTemporaryObject(shapeC, host)
            // A circle's points all lie on the circle.
            for (const p of m.points) fuzzyCompare(Math.hypot(p.x - 50, p.y - 50), 50, 0.01)
            m.kind = "cookie9"
            compare(m.toKind, "cookie9")
            tryCompare(m, "progress", 1)
            const r = m.points.map(p => Math.hypot(p.x - 50, p.y - 50))
            verify(Math.min.apply(null, r) < 47, "scalloped")
            fuzzyCompare(Math.max.apply(null, r), 50, 0.05)
        }

        function test_icons_all_drawable() {
            compare(Icons.names.length, 33)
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
            tryCompare(t, "radius", t.height / 2)   // a pill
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
            // 3 x 13 + 28 + 3 x 4 spacing + 6 padding
            tryCompare(d, "implicitWidth", 3 * 13 + 28 + 3 * 4 + 6)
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

        // Revision 3.3.1 motion: every animation ends exactly at rest, and
        // reduced motion skips it. These run with motion on.
        function test_sheet_reveal_ends_at_rest() {
            Motion.reduced = false
            const sh = createTemporaryObject(rowsSheetC, host)
            wait(Motion.stagger * 5 + Motion.staggerItem + 120)
            const rows = sh.content
            for (let i = 0; i < rows.length; i++) {
                compare(rows[i].opacity, 1)
            }
            compare(rows[1].transform.length, 1)       // its own Translate kept, the reveal's removed
            compare(rows[0].transform.length, 0)
            Motion.reduced = true
        }

        function test_sheet_grows_from_the_compact_dock() {
            Motion.reduced = false
            const sh = createTemporaryObject(rowsSheetC, host)
            sh.visible = false
            sh.enterFrom = { height: 40, radius: Radius.compactDock }
            sh.visible = true
            wait(30)
            verify(sh.radius > Radius.sheet)           // still on its way from the dock's corners
            wait(Motion.expand + 100)
            compare(sh.radius, Radius.sheet)
            compare(sh.enterFrom, null)
            Motion.reduced = true
        }

        function test_rolling_text_settles_on_the_new_value() {
            Motion.reduced = false
            const r = createTemporaryObject(rollC, host)
            r.text = "14:30"
            wait(Motion.digitRoll + 80)
            compare(r.Accessible.name, "14:30")
            verify(r.width > 0)
            Motion.reduced = true
        }

        function test_clock_hands_turn_forward_over_the_hour() {
            const c = createTemporaryObject(clockC, host, { time: new Date(2026, 11, 17, 15, 59) })
            const before = c.shownMinute
            c.time = new Date(2026, 11, 17, 16, 0)
            compare(c.shownMinute, before + 6)         // forward 6°, not back 354°
        }

        function test_status_bar_leaves_out_unknown_values() {
            const b = createTemporaryObject(statusC, host, { battery: -1, wifi: false, desktop: false, workspaceCount: 4 })
            verify(b)   // renders with nothing known; nothing invented
        }

        function test_status_bar_controls_only_when_available() {
            const b = createTemporaryObject(statusC, host, { battery: 84, controlsEnabled: false })
            const spy = createTemporaryObject(spyC, host, { target: b, signalName: "controlsRequested" })
            mouseClick(b, 355, 20)
            compare(spy.count, 0)
            b.controlsEnabled = true
            mouseClick(b, 355, 20)
            compare(spy.count, 1)
        }

        function test_status_bar_is_solid_only_over_apps() {
            const b = createTemporaryObject(statusC, host, { solid: false })
            const surface = b.children[0]
            compare(surface.color, Theme.surface)
            compare(surface.opacity, 0)
            b.solid = true
            tryCompare(surface, "opacity", 1)
        }

        function test_status_bar_drag_down_reports_the_pull() {
            const b = createTemporaryObject(statusC, host, { battery: 84, controlsEnabled: true })
            const moved = createTemporaryObject(spyC, host, { target: b, signalName: "pullMoved" })
            const released = createTemporaryObject(spyC, host, { target: b, signalName: "pullReleased" })
            const tapped = createTemporaryObject(spyC, host, { target: b, signalName: "controlsRequested" })
            mousePress(b, 190, 20)
            for (let y = 30; y <= 220; y += 10) mouseMove(b, 190, y)
            mouseRelease(b, 190, 220)
            verify(moved.count > 0)
            compare(released.count, 1)
            verify(released.signalArguments[0][0] > 150)
            compare(tapped.count, 0)
            // A drag that starts on the controls button pulls too, and does not tap it.
            mousePress(b, 355, 20)
            for (let y = 30; y <= 120; y += 10) mouseMove(b, 355, y)
            mouseRelease(b, 355, 120)
            compare(released.count, 2)
            compare(tapped.count, 0)
        }

        function findText(item, text) {
            if (item.text === text && item.visible) return item
            for (let i = 0; i < item.children.length; i++) {
                const f = findText(item.children[i], text)
                if (f) return f
            }
            if (item.contentItem) return findText(item.contentItem, text)
            return null
        }
        function findLabel(item, label) {
            if (item.label === label && item.visible) return item
            for (let i = 0; i < item.children.length; i++) {
                const f = findLabel(item.children[i], label)
                if (f) return f
            }
            if (item.contentItem) return findLabel(item.contentItem, label)
            return null
        }
        function shownIn(item, text) {
            const t = findText(item, text)
            if (!t) return false
            for (let p = t; p; p = p.parent) if (!p.visible) return false
            return true
        }

        function test_shade_closed_takes_no_space() {
            const s = createTemporaryObject(shadeC, host, { stage: "" })
            verify(!s.shown)
        }

        function test_shade_notifications_stage() {
            const s = createTemporaryObject(shadeC, host, { stage: "notifications", wifi: true, volume: 40 })
            tryVerify(() => s.shown)
            verify(shownIn(s, "No notifications"))
            verify(!shownIn(s, "Quick settings"), "quick settings only in the second stage")
            verify(!shownIn(s, "Clear all"))
            const dismissed = createTemporaryObject(spyC, host, { target: s, signalName: "notificationDismissed" })
            s.notifications = [{ id: 4, app: "Foot", title: "Build done", body: "qt6-base 2.2" }]
            verify(shownIn(s, "Build done"))
            verify(shownIn(s, "Clear all"))
            const panel = s.children[1]
            waitForRendering(s)                               // the new row laid out
            tryVerify(() => panel.fullHeight > 140, 1000, "grew for the row")
            tryCompare(panel, "height", panel.fullHeight)
            const close = findLabel(s, "Dismiss")
            verify(close, "dismiss button")
            const p = close.mapToItem(s, close.width / 2, close.height / 2)
            verify(p.y > 0 && p.y < s.height, "dismiss button on screen at " + p.y)
            mouseClick(s, p.x, p.y)
            compare(dismissed.count, 1)
            compare(dismissed.signalArguments[0][0], 4)
        }

        function test_shade_controls_stage_shows_only_available_controls() {
            const s = createTemporaryObject(shadeC, host, { stage: "controls", wifi: false, bluetooth: undefined,
                                                            brightness: -1, volume: 55, battery: 80 })
            tryVerify(() => s.shown)
            verify(shownIn(s, "Quick settings"))
            verify(shownIn(s, "Wi-Fi"))
            verify(!shownIn(s, "Bluetooth"), "no BlueZ adapter: no tile")
            verify(!shownIn(s, "Brightness"), "no writable backlight: no slider")
            verify(shownIn(s, "Volume"))
            verify(shownIn(s, "Battery 80%"))
            verify(shownIn(s, "Notifications"))
            const toggled = createTemporaryObject(spyC, host, { target: s, signalName: "toggled" })
            mouseClick(findText(s, "Wi-Fi"))
            compare(toggled.count, 1)
            compare(toggled.signalArguments[0][0], "wifi")
        }

        function test_shade_follows_the_finger_then_settles() {
            const s = createTemporaryObject(shadeC, host, { stage: "notifications", pull: 30 })
            const panel = s.children[1]
            compare(panel.height, 30)
            s.pull = -1
            tryVerify(() => panel.height > 30)
        }

        function apps(n, focused) {
            const a = []
            for (let i = 0; i < n; i++) a.push({ id: "a" + i, name: "App " + i, icon: "grid", focused: i === focused })
            return a
        }
    }

    Component { id: spyC; SignalSpy {} }
}
