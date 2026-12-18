# Materiux visual design, Revision 3.3

Status: 2026-12-18. This revision covers visual styling only. Navigation,
gestures and behaviour are unchanged from [SHELL_UX_SPEC](SHELL_UX_SPEC.md)
Revision 3.2, which stays authoritative for them. Revision 3.3 corrects the
shell's look towards flat Material 3 Expressive.

Reference order, from the owner's correction:

1. The boot splash and branding (`packages/materiux-plymouth-theme`).
2. The original flat Material 3 Expressive shell idea.
3. UX Revision 3.2, for behaviour.
4. The HTML prototype ([design/prototype](../design/prototype/materiux-prototype.html)),
   for arrangement only.
5. Material 3 Expressive principles.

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

### The shape rule

A control's shape follows from what it is, not from where it sits. The
same kind of thing has the same shape everywhere:

| Role | Shape | Selected or current | Examples |
| --- | --- | --- | --- |
| **Place**: something you go to | Circle with its label below | Scalloped cookie, with a pill under it | Desktop, Workspaces and every app in the Gesture Deck; apps in the docks, launcher and overview; the dock's launcher and overview |
| **Action**: something you do | Pill, or a circle when it is icon-only | — (pressed: corners squeeze) | Search, Controls, Layouts, Return to desktop, play/pause |
| **Toggle or choice** | Rounded square (20 px) | Pill in primary | Quick settings, layouts, stage chip |
| **Container** | Large corners (28–48 px), small where two meet | Larger corners (current workspace) | Sheets, desktop widgets, workspace cards, docks |

Colour, not shape, separates places of one kind: Desktop is primary,
Workspaces tonal, and each app has its own colour. In the Gesture Deck,
Desktop and Workspaces are the first two places of one row. The running
apps follow in the sideways strip, at the same size, so Revision 3.2's
one-tap Desktop and Workspaces stay as they are.

### Primitives

`Radius.qml` holds the Material 3 Expressive corner scale (4, 8, 12, 16,
20, 28, 32, 48, full) and its named uses. Components:

- **`MorphShape`.** Organic polar shapes: circle, squircle, cookies with
  4/6/9/12 scallops, four-leaf clover, flower, sunny and burst. A change of
  `kind` morphs with a short spring. These carry selection: the focused
  app's circle becomes a scalloped cookie, today in the week widget is a
  cookie, and the playing control turns from a circle to a six-scallop
  cookie.
- **`Block`.** A flat colour block with large corners. `tight` corners
  meet a neighbour, so blocks group by shape, not by a frame. The weather
  and memory pair is an example.
- **`ActionPill`.** The action shape: a tonal pill, primary for a
  sheet's one main action.
- **`ButtonGroup`.** Connected toggle buttons with pill outer ends and
  8 px inner corners. It is available for choices of one, but nothing uses
  it at the moment.
- **`Tile`.** A tonal button with 20 px corners. Selected, it becomes a
  pill in primary; pressed, it gets 8 px corners. Used for quick settings
  and layouts.
- **Pills and circles.** The dock, the search field, round buttons and
  running pills.

Nesting is at most two levels: a sheet, then a block or shape. No icon
sits in a container inside a card inside a sheet.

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
- **Dock.** A flat capsule of places: the launcher a primary circle,
  pinned apps circles in their colours with running dots, and the overview
  a tonal circle. The focused app in the contextual dock is a cookie with
  a pill.
- **Gesture Deck.** One flat surface with one row of places: Desktop
  (primary circle), Workspaces (tonal circle), then the running apps
  (circles in their own colours, the focused one a cookie). After the row
  come the actions: the search pill and the Controls and Layouts pills.
  All Revision 3.2 functions and geometry are unchanged.
- **Workspace overview.** Flat cards, each workspace in its own colour.
  The current one is primary with 48 px corners, a shape change and not a
  frame. A real compositor preview shows when one exists; otherwise the
  card shows the apps' icons.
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
`grim`), after the shape rule:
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
