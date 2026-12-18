// SPDX-License-Identifier: GPL-3.0-or-later
// The bottom-edge gesture of SHELL_UX_SPEC Revision 3.2 (§7b): one upward
// swipe, three stages (dock, deck, desktop), committed on release. The
// 2026-12-18 amendment (user request) adds a sideways swipe along the
// bottom edge that switches to the previous or next app (as on Android),
// and the side-edge back/forward gesture (SideTracker below). There is
// still no hold outcome. Pure logic, no QML types, so it can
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
    dismissDown: 20,      // px downward that dismisses an open sheet
    minSide: 56,          // px sideways along the bottom edge that switches app
    sideRatio: 2,         // |dx| must be at least this times the upward travel
    backDistance: 48,     // px inward from a side edge that commits back/forward
    backSlope: 1.2        // |along| may be at most this times the inward travel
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

// A sideways swipe along the bottom edge: +1 (finger moved left: the next
// app), -1 (moved right: the previous app, as Android), or 0.
function sideways(dx, dy, p) {
    var c = params(p);
    if (Math.abs(dx) < c.minSide || Math.abs(dx) < c.sideRatio * Math.max(0, dy)) return 0;
    return dx < 0 ? 1 : -1;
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
    var dx = x - this.x0;
    var stage = classify(dx, dy, this.height, this.p);
    this.reset();
    return { commit: stage, dismiss: stage === NONE && !!sheetOpen && dy < -this.p.dismissDown,
             switchApp: stage === NONE ? sideways(dx, dy, this.p) : 0 };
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

// The side-edge gesture: a swipe inward from the left or right edge.
// move -> { progress 0..1, armed }  (armed: a release now commits)
// end  -> { commit }
// A mostly vertical drag (scrolling near the edge) never arms.
function SideTracker(p) {
    this.p = params(p);
    this.active = false;
    this.x0 = 0;
    this.y0 = 0;
    this.armed = false;
}

SideTracker.prototype.begin = function (x, y) {
    this.active = true;
    this.x0 = x;
    this.y0 = y;
    this.armed = false;
    return true;
};

// inward: px travelled away from the edge (the caller gives the sign).
SideTracker.prototype.measure = function (inward, along) {
    var ok = inward > 0 && Math.abs(along) <= this.p.backSlope * Math.max(inward, 24);
    return { progress: ok ? Math.min(1, inward / this.p.backDistance) : 0,
             armed: ok && inward >= this.p.backDistance };
};

SideTracker.prototype.move = function (inward, along) {
    if (!this.active) return null;
    var m = this.measure(inward, along);
    this.armed = m.armed;
    return m;
};

SideTracker.prototype.end = function (inward, along) {
    if (!this.active) return null;
    var m = this.measure(inward, along);
    this.active = false;
    this.armed = false;
    return { commit: m.armed };
};

SideTracker.prototype.cancel = function () { this.active = false; this.armed = false; };

function sideTracker(p) { return new SideTracker(p); }
