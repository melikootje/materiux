// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Theme
import Materiux.Components

Item {
    id: host
    width: 400
    height: 900

    Component { id: launcherC; Launcher { width: 360 } }
    Component { id: overviewC; WorkspaceOverview { width: 360 } }
    Component { id: panelC; SystemPanel { width: 360 } }
    Component { id: layoutsC; LayoutPicker { width: 360 } }
    Component { id: deckC; GestureDeck { width: 360; workspaceName: "Personal" } }
    Component { id: sliderC; Slider { width: 200; value: 50 } }
    Component { id: spyC; SignalSpy {} }
    Component { id: scrimC; Scrim { anchors.fill: parent } }
    Component { id: dockC; ContextualDock { x: 20; width: 360; y: 600 } }

    readonly property var apps: [
        { id: "files", name: "Files", type: "Linux" },
        { id: "signal", name: "Signal", type: "Android", android: true },
        { id: "settings", name: "Settings", type: "System" }
    ]

    TestCase {
        name: "Sheets"
        when: windowShown
        function initTestCase() { Motion.reduced = true }

        function test_launcher_filters_case_insensitively() {
            const l = createTemporaryObject(launcherC, host, { apps: host.apps })
            compare(l.results.length, 3)
            l.query = "SIG"
            compare(l.results.length, 1)
            compare(l.results[0].id, "signal")
            l.query = "  "
            compare(l.results.length, 3)
            l.query = "zzz"
            compare(l.results.length, 0)
        }

        function findInput(item) {
            if (item.cursorPosition !== undefined) return item
            for (let i = 0; i < item.children.length; i++) {
                const f = findInput(item.children[i])
                if (f) return f
            }
            return null
        }

        // A hidden search field kept the focus, so any later sheet in the
        // same window brought up the on-screen keyboard.
        function test_launcher_search_gives_up_focus_when_closed() {
            const l = createTemporaryObject(launcherC, host, { apps: host.apps })
            const input = findInput(l)
            verify(input)
            input.forceActiveFocus()
            verify(input.activeFocus)
            l.visible = false
            verify(!input.focus)
            l.visible = true
            verify(!input.activeFocus)
        }

        // A swipe or tap on the dock's own surface never reaches the scrim
        // behind it; a vertical swipe dismisses or expands, as the handle.
        function test_dock_surface_takes_swipes() {
            const scrim = createTemporaryObject(scrimC, host)
            const d = createTemporaryObject(dockC, host, { apps: [] })
            const outside = createTemporaryObject(spyC, host, { target: scrim, signalName: "dismissRequested" })
            const dismiss = createTemporaryObject(spyC, host, { target: d, signalName: "dismissRequested" })
            const deck = createTemporaryObject(spyC, host, { target: d, signalName: "deckRequested" })
            wait(20)
            const cx = d.width / 2, cy = d.height - 30    // between the two buttons
            mouseClick(d, cx, cy)
            mouseDrag(d, cx, cy, 120, 0)                  // sideways
            compare(outside.count, 0)
            compare(dismiss.count, 0)
            mouseDrag(d, cx, cy, 0, 60)
            compare(dismiss.count, 1)
            mouseDrag(d, cx, cy, 0, -60)
            compare(deck.count, 1)
            compare(outside.count, 0)
            mouseClick(scrim, 10, 10)                     // outside still dismisses
            compare(outside.count, 1)
        }

        function test_layouts_offer_only_what_the_compositor_has() {
            const p = createTemporaryObject(layoutsC, host)
            compare(p.offered.length, 1)
            compare(p.offered[0][0], "focused")
            p.available = ["focused", "split"]
            compare(p.offered.map(l => l[0]).join(), "focused,split")
            p.available = []
            compare(p.offered.length, 1)          // focused is always offered
        }

        function test_overview_selects_a_workspace() {
            const o = createTemporaryObject(overviewC, host, {
                workspaces: [{ name: "Personal", apps: [{ icon: "folder" }] }, { name: "Media", apps: [] }],
                current: 0
            })
            const spy = createTemporaryObject(spyC, host, { target: o, signalName: "workspaceSelected" })
            wait(20)
            // The second card: right column of the grid, below the header and title.
            const card = findChildByName(o, "Media")
            verify(card, "card for Media")
            mouseClick(card)
            compare(spy.count, 1)
            compare(spy.signalArguments[0][0], 1)
        }

        // Revision 3.3.1: equivalent components share one geometry.
        function test_workspace_cards_share_one_geometry() {
            const o = createTemporaryObject(overviewC, host, {
                workspaces: [{ name: "A", apps: [{ icon: "folder" }] }, { name: "B", apps: [] },
                             { name: "C", apps: [] }, { name: "D", apps: [{ icon: "chat" }, { icon: "globe" }] }],
                current: 2
            })
            wait(20)
            const cards = childrenOfType(o, "WorkspaceCard")
            compare(cards.length, 4)
            for (const c of cards) {
                compare(c.radius, Radius.workspaceCard)
                for (const k of ["topLeftRadius", "topRightRadius", "bottomLeftRadius", "bottomRightRadius"])
                    compare(c[k], Radius.workspaceCard, k)
                compare(c.width, cards[0].width)
                compare(c.height, cards[0].height)
            }
            verify(cards[2].current)
        }

        function test_deck_keeps_the_prototype_hierarchy() {
            const d = createTemporaryObject(deckC, host, { apps: [{ id: "s", name: "Signal", icon: "chat", focused: true }] })
            wait(20)
            const nav = childrenOfType(d, "PrimaryNavigationButton")
            compare(nav.map(b => b.text).join(), "Desktop,Workspaces")
            compare(nav[0].width, nav[1].width)
            compare(nav[0].height, nav[1].height)
            compare(nav[0].radius, Radius.navButton)
            compare(nav[1].radius, Radius.navButton)
            const icons = childrenOfType(d, "AppIcon")
            compare(icons.map(i => i.name).join(), "Signal")      // never Desktop or Workspaces
            verify(nav[0].height > icons[0].height / 2 && nav[0].width > 2 * Space.appIcon)
            const strip = childrenOfType(d, "AppStrip")[0]
            verify(strip.mapToItem(d, 0, 0).y > nav[0].mapToItem(d, 0, 0).y + nav[0].height)
            compare(childrenOfType(d, "SecondaryActionButton").filter(b => b.visible).map(b => b.text).join(), "Controls,Layouts")
            d.layoutsAvailable = false
            compare(childrenOfType(d, "SecondaryActionButton").filter(b => b.visible).length, 1)
        }

        function test_system_panel_hides_unavailable_controls() {
            const p = createTemporaryObject(panelC, host)
            const tiles = childrenOfType(p, "Tile")
            // Wi-Fi, Bluetooth, Quiet are undefined: only Appearance shows.
            compare(tiles.filter(t => t.visible).map(t => t.text).join(), "Appearance")
            p.wifi = false
            compare(childrenOfType(p, "Tile").filter(t => t.visible).length, 2)
            compare(childrenOfType(p, "Slider").filter(s => s.visible && s.width > 0).length, 0)
        }

        function test_slider_keys_and_bounds() {
            const s = createTemporaryObject(sliderC, host)
            const spy = createTemporaryObject(spyC, host, { target: s, signalName: "moved" })
            s.forceActiveFocus()
            keyClick(Qt.Key_Right)
            compare(s.value, 55)
            keyClick(Qt.Key_Left)
            keyClick(Qt.Key_Left)
            compare(s.value, 45)
            s.value = 98
            keyClick(Qt.Key_Right)
            compare(s.value, 100)
            keyClick(Qt.Key_Right)
            compare(s.value, 100)
            compare(spy.count, 4)                 // no signal when already at the end
            mouseClick(s, 8, s.height / 2)
            compare(s.value, 0)
        }

        // helpers: walk the item tree
        function walk(item, out) {
            for (const c of item.children) { out.push(c); walk(c, out) }
            return out
        }
        function childrenOfType(item, typeName) {
            return walk(item, []).filter(c => String(c).indexOf(typeName + "_") === 0 || String(c).indexOf(typeName + "(") === 0)
        }
        function findChildByName(item, name) {
            return walk(item, []).find(c => c.Accessible && String(c.Accessible.name).indexOf(", " + name + ",") >= 0)
        }
    }
}
