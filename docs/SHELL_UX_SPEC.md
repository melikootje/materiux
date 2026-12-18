# Materiux — Gesture-first Hybrid Desktop UX Specification

Revision 3 — Interactive Prototype Reference, amended by Revision 3.1
(Android gesture compatibility, §7a) and Revision 3.2 (unified navigation
authority, §7b; where the two differ, 3.2 applies). **Revision 3.2 is the
authoritative UX baseline** (owner, 2026-12-17). Added 2026-12-17 (the owner's
specification). Status: design target for the shell (`shell/`),
milestones M5–M7 and M10 ([ROADMAP](ROADMAP.md)); the compositor
responsibilities in §19 feed the M4 qualification
([ARCHITECTURE](ARCHITECTURE.md) §3, ADR-0002).

Nothing here is implemented yet. The interactive prototype named below,
[`design/prototype/materiux-prototype.html`](../design/prototype/materiux-prototype.html),
is the authoritative visual and behavioural reference; together with this
document it supersedes all earlier interface concepts. How it translates
into native QML (tokens, components, state, gestures):
[SHELL_PROTOTYPE_REFERENCE](SHELL_PROTOTYPE_REFERENCE.md). Neither the
prototype nor this document is evidence that a compositor or the hardware
supports a feature (§21).

## 1. Design objective

Develop Materiux as an independent, fullscreen-first, gesture-driven
hybrid mobile GNU/Linux desktop environment.

Materiux must combine the visual expressiveness, modularity,
customisation and desktop functionality associated with NAnDoroid,
Illogical Impulse, DroidDE and other advanced custom Linux shells with the
usability and application compatibility of a modern smartphone.

Use these projects as inspiration, not as interfaces to directly
reproduce.

Materiux must establish its own recognisable identity through Material 3
Expressive, contextual navigation, modular desktop widgets, real Linux
workspaces and an original interface called the **Gesture Deck**.

The latest interactive Materiux prototype shall serve as the primary
visual and interaction reference.

The defining principles are:

- Applications own the screen; Materiux owns the edges.
- Desktop functionality should be available on demand rather than
  permanently imposed.
- Fullscreen-first does not mean abandoning desktop functionality.
- The system should adapt to applications rather than unnecessarily
  forcing applications to adapt to the system.

Materiux should feel like a Linux desktop when navigating the operating
system and a modern smartphone when using applications.

## 2. Primary interface states

The shell shall consist of six principal interface states:

1. Desktop.
2. Focused application.
3. Compact contextual dock.
4. Expanded Gesture Deck.
5. Universal launcher.
6. Workspace overview.

The system control centre and optional window-management panels shall be
additional contextual surfaces.

These states must feel like interconnected parts of the same shell rather
than independent applications or unrelated pages.

Transitions should preserve visual continuity through shared components,
animated geometry, shape morphing and consistent colour roles.

Do not require every transition to manipulate application surfaces
directly. Where compositor support is unavailable, animate the shell
components independently.

## 3. Desktop experience

The Materiux desktop shall be an expressive, modular computing dashboard
rather than a conventional Android home screen.

Use an asymmetric arrangement of differently sized widgets, tonal
surfaces, organic shapes and responsive typography.

The default desktop configuration should closely resemble the interactive
prototype.

### Top status area

Include:

- Current time.
- Compact numbered workspace indicators.
- Network connectivity.
- Cellular signal.
- Battery status.
- Interactive access to system controls.

Workspace indicators should use a morphing pill for the selected
workspace and smaller dots for inactive workspaces.

The status area must remain compact and respect display cutouts.

### Primary clock widget

Create a prominent expressive clock and date widget containing:

- Large digital time.
- Current date.
- Current workspace name.
- Decorative, organically shaped analogue clock.

The analogue clock should use expressive geometric or floral shapes
rather than a conventional circular clock face.

### Secondary widgets

Provide modular widgets for:

- Weather.
- Memory usage.
- CPU activity.
- Battery information.
- Media playback.
- Calendar events.
- Notifications.
- Tasks.
- Optional system services.

The default dashboard should include a two-column weather and
system-monitoring arrangement, followed by a horizontal media widget.

### Active windows

Display a compact collection of running application cards for the current
workspace.

Cards should contain:

- Application icon.
- Application name.
- Window thumbnail or representative preview.
- Optional running-state indicator.

Selecting a card should restore the corresponding application directly.

Where live previews are unavailable, use cached thumbnails or application
icons rather than requiring expensive continuous screen capture.

### Universal search

Provide a rounded search surface near the bottom of the desktop.

The eventual search system should support applications, files, commands
and configurable actions.

Initial releases may implement application search first.

