# Materiux visual design, Revision 3.3.1

Status: 2026-12-18. Revision 3.3 restored a flat, colourful, organic look.
Revision 3.3.1 corrects how it was applied: component geometry is now
consistent within each family, and the Gesture Deck's established
hierarchy is back (§3, §5, §8). These revisions cover visual styling only. Navigation,
gestures and behaviour are unchanged from [SHELL_UX_SPEC](SHELL_UX_SPEC.md)
Revision 3.2, which stays authoritative for them. Revision 3.3 corrects the
shell's look towards flat Material 3 Expressive.

Reference order, from the owner's correction:

1. The boot splash and branding (`packages/materiux-plymouth-theme`).
2. The original interactive prototype
   ([design/prototype](../design/prototype/materiux-prototype.html)), for
   component placement, relative sizing and visual hierarchy.
3. UX Revision 3.2, for navigation and behaviour.
4. Revision 3.3, for flat colour, organic styling and no simulated depth.
5. Revision 3.3.1, for consistent component geometry and shape meaning.

**Dark is the default and the primary design target.** Light is the
variant, and both are flat and expressive. An optional subdued theme
quietens the accent blocks.

## 1. The drift this corrects

All of the following were seen in renders of the QML before this
revision ([before-dark](evidence/visual-rev3.3/before-dark.png),
[before-light](evidence/visual-rev3.3/before-light.png)) and in its code:

- **Stacked grey-purple levels.** Background `#18151E`, then surface,
  then a raised level, nested as sheet, then tile, then icon container.
  The spec names this nesting as drift.
- **Outlines as structure.** Sheets, the dock and the stage chip had 1 px
  borders. Workspace cards and the focused app had primary outlines.
- **Gradients.** The wallpaper had two radial glows, the album art a
  three-stop gradient, and workspace previews a diagonal one.
- **One colour.** Every widget sat on the same surface and every icon was
  lavender, so nothing was told apart by colour.
- **Uniform shape.** Every radius was between 16 and 29 px: rounded cards
  everywhere, with no pills, circles, organic shapes or asymmetry.
- **Small, timid type.** The clock was 45 px. Labels were tracked capitals,
  the generic dashboard look.
- **Unrelated to the splash.** The splash is a lavender canvas with violet,
  pink and peach organic shapes; the shell was a near-black dashboard.

## 2. Colour

All roles live in `Theme.qml` and are derived from one `palette`, so a
user palette or a wallpaper-derived seed is a change of `palette` only.
The reference palette comes from the splash: canvas `#F6EFF9`, lavender
`#DCC8FA`, primary `#7655AA`, ink `#38234E`, pink `#F3AFC5`, peach
`#F9D5D0`, periwinkle `#D7E2FA`, sage `#CBDDBF`. Colours sampled
from the splash image itself (canvas `#F6E5FA`, blobs `#A988F0`,
`#8F62CC`, `#F6B8D8`) agree with it.

There is exactly **one surface level**. On it there are only flat tonal
blocks and coloured shapes. No role exists for shadows, outlines,
gradients or glass.

| Role | Dark (default) | Light | Dark subdued | Light subdued |
| --- | --- | --- | --- | --- |
| `background` | `#14101B` | `#F6EFF9` | `#14101B` | `#F6EFF9` |
| `surface` | `#1F1929` | `#FCF9FD` | `#1F1929` | `#FCF9FD` |
| `tonal` | `#33214F` | `#E6D9FA` | `#33214F` | `#E6D9FA` |
| `surfaceContent` | `#EBE4F6` | `#38234E` | `#EBE4F6` | `#38234E` |
| `surfaceContentMuted` | `#BFB2D1` | `#665874` | `#BFB2D1` | `#665874` |
| `primary` | `#DCC8FA` | `#7655AA` | `#DCC8FA` | `#7655AA` |
| `primaryContent` | `#38234E` | `#FFFFFF` | `#38234E` | `#FFFFFF` |
| `primaryContainer` | `#52416C` | `#DCC8FA` | `#52416C` | `#DCC8FA` |
| `lavender` | `#C39FF9` | `#DCC8FA` | `#392654` | `#E3DAF1` |
| `lavenderContent` | `#241141` | `#2B164B` | `#DCCCF5` | `#321759` |
| `pink` | `#F4A4BE` | `#F3AFC5` | `#522936` | `#F0DBE2` |
| `pinkContent` | `#3E1421` | `#481928` | `#F2CEDA` | `#551B2E` |
| `peach` | `#F5ADA3` | `#F9D5D0` | `#532D28` | `#F0DDDB` |
| `peachContent` | `#3F1813` | `#491E18` | `#F3D2CD` | `#56211A` |
| `periwinkle` | `#A2BDF6` | `#D7E2FA` | `#283553` | `#DBE1F0` |
| `periwinkleContent` | `#13213F` | `#182749` | `#CDD9F3` | `#1A2D57` |
| `sage` | `#C9DCBC` | `#CBDDBF` | `#3C4635` | `#E5EAE1` |
| `sageContent` | `#273220` | `#2F3A27` | `#DFE8D9` | `#36442C` |

