# Shell prototype → QML: translation reference

Status: 2026-12-17, written from a complete reading of
[`design/prototype/materiux-prototype.html`](../design/prototype/materiux-prototype.html)
(HTML, CSS and JavaScript). That prototype and
[SHELL_UX_SPEC](SHELL_UX_SPEC.md) (Revision 3.2, the authoritative baseline) are the shell's design
target and supersede earlier interface concepts. Nothing here is
implemented; nothing here says a compositor or the phone can do it.

Rules for the translation:

- Native, reusable QML components on Quickshell and Qt 6, backed by
  system services and the compositor bridge. Never the HTML in a WebView.
- Keep the prototype's look and interaction model wherever the platform
  allows; where a capability is missing, hide the feature or mark it
  unavailable (SHELL_UX_SPEC §19, §21), never fake it in QML.
- Every number below is the prototype's. Visual values are the starting
  point; gesture thresholds are illustrative only and are set by
  measurement on the phone (§7 of the spec).

## 1. Design tokens

> **Superseded for visual styling by [Visual Design Revision 3.3](VISUAL_DESIGN.md)**
> (2026-12-18): the colours, radii, outlines, gradients and type below are
> the Revision 3.2 prototype's and are kept as history. Layout and behaviour
> in this reference still apply.

The prototype keeps its theme in CSS variables on the phone element. They
become semantic roles in one QML singleton (`Theme`), never literal
colours in components. (Content roles are named `…Content`, not
`on…`: QML reads a property called `onX` as a signal handler.)

| Prototype variable | Role (QML) | Dark | Light |
| --- | --- | --- | --- |
| `--bg` | `background` | `#18151E` | `#F4EEF8` |
| `--surface` | `surface` | `#25212E` | `#E9E1EF` |
| `--raised` | `surfaceRaised` | `#342D40` | `#DDD1E8` |
| `--primary` | `primary` | `#D1BAFF` | `#694B9B` |
| `--on` | `primaryContent` | `#34234C` | `#FFFFFF` |
| `--container` | `primaryContainer` | `#493779` | `#E4D3FF` |
| `--pink` | `tertiary` | `#EFB6D2` | `#92516F` |
| `--muted` | `surfaceContentMuted` | `#BCB0CB` | `#665A73` |
| `--ink` | `surfaceContent` | `#F3EAF8` | `#251D31` |
| `--line` | `outline` | `#554962` | `#C4B5D3` |

Fixed colours used outside the variables, to become roles too:

| Use | Value |
| --- | --- |
| Scrim behind sheets (`.shade`) | `#09071055`; 0.35 opacity under the compact dock, 1.0 under the other sheets |
| Wallpaper glow (`.wall`) | radial `#C18AC044` at 98 % / 20 %, to transparent at 42 %; radial `#8263BA55` at 0 % / 90 %, to transparent at 50 %; over `background` |
| Album art placeholder | linear 135°: `#D9AFDF` → `#8465B1` (50 %) → `#493779` |
| Android badge | `#B9DDC4` on `#244333`, a 13 px rounded square, "A", bottom right of the app icon |
| Workspace preview fill | linear 145°: `background` → `#654C8280` |
| Terminal look | `#121019` background, `#B9DDC4` text |
| Per-app accent (icons on dark) | Files `#D1BAFF`, Terminal `#B9DDC4`, Browser and Signal `#B8C6FF`, Notes `#EFB6D2`, Music `#F6C8AE`, Settings `#D1BAFF`, Camera `#B9D8D6`; in the light theme icons take `primary` |
| Avatars | cycle `#B8C6FF`, `#D1BAFF`, `#EFB6D2`, `#B9DDC4` |

The spec adds OLED and high-contrast variants and wallpaper-derived dynamic
colour (§15); the prototype has dark and light only.

### Type

Base 14 px, the system UI font. Weight 650 for emphasis throughout.

| Style | Size | Weight | Letter spacing | Used for |
| --- | --- | --- | --- | --- |
| Clock | 45 | 650 | −3 | desktop clock (line height 1.12) |
| Value | 28 | 650 | −1 | widget figures |
| App title | 25 | 650 | −0.7 | application headers (prototype apps) |
| Sheet title | 23 | 650 | −0.7 | "Applications", "Workspaces", "Controls" |
| Body | 14 / 13 | 400 | – | – |
| Small | 11 | 400 | – | secondary text, `surfaceContentMuted` |
| Eyebrow | 10 | 650 | +1.3, upper case | section labels |
| Status | 12 | 650 | – | status bar |

