// SPDX-License-Identifier: GPL-3.0-or-later
// The bottom-edge gesture of SHELL_UX_SPEC Revision 3.2 (§7b): one upward
// swipe, three stages (dock, deck, desktop), committed on release.
// No horizontal and no hold outcomes. Pure logic, no QML types, so it can
// run in the shell (a layer-shell edge strip) or be mirrored by a
// compositor-side recogniser, and be tested on its own.
//
// Thresholds are the prototype's and illustrative only: production values
// come from measurement on the phone (spec §7).
.pragma library

var NONE = "";
var DOCK = "dock";
var DECK = "deck";
var DESKTOP = "desktop";

var defaults = {
    minUp: 24,            // px of upward travel before anything is offered
    perpRatio: 0.8,       // dy must be at least this times |dx|
    deckFraction: 0.25,   // of the screen height
    desktopFraction: 0.65,
    dismissDown: 20       // px downward that dismisses an open sheet
};

function params(p) {
    var r = {};
    for (var k in defaults) r[k] = (p && p[k] !== undefined) ? p[k] : defaults[k];
    return r;
}

// dx: rightward, dy: upward travel since touch-down, height: screen height.
function classify(dx, dy, height, p) {
    var c = params(p);
    if (dy < c.minUp || dy < Math.abs(dx) * c.perpRatio) return NONE;
    if (dy > height * c.desktopFraction) return DESKTOP;
    if (dy > height * c.deckFraction) return DECK;
    return DOCK;
}

// One touch sequence at a time; only the primary pointer starts one.
// begin/move/end/cancel return what the caller should show or do:
//   move -> { stage }           the stage a release would commit (preview it)
//   end  -> { commit, dismiss } commit: a stage or NONE; dismiss: close an open sheet
function Tracker(height, p) {
    this.height = height;
    this.p = params(p);
    this.active = false;
    this.id = -1;
    this.x0 = 0;
    this.y0 = 0;
    this.stage = NONE;
}

Tracker.prototype.begin = function (id, x, y, isPrimary) {
    if (this.active || isPrimary === false) return false;
    this.active = true;
    this.id = id;
    this.x0 = x;
    this.y0 = y;
    this.stage = NONE;
    return true;
};

Tracker.prototype.move = function (id, x, y) {
    if (!this.active || id !== this.id) return null;
    this.stage = classify(x - this.x0, this.y0 - y, this.height, this.p);
    return { stage: this.stage };
};

Tracker.prototype.end = function (id, x, y, sheetOpen) {
    if (!this.active || id !== this.id) return null;
    var dy = this.y0 - y;
    var stage = classify(x - this.x0, dy, this.height, this.p);
    this.reset();
    return { commit: stage, dismiss: stage === NONE && !!sheetOpen && dy < -this.p.dismissDown };
};

Tracker.prototype.cancel = function () {
    var was = this.active;
    this.reset();
    return was;
};

Tracker.prototype.reset = function () {
    this.active = false;
    this.id = -1;
    this.stage = NONE;
};

function tracker(height, p) { return new Tracker(height, p); }
