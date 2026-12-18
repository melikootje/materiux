// SPDX-License-Identifier: GPL-3.0-or-later
// Corner sizes, Visual Revision 3.3.1 (docs/VISUAL_DESIGN.md §3). Every
// component family has one default corner and, where it has states, one
// state corner, the same for every instance. Shape never depends on an
// item's index, position, name or colour. `full` is clamped by Rectangle
// to a pill or circle.
pragma Singleton
import QtQuick

QtObject {
    // Material 3 Expressive corner scale
    readonly property real xs: 4
    readonly property real s: 8
    readonly property real m: 12
    readonly property real l: 16
    readonly property real lIncreased: 20
    readonly property real xl: 28
    readonly property real xlIncreased: 32
    readonly property real xxl: 48
    readonly property real full: 1000

    // Component families: default, then state corners
    readonly property real sheet: xlIncreased                 // sheets (Gesture Deck, launcher, overview, controls)
    readonly property real compactDock: xxl                   // the compact contextual dock
    readonly property real navButton: 24                      // PrimaryNavigationButton
    readonly property real navButtonPressed: l
    readonly property real secondaryAction: full              // SecondaryActionButton, a capsule
    readonly property real secondaryActionPressed: m
    readonly property real search: full                       // SearchField, a capsule
    readonly property real appIcon: l                         // ApplicationIcon container (50 px)
    readonly property real appIconFocused: full               // focused app: the container becomes a circle
    readonly property real appIconPressed: s
    readonly property real tile: lIncreased                   // toggle and choice tiles
    readonly property real tileActive: full                   // on: a pill
    readonly property real tilePressed: s
    readonly property real workspaceCard: xl                  // WorkspaceCard, every workspace alike
    readonly property real windowCard: xl
    readonly property real block: xl                          // desktop widgets (ExpressiveWidget)
    readonly property real blockTight: m                      // a widget's corner that meets its neighbour
    readonly property real dock: full
    readonly property real dockButton: l
    readonly property real thumbnail: m
}