### Shape

| Element | Radius |
| --- | --- |
| Clock card, sheets | 29 |
| Active tile (morphed) | 26 (from 18) |
| Desktop dock | 25 |
| Search field | 24 |
| Widget card, article | 22 / 23 |
| Workspace card | 20 |
| Tile | 18 |
| Window card, album art | 17 |
| App icon container, dock buttons | 16 |
| Split pane | 15 |
| Workspace preview | 12 |
| Window thumbnail | 10 |
| Pills, dots, meters | fully round |

The tile's 18 → 26 radius change on activation is the prototype's form
of "state-dependent shape change" (spec §14); keep it and animate it.

### Spacing and sizes

Grid gap 8; card padding 13; sheet padding 13, inset 9 left and right and
4 from the bottom; status bar 39 high (8 / 16 / 4 padding); bottom edge
strip 15 high with a 72 × 4 pill; sheet handle 39 × 4; app icon 43;
dock buttons 46 high, minimum 38 wide; round buttons 36; meters 6 high.

### Icons

24 × 24 line icons, stroke 1.7, round caps and joins, `currentColor`. The
prototype defines its own set (grid, folder, terminal, globe, chat, music,
notes, settings, camera, layers, home, search, wifi, battery, signal, sun,
cloud, cpu, play, pause, arrow, close, bluetooth, moon, volume, layout,
float, max, bell, check, more). The shell needs an icon set in this style
with a known licence; applications use their own icons inside the icon
container.

### Motion

The prototype animates little: sheets rise 25 px and fade in over 200 ms
with `cubic-bezier(.2,.8,.2,1)`; during the edge gesture the pill widens
(150 ms), the stage chip's highlight moves (120 ms) and, at the desktop
stage, the deck fades and sinks (150 ms). All of it stops under
`prefers-reduced-motion`. The spec asks for much more (dock retraction,
dock-to-deck morph, shared icon transitions, indicator morphing, springs,
§16), with reduced-motion and no-motion settings.

## 2. Surfaces and components

Each line: prototype element → QML component → where its data comes from.
"Bridge" is the compositor bridge (`org.materiux.Compositor1`,
ARCHITECTURE §4).

### Status bar (`.status`, 39 px, always on top)

- `StatusBar`: time; in desktop mode the workspace dots centred; in app
  mode the dots are replaced by the camera cutout (spec §4: indicators
  hidden while an app is focused); a system button with Wi-Fi, signal,
  battery icons and percentage that opens the system panel.
- `WorkspaceDots`: on a `surfaceRaised` pill; inactive 13 × 13 with a
  5 px `surfaceContentMuted` dot; selected 25 wide, `primary`, showing the
  workspace number in `primaryContent`. Tapping a dot switches workspace.
  Animate width and colour (the "morphing pill").