### Desktop dock

Provide a floating rounded dock anchored near the bottom of the desktop.

The dock should contain:

- Universal launcher button.
- User-pinned applications.
- Running application indicators.
- Workspace overview button.

Users must be able to customise the pinned applications, dock appearance
and widget arrangement.

The desktop dock should not remain visible during normal application use.

## 4. Fullscreen-first application experience

All applications must launch into a screen-filling, maximised and
undecorated state by default wherever supported.

This applies to:

- Native Wayland applications.
- Android applications through Waydroid.
- Qt applications.
- GTK applications.
- Flatpak applications.
- Compatible XWayland applications.

The term fullscreen-first refers to maximising the usable application
area. It does not require forcing every application into the Wayland
fullscreen protocol state.

Respect display cutouts, application orientation requirements and
necessary safe-area insets.

While an application is focused:

- Hide the desktop dock completely.
- Hide workspace indicators.
- Do not display persistent window decorations.
- Do not display permanent window-management buttons.
- Do not display a traditional navigation bar.
- Retain only a minimal optional status area and gesture indicator.

The application should visually occupy the screen rather than appear
inside a desktop window.

Allow genuine immersive fullscreen operation when requested by compatible
applications.

The gesture indicator should be a small, unobtrusive horizontal pill near
the physical bottom edge of the display.

Users must be able to hide the indicator without disabling system
gestures.

## 5. Compact contextual dock

The first stage of bottom-edge navigation shall reveal a compact
contextual dock.

This is not the permanent desktop dock, although it should share its
visual language and transition naturally from it.

The contextual dock must appear above the running application as a
temporary overlay.

Its default contents should include:

- Return-to-desktop action.
- Running applications within the current workspace.
- Focus indicators.
- Gesture Deck expansion control.

Pinned shortcuts may optionally be included according to user
configuration.

The currently focused application should be distinguished through an
expressive highlighted surface or elongated running indicator.

Selecting another application should immediately focus that application
and dismiss the contextual dock.

The underlying application must retain its existing geometry while the
contextual dock is visible.

Do not shrink, restart or reconfigure an application merely to display
the dock.

## 6. Gesture Deck

The Gesture Deck is Materiux's signature navigation interface.

It shall expand from the compact contextual dock into a larger floating
system surface positioned in the lower portion of the display.

The default expanded deck should occupy approximately 35–45% of the usable
portrait screen, adapting to its contents and accessibility requirements.

It must not behave like a conventional Android recent-apps page.

The foreground application should remain visually present underneath the
deck.

Apply optional background dimming, tonal effects or blur where
technically supported.

The default Gesture Deck arrangement should follow the interactive
mockup:

### Header

- Small draggable handle.
- Gesture Deck label.
- Current workspace name.
- Dismiss action.

### Primary navigation actions

Two prominent expressive controls:

- Desktop.
- Workspaces.

### Running applications

A compact grid or horizontal collection of application icons representing
the current workspace.

Include running and focused-state indicators.

Selecting an application should directly switch focus without requiring
the user to visit the desktop.

### Universal search

A full-width rounded search control opening the unified launcher.

### Secondary controls

Two contextual controls:

- System controls.
- Window layouts.

Additional user-configurable modules may be introduced, including media
controls, utilities and pinned shortcuts.

The deck must remain compact by default rather than becoming an
overloaded control centre.

## 7. Progressive gesture navigation

Implement a progressive bottom-edge gesture recogniser.

A single continuous gesture may move between several potential navigation
outcomes.

| Gesture | Outcome |
| --- | --- |
| Short upward edge swipe | Reveal the compact contextual dock |
| Medium upward edge swipe | Expand into the Gesture Deck |
| Long upward edge swipe | Return to the desktop while preserving the foreground application's state |
| Upward edge swipe followed by a hold | Open the workspace overview. **Revision 3.2 (§7b): not in the default gesture**, which has three outcomes on one path; the overview opens from the Gesture Deck and the desktop dock |
| Horizontal bottom-edge swipe | ~~Switch between running applications within the current workspace~~ **Removed from the default (Revisions 3.1–3.2, §7a–§7b)**: horizontal app navigation happens inside the summoned contextual dock or Gesture Deck |
| Downward gesture on the deck handle | Collapse or dismiss the contextual interface. **Implementation (2026-12-18):** the whole surface of a sheet (dock, deck, overview, launcher) works as its handle: down more than 22 px dismisses, up more than 22 px expands the dock into the deck. Sideways swipes and taps on a sheet do nothing, and never count as a tap outside it |
| Tap outside the deck | Dismiss the contextual interface and resume application interaction |