- **Accent families.** Each block, card or app shape takes one family:
  `lavender`, `pink`, `peach`, `periwinkle`, `sage` or `primary`.
  Each family has a fill and a content colour (`Theme.accent(name)`).
  Apps without their own colour get a stable family from their name
  (`Theme.toneFor`), so running apps differ by colour.
- **Dark mode.** The canvas is a deep violet (from the primary's hue),
  not grey. Widgets stay colourful, as the spec allows.
- **Scrim.** A flat tone (ink at 36 % in light, black at 55 % in dark),
  never blur. Nothing needs SceneFX.
- **Contrast.** `tst_components` checks WCAG contrast in all four
  variants. Every family's content on its fill, and the tonal level, is
  at least 4.5:1. Text on the surface and background is at least 7:1.
- **Focus.** The keyboard focus ring (`Theme.focus`) is the one outline
  kept. It is an accessibility indicator shown only with keyboard focus.

## 3. Shape

Shape variation must be deliberate and carry meaning. Each component
family has one default geometry, padding and type. Where the family has
states, each state has one geometry too. Equivalent instances never
differ: shape never depends on an item's index, position, name or colour.
Colour may differ between instances (each app, each workspace), shape
may not.

All corner values live in `Radius.qml` (the Material 3 Expressive scale,
plus one token per family and state). Sizes live in `Space.qml`.

| Family (QML) | Default | States | Used for |
| --- | --- | --- | --- |
| `PrimaryNavigationButton` | Rounded rectangle, 24 px corners, 64 px tall, icon and title-size label | Pressed: 16 px corners | Desktop and Workspaces in the Gesture Deck (equal widths), Return to desktop |
| `SecondaryActionButton` | Capsule, 48 px tall, icon and label | Pressed: 12 px corners | Controls, Layouts |
| `SearchField` | Full-width capsule, 52 px tall | — | Gesture Deck, launcher |
| `AppIcon` (ApplicationIcon) | Rounded square, 50 px with 16 px corners (40 px compact), label, running dot | Focused: becomes a circle and its dot a pill. Pressed: 8 px corners | Gesture Deck strip, launcher, overview, contextual dock (compact, no label) |
| `WorkspaceCard` | Rounded rectangle, 28 px corners, number, name, preview, app indicators | Current: primary colour and a check; shape unchanged | Workspace overview |
| `Tile` (toggle and choice) | Rounded square, 20 px corners | On: pill in primary. Pressed: 8 px | Quick settings, layouts |
| `RoundButton` | Circle, icon only | State (playing): rounded square. Pressed: squeezed | Contextual dock's Desktop and deck buttons, play/pause |
| Dock button | Rounded square, 16 px; the launcher filled, the others icon only | Pressed: tonal fill | Desktop dock |
| `Sheet` | 32 px corners (compact contextual dock: 48 px) | — | Every sheet |
| `Block` (ExpressiveWidget) | Large corners, 28–48 px, with a small corner where it meets its neighbour | — | Desktop widgets, which may differ by function |
| `DecorativeShape` | Organic polar shapes: circle, squircle, cookies, clover, flower, sunny, burst | `kind` changes morph | Non-interactive only: floral clock, album ornament, today in the week |

`DecorativeShape` is never the shape of an interactive control.

**Shape morphing** is used only for real state changes:
- a toggle switching on
- a press and release
- the focused app
- the playing state
- the move from the compact dock to the expanded deck

Each family morphs the same way for every instance. Morphs use a 320 ms
spring and are turned off with reduced motion.

**Expressiveness** comes from:
- the floral clock
- the widgets' different proportions and the dashboard's asymmetric
  composition
- large type
- pastel tonal colour
- the organic wallpaper
- fluid transitions

It does not come from equivalent buttons or cards having different
silhouettes.

## 4. Type

`Type.qml` styles:

- `display`: 84 px, weight 500, tracking −4. For the clock.
- `headline`: 34 px. For widget values.
- `sheetTitle`: 30 px.
- `title`: 16 px, weight 600.
- `body`: 14 px.
- `label`: 13 px, weight 500.
- `small`: 11.5 px.

Labels are sentence case without tracked capitals. Icons are the same
1.7-stroke line set throughout. The family is the system sans; a Material
3 Expressive face (such as a variable sans with optical sizes) can replace
it in one place.

## 5. Components

- **Desktop.**
  - The clock is a large lavender block: 84 px time, the floral analogue
    clock in the corner, one small corner.
  - Weather (peach) and memory (periwinkle) are a connected pair.
  - Media (sage) is a capsule with a pink cookie for the album and a
    circular primary play control.
  - The week (pink) marks today with a primary cookie.
  - Notifications are a tonal block with app shapes.
  - Open windows are flat blocks in the app's colour.
  - Every widget with a value it can't get hides itself, rather than show
    invented data. The session currently shows the clock and the week,
    which need only the clock; the others join with their services.
- **Wallpaper.** A flat canvas with solid organic shapes at the corners,
  after the splash. There is no gradient. A user image replaces it.
- **Dock.** As in the prototype: a flat tonal capsule. The launcher is a
  filled primary rounded square. Pinned apps and the overview are their
  icon, apps in their own colour, with running dots.
- **Compact contextual dock.** A deliberately condensed, icon-only
  surface. Desktop and the deck are round buttons; apps are compact
  ApplicationIcons. It is not the expanded deck made smaller.
- **Gesture Deck.** The prototype's arrangement, on one flat surface:
  - A: header, with handle, label and dismiss.
  - B: Desktop (primary) and Workspaces (primary container), two equal
    PrimaryNavigationButtons side by side.
  - C: a separate Running applications section, with its label and the
    sideways strip of ApplicationIcons. It looks the same with one app as
    with many, and never contains Desktop or Workspaces.
  - D: the search capsule.
  - E: Controls and Layouts as SecondaryActionButtons. Layouts is hidden
    when the compositor offers no layouts.
- **Workspace overview.** Every workspace is the same WorkspaceCard;
  colours cycle through the accent families. The current one is primary
  with a check. The preview area shows the compositor's image when one
  exists, otherwise the last app's icon or "Empty". Return to desktop is
  a full-width PrimaryNavigationButton.
- **Quick settings.** Tonal tiles that morph to primary pills. Sliders
  are thick and flat: a 16 px pill track, a gap, and a 4 px handle. Now
  playing is a row of shapes on the sheet, not a card.
- **Lock screen.** There is still no lock screen. None may be shown until
  the M4 security gates pass, and a lock is never an overlay. When the
  compositor-enforced lock exists, it takes these tokens and shapes.
  Styling must not touch its security.

## 6. Motion

Shape and corner changes use a 320 ms spring (`Easing.OutBack`, overshoot
1.4). Nothing rises or casts a shadow. Every duration goes through
`Motion.ms()`, so reduced motion turns all of it off. Everything is QML,
with no compositor effects, so it is the same on MangoWM wl-only and Sway.

Every animation follows a real change of state; nothing moves while the
shell is idle (UX spec §16: no cost to battery or input). Tokens are in
`Motion.qml`.

| Change | Motion |
| --- | --- |
| A sheet opens | It rises 25 px and fades in (200 ms, emphasized). Its rows then fade and lift 10 px into place one after another, 28 ms apart (`Stagger`). This replays on every open. |
| The compact dock becomes the Gesture Deck | The deck grows from the dock's height and 48 px corners to its own, anchored at the bottom (340 ms). The scrim deepens with it. |
| A sheet is dismissed | The sheet falls 24 px while it and the scrim fade (140 ms, emphasized accelerate). |
| The desktop comes back | The widgets and the dock rise in one after another. The floral clock blooms (its petals open from a turned bud) and today's calendar marker unfolds from a circle into its scalloped shape. |
| The minute changes | Only the clock digits that changed roll: the old one slides up and out, the new one springs in from below. The clock's hands spring forward, the short way round. |
| Press | Corners squeeze (every family, §3); an app icon's glyph dips. |
| A toggle switches | The tile morphs to a pill, its colours cross-fade and its glyph gives a small turn. |
| The current workspace changes | The card's colour changes and its check pops in with a spring. |
| The stage chip appears | It pops in (scale 0.85 to 1). |
| A side-edge gesture (UX §7c) | The back/forward indicator slides out with the finger. When a release would commit, it fills and springs larger. |

Static renders use reduced motion, so they show the end state. Tests run
with motion on and check that every animation ends exactly at rest
(opacity, transforms, corners). On the phone, `grim` takes about a second
per capture, so only resting states were checked there. Mid-animation
frames have not been measured on the device.

## 7. Evidence

The renders are from `tools/shell-check --render`: Qt 6.12.1, off-screen,
with the preview's sample data. Each sheet shows desktop, contextual dock,
Gesture Deck, desktop stage, launcher, workspace overview, controls and
layouts.

| | Dark | Light |
| --- | --- | --- |
| Before | ![](evidence/visual-rev3.3/before-dark.png) | ![](evidence/visual-rev3.3/before-light.png) |
| After | ![](evidence/visual-rev3.3/after-dark.png) | ![](evidence/visual-rev3.3/after-light.png) |

**On the Pixel 7 Pro** (2026-12-18, MangoWM wl-only, real time and date,
`grim`), after the shape rule (superseded by Revision 3.3.1, §8):
- [Desktop](evidence/visual-rev3.3/phone-dark-desktop.png).
- [Gesture Deck](evidence/visual-rev3.3/phone-dark-deck.png) over Scroll
  test. Layouts is hidden because MangoWM's bridge reports no layouts.

Before the shape rule:
- [Dark](evidence/visual-rev3.3/phone-dark.png): desktop, launcher,
  workspace overview, an app (Scroll test), and the contextual dock over
  it.
- [Light](evidence/visual-rev3.3/phone-light-desktop.png): the desktop
  from the first deploy, before dark became the default.

The shell started without QML warnings. Shape morphing and the full
Gesture Deck were checked off-screen; on the phone, only the stages above
were captured. Waydroid, the system panel, the layout picker and the
subdued theme were not checked on the phone.

The HTML prototype has a Revision 3.3 stylesheet with the same role
values. Its markup and behaviour are unchanged; dark is its default again.

## 8. Revision 3.3.1 correction record

What went wrong, and in which commits:

- **`cd690e4`** applied a "shape by role" rule that I invented. It turned
  Desktop and Workspaces into circular app-style shortcuts, merged them
  into the running-apps row, and made the dock buttons circles. These
  were component and layout changes made in response to a complaint
  about shape consistency. Revision 3.3.1 reverts them.
- **`36acbaa`** introduced the following, all now removed:
  - workspace cards whose inner corners depended on their column
    (`index % 2`), with the current card at 48 px corners
  - interactive controls (app icons, contextual dock apps, the play
    button) drawn with the decorative shape generator
  - a connected button group with different inner and outer corners for
    Desktop and Workspaces

The dark neutral roles also lost some saturation (surface and tonal
levels), because the shell looked heavily blue or purple on the phone.
The photos also suggest the panel shows colours more saturated than the
sRGB renders: Materiux does not set the display's colour mode yet. That
is not checked and is recorded here as an open item.

Evidence (`tools/shell-check --render`, before = `940f440`). Each sheet
shows desktop, compact dock, Gesture Deck with five apps, Gesture Deck
with one app, workspace overview, launcher, controls and layouts:

| | Dark | Light |
| --- | --- | --- |
| Before | ![](evidence/visual-rev3.3.1/before-dark.png) | ![](evidence/visual-rev3.3.1/before-light.png) |
| After | ![](evidence/visual-rev3.3.1/after-dark.png) | ![](evidence/visual-rev3.3.1/after-light.png) |

[On the Pixel 7 Pro](evidence/visual-rev3.3.1/phone-dark.png), MangoWM
wl-only, 2026-12-18: desktop, compact dock, expanded deck with one
running app (no Layouts: MangoWM's bridge reports none) and the workspace
overview. The shell started without QML warnings.

New tests check the following. All 37 pass.
- All workspace cards share one radius on every corner, and one size.
- The deck has exactly two equal PrimaryNavigationButtons above a
  separate strip.
- The strip never contains Desktop or Workspaces.
- Controls and Layouts are SecondaryActionButtons and follow the
  capability rule.

Revision 3.2 behaviour, application geometry and gesture handling are
unchanged. No gesture, input or compositor code was touched.