- Data: clock (system time); workspaces (bridge); Wi-Fi (NetworkManager);
  signal (ModemManager or the device's modem service); battery (UPower).
- Cutout: the prototype draws an 11 px hole at the top centre; the shell
  takes the real cutout from the device description and keeps content out
  of it.

### Desktop (`.desktop`, scrollable, bottom padding for the dock)

- `ClockCard`: `primaryContainer`, radius 29; eyebrow date
  ("THU · 17 DECEMBER"), 45 px time, "⟨workspace⟩ workspace"; on the right
  `FlowerClock` (88 × 88).
- `FlowerClock`: eight ellipses (15 × 22 radii, centre 23 above the
  middle) rotated in 45° steps, in `tertiary`; a 27-radius `primary`
  disc; hour and minute hands and a 3-radius hub in `primaryContainer`,
  3.5 stroke, round caps. A real analogue clock: the hands follow the
  time. Draw it with QtQuick Shapes, not an image.
- Widget row, two columns: `WeatherCard` (icon in `tertiary`, value,
  condition) and `MemoryCard` (icon in `primary`, value, `Meter`,
  "Memory · 12 GB").
- `MediaCard`: album art (48, radius 17), title, artist, progress `Meter`
  in `tertiary`, round `primary` play/pause button.
- "ACTIVE WINDOWS" section with an arrow to the workspace overview, then
  `WindowCard`s in two columns: thumbnail (65 high, radius 10), icon and
  name. Tapping restores that window.
- `SearchField` ("Apps, files, commands…"), opening the launcher.
- Data: weather (an optional provider behind GeoClue, off by default:
  location is private); memory (a small Rust metrics service reading
  `/proc/meminfo`; QML never reads system files); media (MPRIS);
  running windows and their app ids (bridge, from
  `ext-foreign-toplevel-list-v1`); thumbnails (bridge, from
  `ext-image-copy-capture-v1`, captured when a window loses focus and
  cached, never continuously; app icon when there is none, spec §3).
- The prototype's desktop shows the current workspace's apps; the spec's
  widget list is longer (calendar, notifications, tasks, CPU, battery):
  those are modules the user can add.

### Desktop dock (`.dock`)

- `DesktopDock`: floating, 10 from the sides and 20 from the bottom,
  `surfaceRaised` with an `outline` border, radius 25, shadow. Contents:
  the launcher button (`primary` filled), four pinned apps with a running
  dot (4 px `primary`; transparent when not running), the workspace
  overview button.
- Shown only in desktop mode; hidden the moment an app is focused (spec
  §3, §4, §21). The prototype switches it off; the shell animates it out.
- Data: pinned apps (settings); running state (bridge).

### Bottom edge (`.edge`)

- `EdgeZone`: a 15 px strip across the bottom with the 72 × 4 gesture
  pill. In the prototype it is the only element with system gesture
  handlers; touches that start in the app area never reach it (§4 below).
- Keyboard: Enter or Space on it toggles the compact dock — keep that as
  an accessibility path (spec §17).
- Users can hide the pill without disabling the gestures (spec §4).

### Overlay host (`.overlay`, `.shade`, `.sheet`)

- `OverlayHost` holds one sheet at a time over everything between the
  status bar and the edge strip; when a sheet is open, the `Scrim` takes
  input and a tap on it dismisses the sheet without reaching the app.
- `Sheet`: `surface`, `outline` border, radius 29, shadow, insets 9 / 9 /
  4, at most 96 % high and scrolls inside; a `SheetHandle` (39 × 4) at the
  top; `SheetHeader` (eyebrow label and a close button).
- `SheetHandle` drag: down more than 22 px dismisses; up more than 22 px on
  the compact dock expands it into the Gesture Deck.
- Sheets never change the app's geometry (spec §5, §6, §12): they are
  overlays, with no exclusive zone.

### Compact contextual dock (`panel = dock`)

`ContextualDock` in a `Sheet` with handle: a round `primary` Desktop
button, up to four running apps of the workspace (the focused one's dot
widened to 16 px), a round Gesture Deck button. Scrim at 0.35. Selecting
an app focuses it and closes the dock.

### Gesture Deck (`panel = deck`)

`GestureDeck`: handle; header "GESTURE DECK · ⟨WORKSPACE⟩" with close;
two large tiles, Desktop (active style) and Workspaces (the one-tap way to
the workspace overview); "RUNNING APPLICATIONS · n · swipe ⇆" over a
horizontal, snap-scrolling strip of the workspace's apps (each item 23 %
of the width, so a fifth app peeks in), with running and focused marks
(focused: 2 px `primary` outline on the icon), scrolled to the focused app
on opening, arrow keys moving between items; the search field; two tiles,
Controls and Layouts. Compact: no further modules unless the user adds
them (spec §6).

### Universal launcher (`panel = launcher`)

`Launcher`: header "UNIVERSAL LAUNCHER", title "Applications", a search
field filtering as you type (by name, case-insensitive), "LINUX +
ANDROID / Unified apps", one four-column grid of all apps with their
running dot, a small type line (Linux, Android, System) and the Android
badge. Native and Android apps in one list (spec §9). Opening one:
dismiss sheets, retract the dock, focus, screen-filling geometry.
Data: desktop entries (apps service) and Waydroid's apps (android
service).

### Workspace overview (`panel = spaces`)

`WorkspaceOverview`: header "DESKTOP OVERVIEW", title "Workspaces", a
two-column grid of `WorkspaceCard`s — "n · Name", a check on the current
one (active card: `primaryContainer` with a `primary` border), a 100 px
preview of the workspace's last focused app, up to four app icons and the
app count — then "CURRENT WORKSPACE" with its app grid and a "Return to
desktop" tile. Data: workspaces, their windows and last focus (bridge);
previews from the thumbnail cache.

### System panel (`panel = controls`)