For horizontal switching, prefer directional recent-application switching
rather than cycling applications in only one direction. (Revision 3.1:
inside the contextual dock or Gesture Deck; direct bottom-edge switching
stays off until proven compatible, §7a.)

The dismissal tap must not simultaneously activate underlying application
content.

### Gesture progression

Where technically supported, provide continuous visual feedback indicating
the currently selected gesture outcome.

The contextual dock should progressively expand into the Gesture Deck as
the gesture travels upwards.

Commit navigation actions according to a deterministic gesture state
machine.

Define clear precedence between distance-based actions, directional
actions and hold-based actions. (Revision 3.2, §7b: the default has
distance-based stages only — dock, deck, desktop — committed on release.)

Do not trigger irreversible navigation solely because the finger briefly
crosses a threshold during an unfinished gesture.

Allow cancellation by reversing the gesture or returning below the
activation threshold where appropriate.

Gesture distances, velocities and hold durations must be established
through physical-device usability testing.

Prototype values must not be interpreted as final production thresholds.

## 7a. Android gesture compatibility (Revision 3.1)

Amends §7, §8 and §13 to prevent conflicts between Materiux's global
navigation and Android's internal navigation through Waydroid.

### Edge allocation

| Edge | Owner by default |
| --- | --- |
| Left and right | Application-native interactions and Android Back navigation |
| Bottom | Materiux global navigation, subject to compositor and Waydroid input-arbitration qualification |
| Top | Unchanged (§14: optional deliberate gesture for system controls) |

Materiux must not intercept side-edge gestures for workspace switching,
application switching or opening global system panels.

### Android's own navigation

(Revision 3.2, §7b: first establish whether Waydroid's multi-window mode
already leaves Android without Home and Recents gestures; no SystemUI
change and no custom system image before that.) Investigate suppressing
Android's internal Home and Recents gestures during seamless application
operation while preserving:

- Native Android Back.
- Predictive Back where supported (claimed only when independently
  verified, §7b).
- Application gesture exclusions.
- Appropriate WindowInsets behaviour.

Do not assume that Waydroid already exposes all necessary navigation
configuration options.

Where conflicts cannot be resolved through existing interfaces,
investigate narrowly scoped Waydroid or Android SystemUI modifications —
only after the interaction model of §7b has been qualified, and with no
custom system image for the first version (Revision 3.2).

### Horizontal application switching

