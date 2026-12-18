// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest
import Materiux.Gesture

TestCase {
    name: "EdgeGesture"
    readonly property real h: 800

    function test_classify_bands() {
        compare(EdgeGesture.classify(0, 0, h), "")
        compare(EdgeGesture.classify(0, 23, h), "")
        compare(EdgeGesture.classify(0, 24, h), "dock")
        compare(EdgeGesture.classify(0, 200, h), "dock")        // 25 % is 200: not above
        compare(EdgeGesture.classify(0, 201, h), "deck")
        compare(EdgeGesture.classify(0, 520, h), "deck")        // 65 % is 520
        compare(EdgeGesture.classify(0, 521, h), "desktop")
    }

    function test_no_horizontal_outcome() {
        // Sideways along the edge offers no stage (spec §7b); since the
        // 2026-12-18 amendment it switches app on release instead.
        compare(EdgeGesture.classify(300, 10, h), "")
        compare(EdgeGesture.classify(-300, 10, h), "")
        compare(EdgeGesture.classify(200, 100, h), "")          // too sideways: 100 < 0.8 * 200
        compare(EdgeGesture.classify(100, 100, h), "dock")
    }

    function test_downward_is_nothing() {
        compare(EdgeGesture.classify(0, -100, h), "")
    }

    function test_release_commits_last_stage() {
        var t = EdgeGesture.tracker(h)
        verify(t.begin(1, 100, 790, true))
        compare(t.move(1, 100, 700).stage, "dock")
        compare(t.move(1, 100, 500).stage, "deck")
        compare(t.move(1, 100, 200).stage, "desktop")
        var r = t.end(1, 100, 200, false)
        compare(r.commit, "desktop")
        compare(r.dismiss, false)
        verify(!t.active)
    }

    function test_nothing_commits_before_release() {
        var t = EdgeGesture.tracker(h)
        t.begin(1, 0, 790, true)
        t.move(1, 0, 200)
        verify(t.active)                      // previewing desktop, nothing executed
    }

    function test_cancel_by_sliding_back() {
        var t = EdgeGesture.tracker(h)
        t.begin(1, 0, 790, true)
        compare(t.move(1, 0, 500).stage, "deck")
        compare(t.move(1, 0, 780).stage, "")
        compare(t.end(1, 0, 780, false).commit, "")
    }

    function test_cancelled_sequence() {
        var t = EdgeGesture.tracker(h)
        t.begin(1, 0, 790, true)
        t.move(1, 0, 500)
        verify(t.cancel())
        verify(!t.active)
        compare(t.end(1, 0, 500, false), null)
    }

    function test_dismiss_open_sheet_by_moving_down() {
        var t = EdgeGesture.tracker(h)
        t.begin(1, 0, 780, true)
        var r = t.end(1, 0, 805, true)
        compare(r.commit, "")
        compare(r.dismiss, true)
        t.begin(1, 0, 780, true)
        compare(t.end(1, 0, 805, false).dismiss, false)   // nothing open
    }

    function test_one_sequence_primary_only() {
        var t = EdgeGesture.tracker(h)
        verify(!t.begin(2, 0, 790, false))
        verify(t.begin(1, 0, 790, true))
        verify(!t.begin(3, 0, 790, true))
        compare(t.move(3, 0, 100), null)
        compare(t.end(3, 0, 100, false), null)
        compare(t.move(1, 0, 700).stage, "dock")
    }

    function test_parameters_override() {
        compare(EdgeGesture.classify(0, 30, h, { minUp: 40 }), "")
        compare(EdgeGesture.classify(0, 300, h, { deckFraction: 0.5 }), "dock")
    }

    // 2026-12-18 amendment: sideways along the bottom edge switches app.
    function test_sideways_switches_app_on_release() {
        const t = EdgeGesture.tracker(h)
        t.begin(0, 300, 790, true)
        compare(t.move(0, 200, 788).stage, "")
        const r = t.end(0, 200, 788, false)
        compare(r.commit, "")
        compare(r.switchApp, 1)                                  // moved left: next app
        t.begin(0, 100, 790, true)
        compare(t.end(0, 200, 790, false).switchApp, -1)         // moved right: previous
        t.begin(0, 100, 790, true)
        compare(t.end(0, 140, 790, false).switchApp, 0)          // too short
        t.begin(0, 100, 790, true)
        compare(t.end(0, 300, 640, false).switchApp, 0)          // too much upward travel (150 > 200 / 2)
        t.begin(0, 100, 790, true)
        const up = t.end(0, 110, 500, false)
        compare(up.commit, "deck")                              // upward still wins
        compare(up.switchApp, 0)
    }

    function test_side_edge_back() {
        const t = EdgeGesture.sideTracker()
        t.begin(2, 400)
        compare(t.move(30, 5).armed, false)
        fuzzyCompare(t.move(24, 5).progress, 0.5, 0.001)
        compare(t.move(70, 10).armed, true)
        compare(t.end(70, 10).commit, true)
        t.begin(2, 400)
        compare(t.end(40, 0).commit, false)                      // not far enough
        t.begin(2, 400)
        compare(t.move(70, 200).armed, false)                    // a vertical drag never arms
        compare(t.end(70, 200).commit, false)
        t.begin(2, 400)
        compare(t.end(-20, 0).commit, false)                     // outward
    }

    function test_top_pull_stages() {
        compare(TopGesture.stage(0, h), "")
        compare(TopGesture.stage(40, h), "")            // under 6 % of 800 = 48
        compare(TopGesture.stage(48, h), "notifications")
        compare(TopGesture.stage(255, h), "notifications")
        compare(TopGesture.stage(256, h), "controls")   // 32 % of 800
        compare(TopGesture.stage(-30, h), "")
        compare(TopGesture.stage(100, 0), "")
    }

    function test_top_release_commits_and_never_goes_back_a_stage() {
        compare(TopGesture.release(20, h, ""), "")
        compare(TopGesture.release(100, h, ""), "notifications")
        compare(TopGesture.release(400, h, ""), "controls")
        compare(TopGesture.release(10, h, "notifications"), "notifications")
        compare(TopGesture.release(400, h, "notifications"), "controls")
        compare(TopGesture.release(10, h, "controls"), "controls")
    }
}