`SystemPanel`: title "Controls"; tiles in two columns — Wi-Fi, Bluetooth,
Quiet mode (each `primary` and radius 26 when on), Appearance (dark /
light); a card with Brightness and Volume sliders and their percentages;
"NOW PLAYING" with play/pause. Data: NetworkManager, BlueZ, feedbackd
(quiet), brightness through logind's `SetBrightness` (never sysfs from
QML), PipeWire/WirePlumber, MPRIS. The spec's list adds cellular, battery,
notifications and privacy indicators, and user-arranged modules (§14).

### Window layouts (`panel = layouts`)

`LayoutPicker`: Focused (default), Split, Floating, with the note that
split and floating are optional and compositor-dependent. Shown only for
layouts the qualified compositor supports (spec §11); the prototype's
split (two stacked panes with a divider) and floating (two overlapping
windows with a maximise button) views are previews, drawn by the
compositor in the real shell, never by QML.

## 3. State model

The prototype's whole state, and what owns it in the real shell:

| Prototype state | Meaning | Owner in Materiux |
| --- | --- | --- |
| `mode`: `desktop` / `app` | desktop shown, or an app focused | shell, from bridge focus events |
| `panel`: none, `dock`, `deck`, `launcher`, `spaces`, `controls`, `layouts` | which sheet is open | shell |
| `layout`: `focused` / `split` / `float` | window layout | compositor (shell requests it) |
| `space`, `names[]` | current workspace and names | compositor (names: settings) |
| `spaces[i]` | the apps in each workspace | compositor (window identities, not app ids: spec §10) |
| `last[i]` | last focused app per workspace | bridge |
| `active` | focused app | compositor |
| `scrolls[space:app]` | scroll position kept per app | the application itself (the shell never restarts or reconfigures apps; nothing to store) |
| `light`, `wifi`, `bt`, `quiet`, `brightness`, `volume`, `playing` | settings and devices | settings service and system services |

Transitions, as the prototype implements them:

- **Launch** (`launch(id)`): add the app to the current workspace if
  absent, focus it, remember it as the workspace's last focused app, mode
  `app`, layout focused, close sheets; the dock disappears.
- **Desktop** (`goDesktop`): mode `desktop`, close sheets, apps keep
  running ("Your applications remain open").
- **Switch workspace** (`changeSpace(i)`): focus its last focused app if
  it has apps, else show its desktop; layout focused; close sheets.
- **Browse**: inside the Gesture Deck only, a sideways scroll of the
  running-apps strip; tapping an app focuses it (Launch). No global
  next / previous.
- **Dismiss**: close the sheet; application input resumes.

## 4. Gestures and input ownership

### The prototype's classifier (Revision 3.2)

The prototype implements Revision 3.2 (revised 2026-12-17; the original
Revision 3 file is commit `113423a`). On every pointer move inside the
edge strip the gesture is classified again from the displacement (dx
right, dy up); the stage a release would commit is previewed live; on
release that stage is executed:

1. Nothing: dy < 24, or dy < 0.8 |dx| (so a sideways movement along the
   edge does nothing).
2. Desktop: dy > 65 % of the screen height.
3. Gesture Deck: dy > 25 % of the screen height.
4. Otherwise: compact dock.

Feedback while the finger is down: the edge pill widens and turns
`primary`; a stage chip under the status bar ("Dock · Deck · Desktop")
highlights the stage a release would commit, and dims all three when a
release would commit nothing; the dock, then the deck, are drawn as
non-interactive previews; at the desktop stage the deck fades to 35 % and
sinks 40 px. Reduced motion turns these transitions off.

Commitment is on release only. Moving back under the first band and
releasing cancels ("Gesture cancelled. Nothing changed.") and restores the
sheet that was open; so does a cancelled pointer. Release with no stage
while a sheet is open after moving down more than 20 px dismisses it.
Only the primary pointer counts; a second gesture can't start while one
runs.

Removed from the original: horizontal edge switching (|dx| > 1.5 |dy| and
> 45 px → next or previous app) and swipe-and-hold (650 ms since
touch-down and dy > 75 → workspace overview). Running apps are browsed
sideways inside the Gesture Deck (§2), and the workspace overview is one
tap away there.

What production changes (spec §7, §7b): thresholds from measurement on the
phone, not these; an explicit state machine for the three stages;
haptics at each stage boundary (§17).

### Ownership