(Superseded in part by §7c, 2026-12-18, at the owner's request.)

Disable direct horizontal bottom-edge application switching by default
until proven compatible. Instead, support horizontal application
navigation within the already summoned contextual dock or Gesture Deck.

### Ownership

Maintain strict touch-sequence ownership. Never allow the same gesture to
trigger both Android and Materiux navigation.

### Testing

Test independently:

- Native Android Back navigation.
- Horizontal application scrolling.
- Keyboard swiping.
- Immersive games.
- Edge-to-edge applications.
- Materiux global gestures.

Retain the fullscreen-first visual design and the existing Gesture Deck
concept.

## 7b. Unified navigation authority (Revision 3.2)

Refines §7 and §7a. The interactive prototype stays the visual reference;
its gesture navigation is simplified.

Materiux shall be the primary authority for operating-system navigation.

### One progressive bottom-edge swipe

A single bottom-edge swipe first reveals the contextual dock, expands into
the Gesture Deck as it continues, and with continued deliberate movement
reaches the desktop. Prefer fewer distinct gesture outcomes over several
closely spaced thresholds: the default gesture has exactly these three
outcomes on one path.

- **Release-based commitment:** the stage under the finger is previewed
  continuously; nothing is committed until the finger lifts.
- **Cancellation:** moving back below the first threshold and releasing
  commits nothing and restores what was there before; so does a
  cancelled touch sequence.
- **Visual feedback:** the dock grows into the deck as the finger rises,
  and the stage that a release would commit (dock, deck or desktop) is
  shown throughout.

Swipe-and-hold is not part of the default configuration (owner,
2026-12-17): the workspace overview is one tap away in the Gesture Deck,
which is sufficient and preferable. No further gestures and no Android
SystemUI modifications are introduced before this interaction model has
been qualified on the phone. The optional gestures Revision 3 already
names — the top-edge gesture for system controls (§14) and the two-stage
immersive exit (§17) — stay off by default until then; the system panel
is reachable from the status area and the Gesture Deck.

Direct global horizontal edge switching is removed from the default
navigation configuration. Horizontal application browsing happens inside
the already summoned Gesture Deck.

Maintain strict touch-sequence ownership and a narrow bottom-edge
activation region (§8).

### Side edges

(Superseded in part by §7c, 2026-12-18, at the owner's request.)

Do not reserve the physical side edges for general Materiux navigation.
They stay with applications and with Android's own Back.

### Android integration, in order

1. Investigate Waydroid's existing multi-window integration before
   considering Android SystemUI modifications. In multi-window mode each
   Android activity is its own Wayland window (app id
   `waydroid.<package>`) and Android shows no home screen or navigation
   bar of its own (Omamobile `device/cheetah/WAYDROID-PLAN.md` §6.1).
2. Back: qualify native Android Back gestures first. Where they are
   unavailable, investigate targeted `KEY_BACK` (evdev 158) delivery
   exclusively to the focused Waydroid window — never a global key
   injection (§13). The Omamobile plan proposes holding the key about
   80 ms, as a press and release sent together can be dropped (an untested
   proposal). A seat-level mechanism such as `virtual-keyboard-unstable-v1`
   is a possible route, not a guarantee of targeted delivery: it types into
   whatever has keyboard focus. Before relying on any route, verify that
   the compositor enforces focus on the Waydroid window, that press and
   release both reach that window, and what happens when focus changes
   between press and release; a Back event must never leak into a native
   Linux application or another Android window. Where that can't be
   guaranteed, send nothing and use the fallback controls.
3. Do not claim predictive Back support unless independently verified.
   Respect application gesture exclusions where technically possible.
4. Do not introduce a custom Android system image merely to implement the
   first version of gesture navigation.

### Two geometries

Distinguish host Wayland window geometry from internal Android activity
geometry, and maximise both while avoiding repeated Android display
reconfiguration.

- **Normal launch:** maximise once, and make no redundant geometry
  changes afterwards. Shell overlays (dock, deck, panels) never resize an
  Android window.
- **Host-driven reconfiguration is what's avoided**, not Android's own
  layout: Android's internal IME insets and activity layout adjustments
  stay allowed, and keyboard interaction must keep working. The shell
  doesn't resize the host window for the on-screen keyboard; Android
  handles its keyboard inside the window.
- **Necessary, controlled reconfiguration is allowed:** orientation
  changes, external displays and explicitly requested compatible layouts
  (§11, §12), one change per event.
- No tiling of two Android windows on one workspace until qualified.

### Evidence so far

Three kinds, kept apart:

| Source | Kind | What it says |
| --- | --- | --- |
| OnePlus 7T Pro, 2026-11-05 (Omamobile `WAYDROID-PLAN.md` §9) | Recorded on hardware, another phone | Android boots on the GPU with networking; an app opened in its own Wayland window, which the compositor maximised, but Android drew it as a freeform task at its default size inside the window until the task was resized inside Android |
| Pixel 7 Pro, 2026-11-09 and 11-10 (Omamobile `WAYDROID-PLAN.md` status) | Recorded on hardware, this phone, container only | The container and the session started and the W4 container checks ran; no Android app UI, Back, keyboard or geometry has been tested on the Pixel |
| Omamobile `WAYDROID-PLAN.md` §6.1 | Untested proposals | `KEY_BACK` held about 80 ms; hotplug storms (each host `configure` of an Android window re-reports Android's display, a stream of them can deadlock Android's display manager) and the rules against them; portrait lock if rotation destabilises Android |

### Fallback

Provide a compatibility fallback with accessible Android Back controls if
seamless navigation is unavailable.

Preserve the desktop dashboard, Material 3 Expressive styling, contextual
dock, Gesture Deck and workspace functionality from the prototype.

## 7c. Edge gestures (amendment, 2026-12-18, owner request)

The owner asked for Android-style swipe gestures to go back and forward
in applications and between pages in a browser, and to move between
applications. This amendment adds them and supersedes, where they
conflict:
- §7a "Horizontal application switching": switching is off by default;
- §7b "Side edges": the edges stay with applications;
- §7b: no global horizontal edge switching;
- §13: no global side-edge gesture, and no universal Back by injecting
  keys.

Everything else in §7, §7a and §7b stands. The progressive bottom-edge
swipe (dock, deck, desktop) is unchanged and still wins whenever the
finger rises. Touch-sequence ownership is unchanged: a touch belongs to
the surface it started on, so one gesture never triggers both Android
and Materiux navigation.

### Side edges: back and forward

- A swipe inward from the **left** edge goes **back**; from the
  **right** edge it goes **forward**.
- The strips are narrow: 14 logical px. They take input only there and
  end above the bottom-edge strip. They keep clear of space other
  surfaces reserve, so they stop above the on-screen keyboard and never
  take its edge keys.
- The swipe commits on release once it has travelled 48 px inward. A
  drag that is mostly vertical never arms, so scrolling near an edge is
  safe.
- A flat indicator slides out with the finger: a tonal circle with a
  chevron. When a release would commit, it fills with the primary
  colour and springs larger.
- With a sheet open, back closes the sheet. On the desktop the gesture
  does nothing.
- Otherwise the focused application receives the dedicated Back or
  Forward key (`XF86Back` / `XF86Forward`, evdev `KEY_BACK` /
  `KEY_FORWARD`), sent through the virtual-keyboard protocol (`wtype`).
  These are the keys of a keyboard's or mouse's Back button, not
  shortcuts such as Alt+Left. Browsers take them as history back and
  forward. Waydroid takes `KEY_BACK` as Android Back. An application that
  does not handle them ignores them.
- Switching between tabs is an application's own shortcut. It is not
  sent, because no key means "next tab" in every application.

### Bottom edge: previous and next application

A sideways swipe along the bottom edge switches applications, as on
Android:
- moving right switches to the previous application of the workspace,
  moving left to the next, in the compositor's order;
- nothing happens past either end, on the desktop, or while a sheet is
  open;
- it needs at least 56 px of sideways travel, and twice as much sideways
  as upward travel. A swipe that rises far enough is a stage of the
  progressive swipe instead.

### Settings and qualification

`sideEdgeGestures` and `bottomEdgeSwitching` in `shell/session/shell.qml`
turn each gesture off. They are on by default, at the owner's request.
They become user settings with the settings application.

The §7a testing list still applies. To check with these gestures:
- applications that use horizontal edge swipes themselves;
- Android Back through Waydroid, against Android's own side-edge Back;
- immersive games.

Measured on the phone (2026-12-18, MangoWM wl-only):
- switching from Typing test to Scroll test and back;
- back from the left edge closing the Gesture Deck;
- the indicator on both edges;
- the shell logging `edge left` and `edge right` and running `wtype`.

The keys reaching a browser or an Android app are not tested yet: no
browser is installed, and Waydroid was not running.

## 7d. Top pull: notifications and quick settings (amendment, 2026-12-18, owner request)

The owner asked for a top bar like the prototype's, and for a
notifications panel pulled down from the top, with the quick settings
further down the same pull. This turns on the optional top-edge gesture
of §14 by default and supersedes §7b's "stay off by default until then"
for it. The bottom-edge navigation, §7c and §14's content are unchanged.

- **Where:** a drag down that starts anywhere on the status area (39 px).
  The status area takes the touches of that strip; its buttons (the
  system controls, the workspace dots) keep their taps, and a drag that
  starts on them still pulls.
- **Stages, release-committed as at the bottom edge:** past 6 % of the
  screen height, notifications; past 32 %, the quick settings open above
  them. The shade follows the finger and settles on release; a shorter
  pull commits nothing. A pull never takes an open shade back a stage.
- **Closing:** a swipe up on the shade, a tap outside it, the left-edge
  back gesture, or any bottom-edge commit.
- **The status button** opens the quick settings directly, as in the
  prototype; the Gesture Deck's controls button does the same.
- **Workspace dots:** on the Pixel 7 Pro the prototype's place for them,
  the centre of the status area, is the camera hole. They sit centred
  just below the status area on the desktop instead (owner, 2026-12-18).
- **Content:** notifications from the shell's own notification server
  (`org.freedesktop.Notifications`), newest first, each dismissable, with
  Clear all. Quick settings: the §14 tiles and sliders whose value comes
  from a system service (Wi-Fi via NetworkManager, Bluetooth via BlueZ,
  volume via PipeWire, brightness via the backlight, media via MPRIS),
  appearance, and the battery level; a control without a source is
  hidden.

Still to qualify: the top pull against applications that use the top of
the screen (it takes the top 39 px), immersive applications (§17), and
the lock screen (no notification content while locked, §5 of the
architecture).

## 8. Input ownership and scrolling isolation

This is a mandatory architectural requirement.

Ordinary application scrolling must never trigger the Materiux navigation
system.

Global navigation gestures may only begin inside a designated physical
screen-edge activation zone.

Use a narrow bottom activation zone, initially approximately 8–16 logical
pixels, subject to physical-device qualification and accessibility
testing.

The system must determine ownership of each touch sequence according to:

- Initial touch position.
- Intended gesture direction.
- Movement threshold.
- Finger count.
- Gesture duration.
- Current input ownership.
- Application state.
- Keyboard visibility.
- Immersive-mode policy.

A gesture beginning inside an application's normal interactive region
must remain owned by that application for the entire sequence.

Do not intercept an application gesture halfway through merely because
the finger crosses into a system activation region.

Protect normal interactions including:

- Vertical and horizontal scrolling.
- Pull-to-refresh.
- Sliders.
- Maps.
- Text selection.
- Drag-and-drop.
- Drawing.
- Keyboard swiping.
- Gaming.
- Application-specific gestures.

Do not use an invisible fullscreen input-catching overlay.

The compositor must perform the necessary input arbitration or provide a
qualified mechanism for doing so.

Do not assume that cancelled touch sequences can be replayed
transparently to applications.

Where an edge strip must reserve input, make the reservation narrow,
predictable and configurable.

Document unavoidable edge conflicts and provide alternative navigation
mechanisms.

## 9. Universal application launcher

The application launcher should appear as an expandable contextual
surface using the same visual language as the Gesture Deck.

It should be accessible from:

- Desktop dock.
- Desktop search.
- Expanded Gesture Deck.
- Configurable keyboard shortcuts.

Display native Linux and Android applications in one unified application
collection.

Provide:

- Application search.
- Pinned applications.
- Running application indicators.
- Optional application categories.
- Optional subtle Android compatibility markers.
- Application context menus.

Android applications should not be relegated to an obligatory separate
Android launcher.

Opening an application from the launcher should:

1. Dismiss temporary shell surfaces.
2. Retract the desktop dock.
3. Focus the selected application.
4. Present it in its default screen-filling geometry.

Avoid unnecessary intermediate navigation screens.

Extend search to files, commands and system actions progressively as
those providers become available.

## 10. Workspace experience

Real compositor-managed workspaces remain a defining Materiux feature.

Workspaces represent independent collections of running applications, not
simulated QML pages or Android-style home-screen pages.

The initial example workspace configuration may include:

- Personal.
- Development.
- Media.
- Android.

These categories are illustrative and must be user-configurable.

Users should be able to rename, create, rearrange and remove workspaces
where supported.

Android applications must be permitted in ordinary workspaces.

Do not enforce a separate Android workspace.

### Workspace overview

Present workspaces as expressive preview cards arranged in a compact
two-column grid or another responsive layout.

Each card should display:

- Workspace name and number.
- Selected-state indicator.
- Representative application preview.
- Running application icons.
- Application count.

The overview should provide access to applications within the currently
selected workspace.

Selecting another workspace should restore its last focused application by
default.

If the workspace has no running applications, display its desktop
instead.

Allow users to configure whether workspace switching restores the
previous focused application, previous layout or desktop.

Do not treat returning to the desktop as terminating or suspending
applications.

Where compositor capabilities permit, support moving individual windows
between workspaces.

Track actual window identities rather than assuming that each application
has exactly one window.

## 11. Optional window management

Retain desktop-style window management as an advanced feature, not a
mandatory part of the smartphone experience.

Access window-management controls through:

- Gesture Deck.
- Application context menus.
- Workspace overview.
- Desktop configuration.

### Focused layout

The default layout.

One application occupies the available display without persistent shell
window decorations.

### Split layout

An optional layout allowing two applications to appear simultaneously.

Prefer top/bottom positioning in portrait orientation and side-by-side
positioning in landscape orientation.

Provide an adjustable divider only where supported and qualified.

### Floating layout

An optional desktop-style layout allowing overlapping application
windows.

Window decorations, move handles and resize controls should appear only
when floating mode is explicitly selected.

### Companion layout

A future optional mode allowing a secondary utility or application to
remain above the primary application.

Suitable for calculators, notes, media playback and compatible messaging
applications.

### Layout policy

New applications should open in focused mode by default.

Advanced layouts must result from explicit user intent unless the user
configures a different policy.

The prototype's split and floating views are conceptual previews rather
than proof of compositor support.

Unsupported layouts must be hidden or clearly unavailable in production.

## 12. Android application compatibility

Waydroid applications must be treated as first-class applications within
Materiux.

Modern Android applications are commonly designed around tall portrait
display geometries and may respond poorly to arbitrary window resizing.

Therefore, prioritise:

- Maximum practical portrait display area.
- Stable application geometry.
- Minimal shell-imposed insets.
- No persistent desktop taskbar.
- No unnecessary title bars.
- No automatic floating-window placement.

Temporary shell surfaces must overlay the Android application rather than
continuously changing its logical display dimensions.

Where necessary, provide per-application compatibility policies:

- Force focused mode.
- Preserve portrait orientation.
- Allow rotation.
- Disable split-screen.
- Disable floating windows.
- Preserve supported aspect ratio.
- Apply letterboxing when necessary.
- Configure immersive gesture behaviour.
- Assign a preferred workspace.

Respect application-specific minimum window sizes and orientation
constraints.

Do not assume all Android applications support arbitrary desktop window
geometries.

Where multiple individual Android windows are exposed through Waydroid,
integrate them into the same window-management model as native
applications.

Qualify actual Waydroid focus, keyboard, touch and resizing behaviour on
the target hardware.

## 13. Application back navigation

(Superseded in part by §7c, 2026-12-18, at the owner's request.)

Keep application-level back navigation separate from global Materiux
navigation.

Returning to the desktop must never accidentally invoke the application's
Back action.

Side edges belong to the application and to Android Back by default
(Revision 3.1, §7a); Materiux adds no global side-edge gesture. Qualify
Android's own Back through Waydroid first; where it is unavailable, send
`KEY_BACK` to the focused Waydroid window only, with accessible Back
controls as the fallback (Revision 3.2, §7b).

Native Linux applications should retain their own navigation semantics.

Do not implement a universal Back action by indiscriminately injecting
keyboard shortcuts.

Avoid interfering with applications that use horizontal edge gestures for
their own interface.

Provide configurable side-gesture behaviour and accessible alternatives.

## 14. System controls

Provide a separate modular system control centre.

It should be accessible through:

- Interactive status-area controls.
- Gesture Deck.
- An optional deliberate top-edge gesture.

Use expressive tiles with different sizes, rounded tonal surfaces and
state-dependent shape changes.

The default panel should include:

- Wi-Fi.
- Bluetooth.
- Cellular connectivity.
- Quiet mode.
- Appearance.
- Brightness.
- Volume.
- Media playback.
- Battery information.
- Notifications.
- Privacy indicators.

Active controls should visibly morph into more expressive highlighted
shapes rather than simply changing icon colour.

Keep the arrangement distinct from stock Android quick settings.

Allow users to enable, disable, reorder and resize control modules.

## 15. Material 3 Expressive visual identity

The interactive prototype establishes the initial Materiux visual
direction.

Preserve:

- Deep purple-toned backgrounds.
- Lavender primary accents.
- Soft pink tertiary accents.
- Tonal surface hierarchy.
- Organic and floral clock shapes.
- Rounded floating panels.
- Expressive pill-shaped indicators.
- Soft geometric application icon containers.
- Asymmetric modular widgets.
- Large, readable typography.
- Compact but comfortable spacing.

The reference dark palette includes:

| Role | Colour |
| --- | --- |
| Background | `#18151E` |
| Surface | `#25212E` |
| Raised surface | `#342D40` |
| Primary | `#D1BAFF` |
| Primary container | `#493779` |
| Tertiary | `#EFB6D2` |
| Muted text | `#BCB0CB` |

These are reference colours, not mandatory permanent theme values.

Implement semantic design tokens rather than hardcoding colours
throughout individual QML components.

Support wallpaper-derived dynamic colours and configurable palettes.

Provide light, dark, OLED and high-contrast variants.

Use Material 3 Expressive as a visual and interaction language, not as an
instruction to reproduce Google's mobile interface.

## 16. Animation and visual continuity

Animations should communicate changes in interface state.

Prioritise:

- Dock retraction and expansion.
- Dock-to-deck shape morphing.
- Shared application icon transitions.
- Workspace indicator morphing.
- Contextual panel expansion.
- Spring-based movement.
- Coordinated opacity transitions.
- Smooth focus indicators.

Prefer animating compositor-independent shell geometry where possible.

Actual application surface scaling, app-to-icon transitions and
synchronised compositor animations are optional enhancements requiring
appropriate compositor support.

Do not sacrifice input responsiveness, battery life or application
stability for decorative effects.

Provide reduced-motion and disabled-animation settings.

Avoid continuous blur, capture or expensive effects when they are not
necessary.

## 17. Accessibility and immersive interaction

Gesture navigation is the default, not the only permitted navigation
method.

Provide configurable alternatives including:

- Optional navigation buttons.
- Floating accessibility controls.
- Adjustable edge activation zones.
- Adjustable gesture thresholds.
- Haptic feedback.
- Reduced-motion transitions.
- One-handed interaction.
- Keyboard shortcuts.
- High-contrast themes.
- Configurable text and interface scaling.

For immersive applications, provide an optional two-stage exit gesture.

The first deliberate edge gesture reveals a system indicator, and the
second opens navigation.

Ensure the user always has a reliable way to leave an application.

Keyboard interaction must not trigger accidental shell navigation.

Avoid duplicate native and Android keyboards and qualify keyboard
geometry behaviour.

## 18. Desktop convergence

Retain three available computing profiles.

### Mobile

The default profile.

Focused applications, hidden application dock, gesture navigation and
contextual desktop functionality.

### Hybrid

Optional advanced window management, including floating, split and
companion layouts where supported.

Applications should still open focused by default unless otherwise
configured.

### Desktop

Optimised for larger displays, physical keyboards, mice and trackpads.

May provide persistent docks, traditional window decorations, horizontal
and vertical tiling, floating windows and desktop shortcuts.

Use responsive layouts and shared shell components rather than creating
three entirely unrelated interfaces.

Orientation changes alone must not unexpectedly force incompatible
Android applications into a desktop layout.

Qualify automatic display-based convergence before enabling it by
default.

## 19. Technical architecture

Implement the visual shell using Quickshell, Qt 6 and QML.

Use Rust for new external integration services where appropriate.

Prioritise Phoc as the initial compositor qualification candidate,
retaining Catacomb as an alternative until practical evaluation is
complete.

The compositor is responsible for:

- Actual window geometry.
- Application focus.
- Workspace management.
- Input arbitration.
- Secure session locking.
- Global gesture recognition.
- Supported application surface animations.

Quickshell is responsible for:

- Desktop presentation.
- Modular widgets.
- Dock rendering.
- Gesture Deck rendering.
- Application launcher.
- System panels.
- Workspace presentation.
- Design tokens.
- Shell-level animations.

Use standard Wayland protocols wherever practical.

Introduce narrowly scoped compositor adapters, native Qt extensions or
compositor-side extensions where necessary.

Use capability-aware feature exposure.

Do not simulate real window management by hiding and showing decorative
QML surfaces.

Do not emulate compositor capabilities that have not been verified.

## 20. Development priorities

### Phase A — Core visual shell

Implement:

- Material 3 Expressive design system.
- Responsive desktop dashboard.
- Floating desktop dock.
- Unified application launcher.
- Focused application launching.
- Minimal status area.

### Phase B — Gesture navigation

Implement and qualify:

- Bottom-edge gesture recognition.
- Touch ownership.
- Scrolling isolation.
- Application-to-desktop navigation.
- Gesture cancellation.
- Accessible navigation alternatives.

### Phase C — Contextual navigation

Implement:

- Compact contextual dock.
- Expanded Gesture Deck.
- Direct application switching.
- Universal application search.
- Contextual system controls.
- Overlay dismissal.

### Phase D — Workspaces

Implement and qualify:

- Real workspace enumeration.
- Numbered workspace indicators.
- Workspace overview.
- Last focused application restoration.
- Per-window state.
- Application previews.

### Phase E — Advanced hybrid functionality

Investigate and progressively implement:

- Split-screen.
- Floating windows.
- Companion windows.
- Advanced compositor animations.
- Desktop convergence.

### Phase F — Hardware and compatibility qualification

Test:

- Pixel 7 Pro touch behaviour.
- Native Wayland applications.
- Waydroid applications.
- Application scrolling.
- Keyboard interaction.
- Immersive applications.
- Rotation.
- Suspend and resume.
- Rendering performance.
- Battery consumption.
- Accessibility.

Do not delay the essential mobile experience merely because optional
advanced desktop features are not yet supported.

## 21. Mandatory acceptance criteria

The implementation must demonstrate that:

- Opening an application hides the desktop dock.
- Focused applications receive maximum practical usable screen area.
- Applications do not display unnecessary shell decorations.
- Ordinary scrolling never initiates global shell navigation.
- Bottom-edge gestures open the correct contextual navigation state.
- Side-edge gestures reach the application or Android Back, never
  Materiux; no gesture triggers both Android and Materiux navigation
  (Revision 3.1).
- Android applications have a working Back: native, targeted `KEY_BACK`,
  or accessible Back controls (Revision 3.2).
- Android applications fill both their host window and their Android
  activity area, without repeated Android display reconfiguration
  (Revision 3.2).
- The compact dock expands naturally into the Gesture Deck.
- Opening contextual overlays does not unnecessarily resize applications.
- Dismissing an overlay restores application interaction.
- Applications can be switched directly from the Gesture Deck.
- Returning to the desktop preserves running application state.
- Workspace switching restores the appropriate focused application or
  desktop.
- Native and Android applications appear in a unified launcher.
- Advanced layouts remain optional.
- Unsupported compositor features are not misrepresented.
- Accessible navigation alternatives remain available.

The interactive prototype shall be treated as the design target, not as
evidence that the underlying compositor or hardware already supports every
illustrated feature.

Preserve the prototype's visual identity and interaction hierarchy
throughout implementation.

Materiux must remain a distinctive custom Linux desktop environment whose
desktop functionality becomes available precisely when the user requests
it, without compromising the fullscreen smartphone experience.
