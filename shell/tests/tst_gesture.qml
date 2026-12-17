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
        // Sideways along the edge does nothing, in either direction (spec §7b).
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
}