The prototype gives system gesture handlers only to the edge strip, lets
the app area scroll (`touch-action: pan-y`), and never moves a touch from
the app to the edge ("A touch beginning in main never transfers to
edge"). That is the spec's ownership rule (§8), and on Wayland it maps
onto touch semantics directly: a touch sequence goes to the surface it
started on for its whole life. The candidate design to qualify in M4:

- `EdgeZone` is a layer-shell surface on the bottom edge whose input
  region is the activation strip only (8–16 logical px, configurable).
  Touches that start there are the shell's; touches that start in the app
  stay the app's even when they cross the strip. No fullscreen catcher.
- Open sheets are layer-shell overlays with input over their area and
  the scrim; a tap on the scrim is consumed by the shell, so it doesn't
  also act on the app (spec §7).
- Status bar: the only surface with an exclusive zone; docks, sheets and
  the edge zone reserve nothing, so app geometry never changes.
- What has to be measured on Phoc (and Catacomb): that the compositor
  delivers edge touches to the shell surface as described, the latency of
  the strip, how it interacts with the on-screen keyboard and immersive
  apps (spec §8 lists them), and whether a compositor-side recogniser is
  needed instead (spec §19 puts global gesture recognition in the
  compositor; the layer-shell strip is the fallback if the compositor
  offers nothing better).

### Android edges (Revision 3.1, spec §7a)

The prototype has only a bottom strip, which matches the amendment: no
side-edge zones. The shell keeps it so — left and right edges are the
application's and Android Back's. For Waydroid, M8 investigates turning
off Android's own Home and Recents gestures (keeping Back, gesture
exclusions and WindowInsets; predictive Back only if verified), starting
with what Waydroid's multi-window mode already does (spec §7b). No
SystemUI change before the interaction model is qualified. Never both
Android and Materiux on one touch sequence.

## 5. What is simulation, not to carry over

- All data: the time "14:28", "8° Partly cloudy", "3.2 GB", the song, the
  chats, folders, files and articles. Real values come from the services
  in §2; an unavailable value is shown as unavailable.
- The prototype's apps (Signal, Files, Terminal, Browser, Notes, Music,
  Settings, Camera views) are mock-ups drawn inside the page. Real apps
  are Wayland clients; the shell draws none of them.
- Scroll restoration per app: real apps keep their own state.
- Split and floating rendering: compositor work, shown only if qualified.
- The "Interaction lab" panel and its buttons.

## 6. Spec items the prototype doesn't show

To design in the prototype's style when they are built: notifications,
calendar and tasks widgets; cellular, battery, notification and privacy
tiles; pinned apps and context menus in the launcher; creating, renaming,
reordering and removing workspaces; moving windows between workspaces;
the companion layout; Android Back through Waydroid on the side edges (§7a, §13); the optional
top-edge gesture for system controls (§14); the two-stage exit from
immersive apps (§17); OLED and high-contrast themes; reduced-motion
settings beyond the sheet animation; the Mobile, Hybrid and Desktop
profiles (§18); the lock screen (compositor-enforced
`ext-session-lock-v1`, ARCHITECTURE §1).

## 7. QML layout (started 2026-12-17)

What exists is marked ✓; the rest is the plan. Details in
[`shell/README.md`](../shell/README.md).

```
shell/qml/Materiux/
  Theme/       ✓ Theme (roles §1, dark and light), Type, Radius, Space,
                 Motion (singletons; Radius, not Shape, which would hide
                 QtQuick.Shapes' Shape)
  Gesture/     ✓ EdgeGesture.js (Revision 3.2 classifier and tracker)
  Components/  ✓ TypeText, Icon (+ generated Icons.js), Card, Tile,
                 RoundButton, Meter, RunningDot, FocusRing, AppIcon,
                 AppStrip, WorkspaceDots, FlowerClock, Sheet, SheetHandle,
                 SheetHeader, Scrim, StageChip, SearchField, Wallpaper,
                 StatusBar, ClockCard, DesktopDock, ContextualDock,
                 GestureDeck, EdgeZone, AppGrid, Slider, Launcher,
                 WorkspaceOverview, SystemPanel, LayoutPicker
                 to do: WindowCard (desktop active windows), the
                 notification and lock-screen pieces
  State/         ShellState (mode, panel; bound to the bridge for focus,
                 workspaces, windows, layout)
  Surfaces/      the layer-shell surfaces: StatusBar (exclusive zone),
                 Desktop (background), DesktopDock, EdgeZone (strip input
                 region), OverlayHost
shell/shell.qml  Quickshell entry point
```

Components get colours, type, shapes and durations from the singletons
only, so the light, OLED and high-contrast variants and dynamic colour
are a change of tokens, not of components.
