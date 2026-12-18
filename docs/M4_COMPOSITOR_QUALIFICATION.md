<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# M4 — Compositor qualification

Gates are pass/fail and come before any scoring (ROADMAP M4,
SHELL_UX_SPEC §19): rendering, touch, `ext-session-lock-v1` lock,
Waydroid basic apps, edge-gesture input arbitration. A compositor that
fails a gate is not scored. A lock may never be imitated with an ordinary
fullscreen surface.

## Test session on the phone (2026-12-17)

The M3 image plus, for this session only (not in the image):
- from Arch Linux ARM (signed): `phoc 0.59.0-1`, `quickshell 0.3.2-1`,
  Qt 6.12.1 (`qt6-wayland`, `qt6-svg`), `seatd`, `grim`, `wlr-randr`,
  `wayland-utils`, `libinput-tools`, `mesa-utils`, `vulkan-tools`, `foot`;
- our Mesa `1:26.3.2-1.1` (G710 entry and two Panthor patches) from CI
  run 50125668852, unsigned, installed with a one-transaction
  `LocalFileSigLevel = Optional` override. Stock ALARM Mesa 26.3.2-1 could
  not create a screen on the GPU ("DRI2: failed to create screen").

Phoc ran as root under `seatd-launch` with `scale=3.5`, Xwayland off.

## Phoc 0.59.0

| Gate / check | Result | Evidence |
| --- | --- | --- |
| GPU | pass | `eglinfo`: "Mali-G710 MC7 (Panfrost)", OpenGL ES 3.1 Mesa 26.3.2…materiux1; `vulkaninfo`: panvk, Vulkan 1.4.363 |
| Rendering | pass | DSI-1 1440x3120 at 120 Hz (60 Hz offered); Phoc maps our `libgallium` and holds `renderD128` (render) and `card2` (gs-decon scan-out); `grim` screenshots of a terminal and of the shell preview; no Panthor or display errors in `dmesg` |
| A Qt Quick client | pass | the shell preview (`qml`, Gesture Deck scene) through `libqt-plugin-wayland-egl` on the GPU; renders as the off-screen previews do. The off-screen previews' clip artifact (a scrolled-out icon drawn past the deck's edge) is **absent** on the GPU: a software-renderer issue |
| Touch | partial | libinput sees "Synaptics TouchComm Touchscreen" (capability touch) and gpio-keys; no touch exercised |
| `ext-session-lock-v1` | **fail** | not among Phoc's 61 advertised globals (`wayland-info`); Phosh locks through `phosh_private`, which a Quickshell lock screen can't use |
| Waydroid basic apps | not run | |
| Edge-gesture arbitration | not run | |

Protocols that matter later, present in Phoc: `zwlr_layer_shell_v1`
(Quickshell's panels), `zwlr_foreign_toplevel_manager_v1` and
`ext_foreign_toplevel_list_v1` (window lists), `zwp_virtual_keyboard_manager_v1`
(SHELL_UX_SPEC §7b's Back route, still to be qualified),
`zwp_input_method_manager_v2`, `zwlr_screencopy_manager_v1`,
`wp_fractional_scale_manager_v1`, `ext_idle_notifier_v1`.

**Verdict:** Phoc fails the lock gate and is not scored. Taking it further
would need session-lock support added to Phoc (upstream work) or a
different lock path that is still a real compositor lock. Next: Catacomb,
built from upstream source (not in Arch Linux ARM; ADR-0002 names the
package `catacomb`).

## Catacomb: source prequalification (2026-12-17)

**Source.** Correction (same day): the GitHub repository is **archived**
("Moved to SourceHut") and names `https://git.sr.ht/~undeadleech/catacomb`
as upstream; the SourceHut paths first tried (`~chrisduerr`,
`~catacombing`) were wrong. SourceHut has the same `v1.5.0` commit and
continues past it: v1.6.0 (2026-07-12), v1.7.0 (2026-10-18), **v1.7.1**
(2026-10-29, latest release) and `master` at `bc44730a` (2026-12-05), 23
commits after v1.5.0: Smithay and dependency updates, wvkbd as the
default virtual keyboard, a fix for the virtual keyboard disturbing the
libinput keymap and modifiers, popup positioning, ext-data-control. The
session-lock handler is unchanged in substance (`catacomb.rs:749` in
v1.7.1). The baseline below stays **v1.5.0** (already pinned and built);
moving to v1.7.1 is a deliberate later choice, to be recorded with its
own checksum. Pinned: tag **v1.5.0**, commit
`d7163b5bae196d4673a3fbd56b8c0900c612ce3f` (2026-04-16, HEAD of the
default branch on the day), GitHub archive SHA-256
`61e67b2963d6079a18a753afdee6673d349b9a6960933ad4573bc68590beb379`.
GPL-3.0-only, Rust 2024 edition, `rust-version` 1.92 (ALARM has 1.100.1).
`Cargo.lock` pins 243 packages; Smithay is a git dependency at
`dba255cd18c1a808c85a1d1144ad48e0b3f44b8f`. Smithay features used: DRM,
GBM, libinput, udev, libseat sessions, the GL renderer.

**Smithay offers, Catacomb wires up.** Smithay is a library: a protocol
exists in a Catacomb session only if Catacomb creates its global and
implements the handler. The table says which.

| Point | Smithay | Catacomb v1.5.0 |
| --- | --- | --- |
| `ext-session-lock-v1` | protocol plumbing (`session_lock`) | **implemented** (`SessionLockHandler`, `catacomb.rs:754`): see below |
| `wlr-layer-shell` | yes | implemented (`WlrLayerShellState`, `layer.rs`); overlay layers are not drawn while locked |
| Foreign toplevels: enumeration | `ext-foreign-toplevel-list-v1` | implemented (list only) |
| Foreign toplevels: activation | not in Smithay as a ready handler (`wlr-foreign-toplevel-management` absent) | **absent**: no protocol and no IPC command focuses a given window |
| Application image capture | `ext-image-copy-capture-v1`, capture sources | implemented: output and **toplevel** capture sources, plus its own `zwlr_screencopy_manager_v1` (`src/protocols/screencopy`) |
| Input method, virtual keyboard | `input-method-v2`, `text-input-v3`, `virtual-keyboard-v1` | all three implemented; IPC keys to enable, disable or auto the virtual keyboard |
| Output management, rotation | `xdg-output`; no `wlr-output-management` | xdg-output only. Rotation is Catacomb's own: accelerometer through udev or `net.hadess.SensorProxy` (our phone runs `omamobile-sensor-proxy` under that name), and `catacomb msg orientation` to lock or unlock it. Scale through IPC |
| Workspaces | — | "layouts": each holds one or two windows (primary, secondary), cycled in its overview. No named workspaces and nothing an external shell can drive |
| Fullscreen-first | — | yes: every window fills the screen (or half of it in a two-window layout); `xdg_toplevel` fullscreen honoured; no floating windows |
| Global touch gestures | — | the built-in bottom handle (overview, leave fullscreen) plus user gestures bound through IPC (`bind-gesture`: start and end sector, app-ID regex, a program or a key to send) |
| External shell IPC | — | a Unix socket in `$XDG_RUNTIME_DIR` (the user's 0700 directory) with **configuration** messages: orientation, scale, gesture and key bindings, keyboard layout, DPMS, cursor, gesture-handle height, deadzones. No window, focus or workspace commands, no events out |

**The lock, read in the source.**
- `lock()` switches the view to `Lock(None)` and keeps the confirmation.
  `ext_session_lock_v1.locked` is sent only after the next frame that
  actually rendered (`catacomb.rs:474`). A lock view without a surface
  draws nothing: no application, no layer surface, no overlay.
- `set_view` refuses any change away from `Lock` (`windows/mod.rs:1376`);
  only `unlock()` leaves it. Handle gestures do nothing in the lock view.
  Touch reaches only the lock surface (`surface_at`).
- `unlock()` is called by Smithay only for `unlock_and_destroy` on a
  locked lock object (`session_lock/lock.rs:110`). A plain `destroy`
  while locked is a protocol error, and no handler runs when the lock
  client disconnects: the session **stays locked** (fail closed). A new
  lock client can take over: Smithay accepts `lock` again, and
  `set_lock_surface` puts the new surface into the existing lock view.
- Findings to keep: (1) any client may take the lock (the filter accepts
  every client), and a second `lock` while a live client holds it is
  confirmed rather than refused with `finished`, as the protocol asks;
  (2) **user gestures bound through IPC still run their program while
  locked** (`matching_gestures` doesn't look at the lock view). Materiux
  must bind no such gesture, or the compositor must ignore them while
  locked (a small patch, and a candidate for upstream). Neither lets a
  client unlock.
- Not settled by reading: what a dead client's last lock buffer looks
  like on screen. Physical test.

**Delegating navigation to Materiux (Revision 3.2 stays authoritative).**
- The built-in handle can be turned off: `catacomb msg gesture-handle
  --height 0` (with no bottom deadzone) leaves no handle strip, so no
  touch starts a handle gesture and the overview can't be opened by
  touch. The Materiux edge zone, Gesture Deck and dock then live in a
  Quickshell layer surface; touches on it go to that client, not to
  applications, which is the arbitration the spec asks for.
- What Materiux can't do through Catacomb v1.5.0 as it stands: focus a
  given window from the Gesture Deck, launcher or workspace overview
  (no activation protocol or IPC), drive Catacomb's layouts as the
  spec's workspaces, or get window events except through the
  foreign-toplevel list. Without one of these the deck could list
  windows but not switch to them. Catacomb's own overview would be the
  only way to switch, which makes two navigation systems and is
  excluded.
- Smallest change that closes it: `wlr-foreign-toplevel-management`
  (activate, close, fullscreen; the protocol Quickshell's toplevel
  manager already uses) added to Catacomb, a patch we carry and offer
  upstream. Workspaces as the spec means them (§10) are a larger
  question for later in M4.

**Verdict.** Catacomb passes the source prequalification for the
mandatory lock gate: compositor-enforced and, as written, fail closed.
It is not a drop-in for the Materiux shell: window activation is
missing. Next: build the pinned source and run the physical
qualification, which decides the gates; the activation patch is scoped
separately and does not change any gate. If a physical gate fails, Sway
is evaluated as the reference and fallback before any larger fork.

## Patched Mesa: what is qualified, and what production needs first

The GPU results above (and the Phoc rendering results, which stand on
their own whatever is decided about Phoc) were measured with exactly
this package:

| | |
| --- | --- |
| Package | `mesa 1:26.3.2-1.1` (with `vulkan-panfrost`, `vulkan-mesa-implicit-layers` from the same build), `hardware/omamobile/packages/mesa` |
| Upstream | Mesa 26.3.2, `https://archive.mesa3d.org/mesa-26.3.2.tar.xz`, SHA-256 `a517285df253e605b5f5cb3ed600c2b2d44540e32ce46aa118d244bec89b103d`, checked against its `.sig` (six release keys kept in `keys/pgp/`) |
| Patches (SHA-256) | `0001-panfrost-add-Mali-G710-to-the-model-table.patch` `e9ec7377…cd47cb`; `0002-panfrost-don-t-make-image-BOs-private-on-panthor.patch` `f064ce85…dc9adecb8`; `0004-panfrost-add-Mali-G78-to-the-model-table.patch` `0a350ac8…644edb` |
| Configuration | ALARM's 26.3.2-1 PKGBUILD with `gallium-drivers=panfrost,llvmpipe,softpipe,zink`, `vulkan-drivers=panfrost`, `vulkan-layers=device-select`, rusticl off, `gles1` off, `b_ndebug=true` (full list in the PKGBUILD) |
| Build | CI run 50125668852, `packages` job; `.BUILDINFO` `pkgbuild_sha256sum 9f019fdb…0d904b9`; package SHA-256 `cc83ab38…42b0034bd2583` |
| Evidence | this phone, 2026-12-17: Panfrost GLES 3.1 and PanVK Vulkan 1.4 on the Mali-G710 MC7; Phoc and a Qt Quick client rendering through it at 1440x3120@120; no Panthor errors. Stock ALARM `mesa 1:26.3.2-1` could not create a screen on the same GPU |

Before patched Mesa goes into a production image, each of these is
needed, and none is done:
- **Reproducible packaging:** build it twice (CI and the PC builder) and
  compare; explain every difference, as was done for the kernel.
- **Signing:** the `[materiux]` repository signed after the owner's key
  ceremony, so devices install it with `SigLevel = Required`. Until then
  test installs on the phone use a one-transaction config passed with
  `--config` (a copy of `pacman.conf` with `LocalFileSigLevel = Optional`).
  Correction: until 2026-12-17 the phone's own `pacman.conf`, and the
  image's, kept Arch's default `LocalFileSigLevel = Optional`, which
  installs any unsigned package file. Both now say `Required` (the image
  build checks it); `pacman -U` of an unsigned file is refused on the
  phone ("package missing required signature"), and the override still
  works for one transaction.
- **Upgrade compatibility:** `1.1` sorts above ALARM's `26.3.2-1` but
  below any later ALARM release, so a plain `pacman -Syu` after ALARM's
  next Mesa would replace ours with one that can't drive this GPU. The
  signed `[materiux]` repository has to follow each ALARM Mesa release
  promptly (rebase the patches, `pkgrel N.1`) or hold Mesa until it does;
  the choice goes in ADR-0002. On the test phone today nothing guards
  against this.
- **Rollback:** the previous package stays in the pacman cache; rollback
  is `pacman -U` of it, or of ALARM's package, which leaves the GPU
  without acceleration (software rendering) but the system bootable and
  reachable over SSH (the M3 headless state). To test once on the phone.

## Sway 1.12 (reference and fallback), physical (2026-12-17)

`sway 1:1.12-4` with `wlroots0.20 0.20.2-1` from Arch Linux ARM, run as
the owner's user `meliko` (not root) through `seatd` (the user in group
`seat`), config: `workspace_layout tabbed`, no borders or title bars,
scale 3.5, Xwayland off, **no bindings at all**.

| Check | Result | Evidence |
| --- | --- | --- |
| Rendering, unprivileged | pass | DSI-1 1440x3120@120; Sway maps our `libgallium` and holds `renderD128` and `card2` |
| Protocols | — | 59 globals, among them `ext_session_lock_manager_v1`, `ext_workspace_manager_v1`, `zwlr_foreign_toplevel_manager_v1`, `ext_foreign_toplevel_list_v1`, `ext_foreign_toplevel_image_capture_source_manager_v1`, `ext_image_copy_capture_manager_v1`, `zwlr_layer_shell_v1`, `zwp_input_method_manager_v2`, `zwp_text_input_manager_v3`, `zwp_virtual_keyboard_manager_v1`, `zwlr_output_manager_v1`, `wp_security_context_manager_v1`; plus the Sway IPC socket |
| Lock: exclusive ownership | pass | with a Quickshell `WlSessionLock` holding the lock: `swaylock` refused ("Failed to lock session -- is another lockscreen running?"); a second Quickshell lock client never became secure (`secure: false`) and its unlock changed nothing (screen capture identical) |
| Lock: fail closed | pass | the lock client killed (`SIGKILL`) and, separately, terminated (`SIGTERM`): the output turned solid red, no application content, in both cases |
| Lock: recovery after a failed lock client | **finding** | a new ordinary client of the same user took the lock (`secure: true`) and unlocked without any authentication; the application content returned. Any program running as the user can therefore kill the lock client and then unlock |
| Lock: capture privacy (whole output) | pass | `grim` as the user while locked: the lock surface only |
| Lock: capture privacy (one window) | **FAIL** | the identifier from `swaymsg -t get_tree` (`foreign_toplevel_identifier`), then `grim -T` as the user while locked: the full window content (same 7700-byte image as unlocked) |
| Lock: suspend and resume | pass (captures) | locked, `rtcwake -m freeze -s 15` (s2idle, `suspend_stats` success 0 → 1): first capture after resume black, then the lock surface; the app never appeared. Compositor captures, not the panel itself: a flash on the panel is not ruled out without a camera or a watcher |
| Touch, keyboard isolation while locked | not tested | needs a person at the phone |
| Edge strip (layer shell) | pass (geometry) | a Quickshell `PanelWindow` on the overlay layer, bottom anchored, 15 px, `exclusiveZone: 0`: the application's rectangle was 411x887 at (0,4) before and after the strip appeared (no layout space taken); the strip draws over the bottom edge only. Whether touches outside it reach the application needs a person at the phone |
| Gestures | — | Sway has no built-in touch navigation, so nothing competes with the Materiux edge strip; touch bindings exist only if configured |

**The recovery finding applies to the protocol as compositors implement
it, not to Sway alone:** Catacomb's source does the same (Smithay accepts
a new lock after the old client dies, `set_lock_surface` installs it).
Resolving it is Materiux's job whichever compositor is chosen: only the
Materiux lock client may hold the lock global (a compositor policy: a
filter on the global, e.g. by a dedicated socket or a security context
for every other client), and the lock client must be out of reach of
ordinary user programs (its own user or a systemd-supervised unit that
restarts it into the lock). Until then no Materiux lock screen is
exposed as production.

## Window management Materiux needs, and who provides it

From SHELL_UX_SPEC §9-§11 and the prototype (Gesture Deck strip,
launcher, workspace overview, layouts). "Standard" means a Wayland
protocol Quickshell or a small Materiux client can speak; the shell
reaches every row through one Materiux window-management interface with
capability flags, never through compositor internals.

| Capability | Standard protocol | Sway 1.12 | Catacomb v1.5.0 | Phoc 0.59 |
| --- | --- | --- | --- | --- |
| Enumerate windows (app ID, title) | `ext-foreign-toplevel-list-v1`, `wlr-foreign-toplevel-management` | both | list only | both |
| Stable window identity | `ext-foreign-toplevel-list` identifier | yes | yes | yes |
| Focus / activate | `wlr-foreign-toplevel-management` | yes | **missing protocol** | yes |
| Close | same | yes | **missing protocol** | yes |
| State events (activated, fullscreen, closed) | same, plus `ext` list closed | yes | closed only | yes |
| Show the desktop (no window in front) | none standard (`set_minimized` exists, Sway ignores it) | via IPC: an empty workspace | **missing function** for an outside shell | not checked |
| Workspaces: list, activate, events | `ext-workspace-v1` | yes | **missing**: layouts aren't workspaces and aren't exposed | no |
| Which windows are in which workspace | **no standard protocol** | Sway IPC (`get_tree`, window events) | missing | n/a |
| Move a window to a workspace | **no standard protocol** | Sway IPC (`move container to workspace`) | missing | n/a |
| Window thumbnails | `ext-image-copy-capture` with a toplevel source | yes | yes | no toplevel source |
| Fullscreen-first placement | policy | config (`tabbed`, no decorations) | built in | built in |
| Split, floating (§11, optional) | none standard | IPC | two-window layouts, not controllable | no |
| Output, rotation, scale | `wlr-output-management` | yes | IPC only | yes |

So adding `wlr-foreign-toplevel-management` to Catacomb would close focus,
close and state events, but workspaces, membership, movement and "show
the desktop" would still be missing compositor functions, not protocols:
a significant fork. On Sway, everything above exists today: the gaps in
standard protocols (membership, movement) are covered by Sway's
documented, versioned IPC behind the same Materiux interface.

## Catacomb v1.5.0, physical (2026-12-17)

Our package `catacomb 1.5.0-1` (built from the pinned commit), run as
`meliko` through `seatd`, no `initrc`.

| Check | Result | Evidence |
| --- | --- | --- |
| Rendering, unprivileged | pass | our `libgallium` on `renderD128` and `card2`; output scale 4 chosen by Catacomb (PPI 512) |
| Lock: exclusive ownership | **FAIL (mandatory gate)** | with our Quickshell lock client holding the lock and still running, a second ordinary client got `secure: true`, unlocked, and the output showed the application again. `swaylock` was likewise accepted as a second locker. Any program of the user can unlock a live lock without authentication |
| Lock: fail closed | pass | lock client killed (`SIGKILL`), no other locker: the last lock frame stays |
| Lock: recovery | finding | as on Sway: a new ordinary client takes the dead lock and unlocks |
| Lock: capture privacy (one window) | not tested | no tool prints Catacomb's toplevel identifiers (no IPC for windows) |
| Handle at zero height + edge strip | pass (geometry) | `catacomb msg gesture-handle --height 0`: the application fills the screen (the handle bar is gone); the 15 px strip draws over the bottom edge |
| Memory | 110 MB RSS (one client) | |

**Verdict for Catacomb as it is:** it fails the exclusive-ownership gate,
the case you asked to check, and it misses window activation, workspaces
and desktop restoration. Fixing it means a significant fork. Not selected.

## MangoWM 0.19.15, source and physical (2026-12-17)

`mangowm 0.19.15-1` from Arch Linux ARM `[extra]`, signed (with
`scenefx 0.5-1`); upstream `https://github.com/mangowm/mango`, tag
`0.19.15` = `ab8446d94bd64960a7b5f991c01e11e1869bd353` (upstream is at
0.19.17 and later). GPL-3.0 with dwl/dwm/sway/tinywl notices. Built on
wlroots 0.20, like Sway.

**Source (tag 0.19.15).**
- **Protocols created:** `ext-session-lock-v1`, layer shell,
  `wlr-foreign-toplevel-management`, `ext-foreign-toplevel-list`, toplevel
  and output image capture plus `wlr-screencopy`, input-method-v2,
  text-input-v3, virtual keyboard, `wlr-output-management`,
  `ext-workspace-v1`, xdg-activation, presentation time, DRM syncobj.
- **Not created:** `wp_security_context_v1`. Sway has it.
- **Lock** (`src/manage/misc.c`):
  - A new lock while one is held is destroyed, so the lock is exclusive.
  - When the lock client dies, the session stays locked behind an opaque
    `locked_bg` rectangle.
  - `locked` is sent as soon as the lock is set up, not after a blanked
    frame has been presented.
  - `allow_lock_transparent=1` would show the windows under the lock. It
    defaults to 0 and Materiux must keep it at 0.
  - Key bindings flagged for lock still run while locked.
  - IPC `dispatch` is not gated on the lock.
- **Touch** (`src/input/touch.c`): the surface under the first touch
  point owns the whole sequence, and later motion goes to it even outside
  its bounds. That is what the edge strip needs. `gesturebind` is for
  touchpads only, there are no built-in touch gestures, and hot corners
  are off (`enable_hotarea=0`).
- **IPC** (`mmsg`): JSON. It can list clients (ID, toplevel identifier,
  app ID, tags, focus, geometry), list tags and layers, run any bindable
  function on a chosen client, and watch clients, tags and monitors.

**Physical, as `meliko`.** The config used: monocle on every tag, no
borders, gaps, radius, blur, shadows, animations or bindings, and
`monocle_tab_mode=0`.

| Check | Result | Evidence |
| --- | --- | --- |
| Rendering | pass, with errors | 1440x3120@120 on our `libgallium`. scenefx logs `DRM_IOCTL_MODE_CREATE_DUMB failed: Cannot allocate memory` / "Failed to create effect framebuffers" on frames it draws, effects off. Correction: an earlier version said "even idle"; the controlled rerun below shows no new errors while nothing is drawn (6 → 6 over 60 s) and growth only with drawing. Cause found below |
| Lock: exclusive ownership | pass | `swaylock` refused; a second Quickshell lock never became secure, and its unlock changed nothing |
| Lock: fail closed | pass | lock client killed: the screen goes dark grey (`locked_bg`), with no content |
| Lock: recovery | finding | as on Sway: a new ordinary client takes the dead lock and unlocks |
| Lock: capture (whole output) | pass | lock surface only |
| Lock: capture (one window) | **FAIL** | `grim -T` with the `mmsg` identifier, while locked: the full window content |
| Lock: IPC while locked | finding | `mmsg dispatch spawn,…` ran a command, and `view,2` switched tags; the output stayed locked |
| Lock: suspend and resume | pass (captures) | s2idle 15 s: first capture the dark background, then the lock surface |
| Monocle, borderless, gapless | pass | each window 411x891 at (0,0) (logical, scale 3.5). The default `monocle_tab_mode=1` adds a tab bar and shrinks windows to 858 when two share a tag; `monocle_tab_mode=0` keeps 891 |
| `mmsg` prototype | pass | enumerate (`get all-clients`); activate (`focusid client,N`); move to a workspace (`tagsilent,2 client,N`); switch (`view,2`); membership (`tags` per client); desktop (`view,4`, an empty tag); layout (`setlayout,tile` / `monocle`); events (`watch all-clients`: 23 updates in the run) |
| Edge strip | pass (geometry) | layer `materiux-edge` on the overlay layer; windows stay 411x891 with it |
| Memory | 99 MB RSS (two clients) | |

## Shared lock findings and what Materiux must add

The same gaps showed on every compositor tested:

1. **Dead-lock takeover.** Any client of the user can take a dead lock
   and unlock it.
2. **Window capture while locked.** Any client can capture a window's
   content through `ext-foreign-toplevel-image-capture` (seen on Sway and
   MangoWM; Catacomb not tested).

These are compositor policies, not protocol bugs, so Materiux has to add
them itself. The production lock gate requires:
- Only the Materiux lock client may bind `ext_session_lock_manager_v1`,
  capture and IPC: a separate socket or a security context for everything
  else. Sway has `wp_security_context_v1`; MangoWM would need a patch.
- Capture of windows and outputs is refused while locked.
- The lock client is supervised outside the reach of user programs.
- IPC that changes state is refused while locked, or is limited to the
  Materiux shell.

Still untested on every compositor:
- touch and keyboard isolation while locked;
- whether the panel shows a frame at resume;
- presentation-timed `locked`.

Each of these needs a person at the phone or a camera.

## Comparison so far

| | Sway 1.12 | MangoWM 0.19.15 | Catacomb 1.5.0 | Phoc 0.59 |
| --- | --- | --- | --- | --- |
| Session lock present | yes | yes | yes | **no** |
| Exclusive lock | pass | pass | **FAIL** | n/a |
| Window and workspace control | IPC + protocols, complete | IPC + protocols, complete | list only | protocols, no workspaces |
| Fullscreen-first | tabbed, borderless | monocle, tabs off | built in | built in |
| Native touch gestures to disable | none | none (touchpad only) | handle, can be set to 0 | yes |
| Security context for clients | yes | no | no | not checked |
| Renderer on this GPU | clean | errors from scenefx | clean | clean |
| Memory | not measured | 99 MB | 110 MB | not measured |
| Packaging | signed ALARM | signed ALARM | ours (Rust, pinned) | signed ALARM |

**Still to measure:** GPU usage, frame pacing and battery draw, all to be
compared under the same load. Touch, scrolling isolation, rotation, the
on-screen keyboard and Waydroid all need someone at the phone.

**Where this points (no selection yet):** Sway and MangoWM both pass the
mandatory exclusive-lock gate and offer the full window-management set
through IPC, with no fork. Sway is ahead on client isolation
(`wp_security_context_v1`) and a clean renderer. MangoWM is ahead on the
mobile-shaped defaults (monocle, per-tag layouts, the touch-sequence
ownership the strip needs) and has the richer event IPC. Before choosing:
explain the scenefx allocation errors, and run the attended touch,
Waydroid and resource tests on both.

## MangoWM wl-only: SceneFX removed (2026-12-17)

**Source.** Branch `wl-only` at **`a9ee2fb8e04d861f1b1fbf54850cad6084796c36`**
(2026-12-17, "bump version to 0.19.17"), archive SHA-256
`48b3356d…ee14acc`. It is a long-lived branch kept alongside `main`:
against the `0.19.17` tag (`4db4d714`) it differs in 45 files (+237,
−1349), which is the SceneFX removal (blur, shadows, rounded corners and
their options). Everything this qualification uses is present, unchanged:
session lock (`src/manage/misc.c`, identical lock code), layer shell, both
foreign-toplevel protocols, image capture, input-method, virtual keyboard,
output management, `ext-workspace`, `mmsg` (`focusid`, `watch`), monocle
and `monocle_tab_mode`. The config keys it no longer knows are
`border_radius`, `monocle_no_radius`, `blur`, `blur_layer` and `shadows`.
An unknown key makes MangoWM show a `mangonag` error bar, which reserves
116 px and shrank windows to 775 px. So the test config is split:
`tests/m4/mango/config.conf` (common) and `config-scenefx.conf` (common
plus the SceneFX keys, all off).

**Packages** (PC arm64 builder, `tools/build-packages`, 298 s for both,
`tools/check-built-packages` ok). Each installs under `/opt/<name>`, beside
ALARM's signed `mangowm`, and is installed only with the one-transaction
override:
- `packages/mangowm-wlonly`, 0.19.17-1: the wl-only commit above. Package
  SHA-256 `cead63b5…a5bec`.
- `packages/mangowm-scenefx-control`, 0.19.17-1: the `0.19.17` tag with
  SceneFX, the **control**. Archive SHA-256 `86108cdf…26a6d8e82`, package
  SHA-256 `a5b9f2b5…a62a5bec`.

Upstream's `meson.build` fails when `sysconfdir` is inside the prefix (it
calls `.length()` on a string), so the packages use `/etc/<name>`.

**Isolating the cause.** All three builds link the same
`/usr/lib/libwlroots-0.20.so` (ALARM `wlroots0.20 0.20.2-1`) and run with
the same Mesa, config and suite (`tests/m4/mango-suite.sh`). That gives
two comparisons:
- wl-only against the control: same version and wlroots, SceneFX alone
  differs.
- The control against ALARM's 0.19.15: SceneFX in both, MangoWM
  0.19.15 → 0.19.17 differs.

| Build | SceneFX | Errors, start → 60 s idle → end of suite | RSS start / end | Config errors |
| --- | --- | --- | --- | --- |
| ALARM 0.19.15 | 0.5 | 6 → 6 → 228 | 75 / 81 MB | 0 |
| control 0.19.17 | 0.5 | 6 → 6 → 237 | 75 / 80 MB | 0 |
| wl-only 0.19.17 | none | **0 → 0 → 0** | 67 / 71 MB | 0 |

The errors follow SceneFX, not the MangoWM version or wlroots.

**Cause, established.**
1. On every render pass, SceneFX 0.5 (`render/fx_renderer/fx_pass.c`
   `fx_render_pass_init_offscreen_buffers`) allocates five full-output
   buffers (blur, two effect buffers, two optimised-blur buffers). It
   takes them from `output->allocator`, the output's scanout allocator,
   although they are only ever drawn into.
2. Here that allocator is GBM on `card2` (`gs-decon`). Mesa's kmsro turns
   those allocations into dumb buffers, which `gs-decon` takes with
   `drm_gem_dma` from `display_pool`: reusable CMA, `size 0x05c00000` =
   92 MiB.
3. Measured with no compositor running (`DRM_IOCTL_MODE_CREATE_DUMB`,
   1440x3120x32, 17,973,248 bytes each): **4 buffers fit; the 5th fails
   with `ENOMEM`**.
4. With the compositor's own scanout buffers in the pool, SceneFX's set
   of five can never be complete. One allocation fails, SceneFX frees the
   others (`fx_offscreen_buffers_destroy`) and starts again on the next
   frame. Hence one burst of errors per drawn frame, and none while idle.

Not a Mesa or GPU fault, and not to be silenced. Fixes, in order of
preference:
- use wl-only;
- have SceneFX allocate from the renderer's allocator (an upstream
  change);
- enlarge `display_pool` (a kernel DTS decision with its own memory
  cost).

This is the **measured limit for full-resolution (1440x3120, 32 bpp)
dumb-buffer allocation on `card2` under the current `gs-decon` driver and
device-tree configuration** (`display_pool`, 92 MiB reusable CMA). It is
not a GPU allocation limit: Panthor allocates render buffers on
`renderD128` from ordinary memory, outside this pool. It does bound
scanout buffers, though: a compositor's swapchain, a second output or a
rotation reallocation all have to fit in it.

**Suite results.** Same tests as 0.19.15, as the user `meliko`:

| Check | wl-only | control | ALARM 0.19.15 |
| --- | --- | --- | --- |
| Rendering on our Mesa | pass, no errors | errors | errors |
| Monocle, two windows | 411x891 at (0,0), stable | same | same |
| mmsg: enumerate, `focusid`, `tagsilent`, `view`, membership, empty-tag desktop, `setlayout`, `watch` | pass (34 events) | pass | pass |
| Edge strip | windows unchanged | same | same |
| Exclusive lock (`swaylock` refused, second client not secure) | pass | pass | pass |
| Fail closed after `SIGKILL` | pass (dark background) | pass | pass |
| Takeover of a dead lock | **finding**: any client | same | same |
| One-window capture while locked | **FAIL** | FAIL | FAIL |
| `mmsg dispatch spawn` while locked | runs | runs | runs |
| Synthetic keys (`wtype 4711`) while locked | **reach the lock surface** | not run | not run |
| Suspend while locked | pass in the first run (dark, then lock surface) | **not valid**, see below | **not valid** |

**Wi-Fi breaks after repeated s2idle (hardware finding).**
- The third `rtcwake -m freeze` of the day (21:52) left brcmfmac failing
  every command with `-5` and then `-12`. Wi-Fi dropped ("ssid not
  found"), and every later suspend aborted
  (`brcmfmac 0000:01:00.0: pci_pm_suspend returns -12`).
- The suspend lines in the second wl-only run, the control and the ALARM
  runs are therefore **not** results, since no suspend happened.
- `modprobe -r brcmfmac; modprobe brcmfmac` restored Wi-Fi.
- This belongs to the suspend work (SUSPEND-PLAN), not to the compositor.

## Session-lock compliance

| Requirement | Sway 1.12 | MangoWM (all builds) | Catacomb 1.5.0 |
| --- | --- | --- | --- |
| `locked` only after a locked frame was presented on all outputs (protocol: "must not be sent until a new 'locked' frame has been presented on all outputs") | **no**: `sway/lock.c:301` sends it in the new-lock handler | **no**: `misc.c` sends it in the new-lock handler, beside enabling `locked_bg` | yes (source: after a rendered frame) |
| No transparent lock | no such option | `allow_lock_transparent` must stay 0 (Materiux config sets it) | no such option |
| Exclusive lock | pass | pass | **fail** |
| Fail closed | pass | pass | pass |
| Authorised recovery after a crash | no: any client takes over ("Replacing abandoned lock") | no | no |
| New capture refused while locked | no (one-window capture served) | no | not tested |
| Existing capture sessions cancelled at lock | not handled in source; not tested (no persistent capture tool on the phone) | not handled (`handle_new_foreign_toplevel_capture_request` has no lock check) | not tested |
| Synthetic input refused while locked | no (`wtype` reaches the lock) | no | not tested |
| IPC state changes refused while locked | not tested | no (`spawn`, `view` run) | n/a (no window IPC) |

No compositor tested meets the lock gate unchanged. Each "no" above is a
patch Materiux needs whichever compositor is chosen. The production lock
screen stays unexposed until they are made and tested.

## Threat model

Three attackers, kept apart because the defences differ.

1. **Physical access to a locked phone, no code running.** The person
   holds the phone, can press buttons, touch, plug USB, and suspend or
   resume it. Defended by the lock itself:
   - the session is exclusive and fails closed;
   - `locked` is sent only after presentation;
   - nothing is shown at resume;
   - touch and keys reach only the lock surface;
   - no gesture, hot-corner or button binding changes state;
   - USB exposes nothing (no SSH or ADB-like service on the lock path);
   - unlocking requires the owner's credential with rate limiting.
2. **An untrusted graphical application.** Code the owner installed (a
   Flatpak, a Waydroid app, a downloaded binary run in a sandbox). It may
   speak Wayland and nothing else Materiux grants. Defended by:
   - connecting it only through a **restricted Wayland connection**
     (`wp_security_context_v1` or a compositor-created socket) that
     offers ordinary globals only;
   - keeping it from reaching the unrestricted socket or the compositor
     IPC socket. Its sandbox has no access to `$XDG_RUNTIME_DIR` beyond
     the restricted socket.
3. **An unrestricted process with the owner's UID.** For example a
   terminal command, or a compromised unsandboxed program. It can:
   - connect to the main Wayland socket and the IPC socket;
   - signal, and, under the current Yama setting `ptrace_scope=1`,
     not ptrace any process it didn't start, though it can kill any of
     them;
   - read the owner's files.

   **It cannot be fully defended against inside the session.** Every
   Wayland and IPC control is reachable to it. So the lock must not
   depend on processes it can reach. The trusted services run under their
   own UIDs; the compositor gives privileged globals only to connections
   it created for those services; and a dead lock is recovered only by
   the service that owns it.

`wp_security_context_v1` does **not** by itself protect anything:
- It marks connections that arrive through a security-context listener
  socket, which a sandbox engine sets up. Every client of the main
  `wayland-N` socket is still unrestricted.
- The compositor's IPC socket (`sway-ipc.*.sock`, `mango-*.sock`) is
  outside Wayland and unaffected.
- So it only protects against attacker 2, and only if the sandbox hides
  the main sockets.

## Privileges by function (design, not implemented)

Each trusted part gets its own Wayland connection, created by the
compositor (or a launcher it trusts) and handed over as a file
descriptor (`WAYLAND_SOCKET`). It runs under its own UID, so the owner's
processes can't signal, trace or impersonate it. It receives only:

| Service | UID | Wayland globals beyond the ordinary ones | Other |
| --- | --- | --- | --- |
| Lock service | `materiux-lock` | `ext_session_lock_manager_v1` (no one else gets it) | Checks the owner's credential through a small root helper (PAM), with rate limiting; restarted into the locked state by systemd; the compositor accepts a replacement lock only from this connection |
| Shell control broker | `materiux-shell` | foreign-toplevel management, `ext-workspace`, layer shell for the shell surfaces | Sole user of the compositor IPC (socket owned by its UID, or IPC disabled and replaced by protocols); exposes a narrow API (list, activate, move, layout, desktop) to the Quickshell UI |
| Input-method service | `materiux-ime` | `zwp_input_method_manager_v2`, `zwp_virtual_keyboard_manager_v1` | The on-screen keyboard; key events from it are dropped while locked except on the lock surface it was asked to serve |
| Capture portal | `materiux-portal` | `ext-image-copy-capture` (output and toplevel) | Only via xdg-desktop-portal with consent; refuses and cancels all capture while locked |
| Applications | the owner's UID, sandboxed | none (restricted connection) | No access to the IPC socket or the unrestricted Wayland socket |

The compositor must:
- filter globals per connection;
- answer IPC only from the broker's UID (SO_PEERCRED);
- refuse capture, synthetic input and state changes while locked;
- send `locked` only after presentation.

Sway has the security-context mechanism and a global filter to build on.
MangoWM has neither. The patch sizes are the main remaining comparison.

## Still to qualify, needing a person or a controlled setup

The attended session and the measurement are now prepared; see
"Development session and attended test session" and "Comparative
measurement" at the end of this document.

Attended (someone at the phone), on Sway, MangoWM and wl-only:
- touch input and scrolling isolation against the edge strip;
- the physical keyboard and the on-screen keyboard while locked;
- rotation;
- panel flash at resume;
- Waydroid (stable activity geometry, Back, keyboard, switching).

Controlled, with USB unplugged and the same load:
- idle power and GPU activity;
- frame pacing (`wp_presentation` feedback);
- app-switching latency.

Memory so far: wl-only 67-71 MB, SceneFX builds 75-81 MB, Catacomb
110 MB.

## Decision so far (2026-12-17): provisional, not a production selection

- **MangoWM wl-only 0.19.17 at `a9ee2fb8` is the preferred development
  candidate.** The test package is `packages/mangowm-wlonly` and the
  config `tests/m4/mango/config.conf` (`monocle_tab_mode=0`, verified
  stable 411x891 geometry).
- **Sway 1.12 is the reference and fallback compositor.**
- **Deprioritised:** the SceneFX builds (ALARM `mangowm`, the 0.19.17
  control). The control package stays in the repository as evidence; it
  is not developed further.
- **Rejected baselines:** Catacomb 1.5.0 (fails exclusive lock, no
  window activation or workspaces) and Phoc 0.59 (no
  `ext-session-lock-v1`). Neither is reconsidered unless a newer
  revision materially improves security and window management. Phoc's
  missing session lock remains a possible upstream contribution.

**Graphics policy.**
- No kernel or `display_pool` change to accommodate SceneFX.
- Material 3 Expressive styling, motion and shell animations live in
  Quickshell. Depth comes from tonal surfaces (`Theme.surface`,
  `surfaceRaised`, `primaryContainer`), not from compositor blur,
  shadows or window rounding, which wl-only doesn't have.
- Application windows are borderless, gapless and square-cornered, in
  monocle.

**Selection criteria.** Choose MangoWM wl-only if it passes the attended
physical qualification and its security changes stay reasonably scoped
and maintainable. Choose Sway if its security architecture can be built
substantially more safely or with significantly less maintenance. Either
way, UX Revision 3.2 and the Quickshell shell are unchanged.

## Security feasibility: hardening MangoWM wl-only against Sway

Sources: Sway 1.12 (`sway/server.c`, `sway/lock.c`, `sway/ipc-server.c`),
MangoWM `a9ee2fb8`, wlroots 0.20. Effort is an estimate from reading
the code, not a measured result.

| Item | Sway 1.12 today | MangoWM wl-only today | Change needed (both unless noted) |
| --- | --- | --- | --- |
| Privileged Wayland protocol filtering | `wl_display_set_global_filter` with a 20-protocol privileged list (session lock, layer shell, both toplevel protocols, screencopy, image copy capture, data control, input method, virtual keyboard and pointer, output management, workspaces, …), denied **only** to security-context clients (`server.c:98-152`; upstream TODO: an allow-list) | no filter, no `wp_security_context_v1` | Sway: replace "security context = untrusted" with "trusted connection = allowed", which inverts the default for the main socket. MangoWM: add security-context support and port the filter, then the same allow-list. Small to moderate, about 100-300 lines |
| Authenticated compositor connections | none; any client of `wayland-N` is trusted | same | The compositor creates the trusted services' connections itself (`socketpair` plus `wl_client_create`, handed over as `WAYLAND_SOCKET`) and records them as trusted; nothing that connects to the socket is trusted. Moderate |
| Existing protocol objects | a global hidden from a client stops new binds only | same | Filtering must apply before bind. A trust change (a service restart) has to destroy that client's privileged objects; easiest is to tie trust to the connection's lifetime |
| Compositor IPC authorisation | socket in `$XDG_RUNTIME_DIR`, no peer check, every command allowed | same, plus `spawn`, `reload_config`, `quit` | Check `SO_PEERCRED` and allow only the broker's UID, or hand the broker a socket fd and create no path. Refuse every state-changing command while locked. Small |
| Lock: `locked` after presentation | sent immediately (`lock.c:301`) | sent immediately | State machine below. Sway already keeps per-output lock state (`sway_session_lock_output`), so this is moderate there; MangoWM has only `locked_bg`, more work |
| Lock: authorised recovery | "Replacing abandoned lock" from any client | any client | Accept a replacement only from the lock service's connection. Small, once trusted connections exist |
| Synthetic input while locked | `wtype` reaches the lock surface (measured) | same (measured) | Drop virtual keyboard and pointer events from every connection while lock is pending or locked; the trusted IME may only target the lock surface. Small |
| Capture while locked | new one-window captures served (measured) | same (measured) | Refuse new sessions from lock initiation; stop existing image-copy-capture sessions (send `stopped`) and fail pending frames. Moderate: wlroots has the session objects, but neither compositor tracks them |
| Input-device access | compositor via seatd | same | Outside the compositor, see below |

**Outside both compositors (Materiux system work):**
- **Input devices.** The owner `meliko` is in group `input`, so any of
  their processes can read `/dev/input/event*` and log PIN entry with no
  compositor involved. Remove `input` (and `video`) from the user. Only
  the seat manager gives the compositor device access.
- **The seat itself.** seatd started with `-g seat` lets every member
  of `seat` open a seat session and ask for a session switch. A switch
  would hand the display and input to the attacker's client while the
  locked compositor sits in the background, which allows a phishing lock
  screen. Production needs either:
  - logind with a greeter-managed session, or
  - seatd restricted to the session supervisor's UID,

  and the user out of `seat`.
- **Compositor process protection.** Today the compositor runs as the
  owner:
  - With Yama `ptrace_scope=1` (measured) the owner's other processes
    can't ptrace it or read `/proc/<pid>/mem` unless they are its
    descendants, so applications the compositor starts must not be able
    to ptrace their parent (true under scope 1).
  - They can still kill it. Killing it must end the session into the
    greeter or lock, never into an unlocked state.
  - The supervisor must be a **system** unit: a user unit can be
    overridden from `~/.config/systemd/user`, and an environment set
    there (`LD_PRELOAD`) would load into the compositor.
- **Trusted executables and configuration.**
  - Root-owned binaries in `/usr`.
  - The compositor config from a root-owned path (`-c /etc/materiux/…`),
    never `~/.config`. Today `mmsg dispatch reload_config` plus a
    writable config could set `allow_lock_transparent=1`.
  - The lock service, broker and IME configuration root-owned too.
- **Separate service UIDs.** The lock service, broker, IME and capture
  portal under their own UIDs: the owner can't signal or trace them.
- **Authentication and rate limiting.**
  - The lock service verifies through a small root-owned helper (PAM,
    `pam_faillock`-style counters, increasing delay).
  - The helper is reachable only from the lock service's UID.
  - The PIN never enters a general-purpose input method.

**What this protects, and what it doesn't.** It protects the **locked
graphical session**:
- a person holding the locked phone can't unlock, see or capture it;
- a sandboxed app can't reach privileged protocols;
- the owner's unrestricted processes can't unlock it, capture it, inject
  into it, read the PIN or take over the display.

It does **not** protect against malware already running as the owner:
that malware can read the owner's files, talk to unsandboxed apps, and
act while the session is unlocked. Security context, separate UIDs and
systemd supervision each cover one part; none of them is a boundary
alone.

**Effort, provisional.** The patch set is nearly the same list for both
compositors. Sway starts ahead on protocol filtering, security context
and per-output lock state, and has a larger upstream with a history of
security review. MangoWM needs those added first and lives on a side
branch (`wl-only`) that follows `main`, so each patch is carried across
upstream merges, a maintenance cost. The deciding numbers are the patch
sizes once written. Until then the preference stays provisional.

## Lock state machine (design)

States, per session, held by the compositor:

1. **Unlocked.**
2. **Lock pending**: a lock request from the lock service's connection
   was accepted. From this moment, not from confirmation:
   - capture is refused and running sessions are stopped;
   - virtual keyboard and pointer input is dropped;
   - IPC state changes are refused;
   - keyboard and touch focus are taken from every client;
   - notifications or other overlays don't show;
   - every output draws an opaque blank instead of client content.
3. **Secure frame submitted**: on each enabled output, either the lock
   surface for that output committed a buffer of the right size, or the
   compositor's blank was rendered. The frame is queued on the output.
4. **Presented**: the output's `present` event reported that frame (or a
   later one) as on screen. Outputs that are off count as presented; an
   output turned on or hot-plugged during the lock enters at state 2 for
   itself and shows only blank or lock content.
5. **Locked (confirmed)**: every output is in state 4, and only now is
   `locked` sent. If the lock service dies, the session stays in this
   state, blank, until the lock service's restarted connection takes it
   over. No other client may.
6. **Unlocking**: `unlock_and_destroy` from the lock service, accepted
   only after the helper confirmed authentication (the service sends it;
   the compositor can't check, so trust rests on the service's
   connection). Restrictions end only after the first unlocked frame.

Suspend: suspend while unlocked locks first (2 → 5) and suspends only
after "locked". At resume the outputs come back showing the last
presented (lock) frame. A failed or aborted suspend leaves the session
locked.

## Trusted PIN keypad (design)

- The lock client draws its own Material 3 Expressive keypad: digits
  0-9, delete and confirm, as large tonal buttons, with an optional
  shuffled layout.
- It reads touches on its own lock surface and never uses
  `zwp_input_method` or the general on-screen keyboard. So no
  general-purpose IME sees the PIN, and the compositor can drop all
  virtual-keyboard input during the lock without breaking PIN entry.
- **Physical keyboards** keep working: key events from real devices go
  to the lock surface.
- **Accessibility:**
  - every key has an accessible name and the keypad works with a
    keyboard;
  - a screen reader would need its own trusted path; not designed yet;
  - passphrase users (not only PINs) need a full keyboard, still inside
    the trusted lock client.

## Suspend, tracked apart from the compositor (2026-12-17)

`tests/suspend/cycle.sh <cycles> <seconds> <log>` runs `rtcwake -m freeze`
and checks every cycle:
- it counts a cycle as suspended only if `suspend_stats/success` went up
  by one and the kernel logged both "PM: suspend entry" and "PM: suspend
  exit". An aborted attempt is logged with its counters and never counted;
- it counts brcmfmac errors in the kernel log;
- it pings the gateway over `wlp1s0` (up to 30 s).

| Run | Conditions | Suspended | brcmfmac errors | Wi-Fi after every cycle |
| --- | --- | --- | --- | --- |
| `suspend-1` 22:10 | no compositor; same boot as the fault, after the brcmfmac reload | 10 of 10 | 0 | up |
| `suspend-2-mango` 22:17 | MangoWM wl-only and one Qt window, same boot | 10 of 10 | 0 | up |
| `suspend-3-boot` 22:24 | no compositor, fresh boot (no reload) | 9 of 10 | 0 | up |
| attended dry run 22:50 | MangoWM wl-only, the session, Waydroid running | 1 of 1 | 0 | up |

- In `suspend-3`, cycle 2 aborted with `last_failed_errno -16` (EBUSY) and
  no device named. It was 20 s after the first resume, and the abort is
  recorded as an abort. The next 8 cycles were clean.
- The brcmfmac fault from 21:52 (`-5`/`-12`, then `pci_pm_suspend returns
  -12` on every attempt) has **not reproduced in 30 cycles**. That does
  not mean it is fixed. It first appeared after a day of uptime and
  several Wi-Fi reconnects.
- Next: a long run (100+ cycles) after long uptime, and a run that
  reconnects Wi-Fi between cycles. Keep it out of the compositor decision.

## Development session and attended test session (2026-12-17)

**`Materiux.Wm`** (`shell/qml/Materiux/Wm/`) is the capability-aware
window-management interface the shell talks to:
- `WindowManager` declares the capabilities, windows, workspaces and
  actions. An action that is missing logs a warning and does nothing.
- `MangoBackend` implements it with `mmsg`: `watch all-clients` and
  `all-tags`, plus `dispatch` for `focusid`, `killclient`, `view`,
  `tagsilent` and `setlayout`.
- The desktop is tag 9. It is never given windows, so showing the desktop
  hides every window without moving any.
- `qmllint` passes on all 46 shell files and the 31 `qmltestrunner` tests
  pass on the PC (`tools/shell-check`). For files that create a
  `PanelWindow`, the `uncreatable-type` category is switched off:
  Quickshell 0.3.2's type data marks `PanelWindow` uncreatable although
  it is its layer-shell window.

**The development session** (`shell/session/shell.qml`) puts Revision 3.2
on the phone as Quickshell layer surfaces:
- the desktop (background layer);
- the stage preview (overlay, no input);
- the sheets (overlay; input everywhere except the edge strip);
- the 15 px bottom-edge strip (overlay, `exclusiveZone 0`).

The test apps live in `shell/session/apps/`:
- Scroll test: vertical rows plus a horizontal strip just above the edge;
- Typing test;
- Touch test: draws each contact with its coordinates;
- Android: Waydroid's window.

It is not the production shell. It has no lock, status bar or system
panel, and it calls the compositor IPC directly.

**Pre-checks with a virtual touchscreen** (`tests/m4/touch.py`, uinput,
root only):
- The swipes and taps go through the kernel, libinput and the compositor
  like a finger does.
- They show what the code does. They do not show how it feels, and the
  compositor sees a second touch device.
- Results, all on MangoWM wl-only, as `meliko`:

| Check | Result |
| --- | --- |
| Vertical scroll; horizontal scroll 10 px above the strip | scrolls; no edge events |
| Short / medium / long edge swipe | commits dock / deck / desktop; previews in order |
| Up past deck, back to the edge | previews dock, deck, dock, none; `cancelled` |
| Launch from the desktop dock and from the launcher | window 411x891, focused; starts on the workspace the user came from (the desktop tag stays empty) |
| Activate a window on another workspace from the deck | `focusid` follows it to workspace 2 |
| Workspace overview, pick workspace 2 | `view,2`; overview shows each workspace's windows |
| On-screen keyboard (squeekboard 1.43.1, `zwp_text_input_v3`) | shows on focus (layer `top`, window resized to 411x681); typed keys reach the field |
| Rotation (`wlr-randr --transform 90`) | windows 891x411; panel (x,y) maps to (891 - y/3.5, x/3.5), the same transform as the picture |
| Test lock while the session runs | covers the session and the guide card; an edge swipe under it reaches nothing (no session events) |

Bugs found and fixed:
- the overview delegate read `parent.width` from a Repeater delegate,
  giving null errors on every frame;
- launching from the desktop put apps on the desktop tag;
- the overview listed every window under every workspace;
- the dock icons for the test apps were not distinct.

**Attended session** (`tests/m4/attended.sh`). Started once, as root,
with `systemd-run --unit=m4-attended`. It starts, as `meliko`:
- MangoWM wl-only;
- the development session;
- squeekboard;
- a Waydroid session;
- the test guide (`tests/m4/guide/shell.qml`).

The guide is a card at the top of the screen. It walks through the eleven
checks plus the measurement, records Pass / Fail / Skip, and offers the
actions the checks need: Rotate / Upright and the test lock (both run as
`meliko`), and Suspend 15 s and Start measuring.

The tester types nothing. For the two root actions, the guide prints a
fixed request word and `attended.sh` (root) does that one thing:
- one checked s2idle cycle;
- stop the session and run `measure.sh`.

A test lock has no PIN and is not the Materiux lock. Results go to
`/home/meliko/m4/attended/<time>/results.txt`. The dry run (actions
driven by the virtual touchscreen) is kept as `dryrun-*`; it is not a
result.

## Waydroid on this phone (2026-12-17)

- Installed from ALARM (signed): `waydroid 1.6.3-1`, `lxc 1:7.0.0-3`,
  `python-gbinder 1.3.1-1`, `libgbinder 1.1.56-1`.
- `waydroid init -s VANILLA` downloaded LineageOS 20 images:
  - system `lineage-20.0-20260927-VANILLA-waydroid_arm64-system.zip`;
  - vendor `lineage-20.0-20261022-MAINLINE-waydroid_arm64-vendor.zip`;
  - both validated by Waydroid against the OTA index.

  | Image | SHA-256 |
  | --- | --- |
  | `system.img` | `ba4da2882999bc09a63eab5f2b02a77cdce13df0b72b98fea58a4d7ccb125f4d` |
  | `vendor.img` | `6dbf79ef655804c3f5d6eebbcac13108fe3bb8c2448bae4c04528a63920ff533` |

- **GPU rendering fails.** SurfaceFlinger aborts in a loop with
  "output buffer not gpu writeable", and minigbm's gbm_mesa allocator
  cannot create a buffer.
  - The image's Mesa is 26.0.8. It has the Panfrost driver with Panthor
    support, but not our Mali-G710 model-table patch.
  - Stock ALARM Mesa fails on this GPU for the same reason, so Android's
    EGL falls back to llvmpipe and gralloc has no device.
  - The images were not changed.
- **To run the attended check anyway**, Waydroid is configured for its
  software path: `ro.hardware.gralloc=default`,
  `ro.hardware.egl=swiftshader` in `waydroid.cfg [properties]`; the
  original is kept as `/root/m4/waydroid.cfg.orig`. Android then boots in
  40 s and shows its home screen in the monocle window (411x891).
  - Its speed says nothing about GPU-backed Waydroid.
  - It is not a production configuration.
- Production Waydroid needs a vendor image with a patched Mesa. Options:
  - our own Waydroid vendor build;
  - the patch upstream in Mesa and a newer image;
  - a host-side gralloc path.

  None is started; this is a hardware-enablement item, not a compositor
  one.
- The Android clock runs in UTC: no timezone is passed. That is cosmetic.

## Comparative measurement: method and limits

`tests/m4/measure.sh` runs only on battery. It waits for the status
"Discharging" and sets the backlight to half of its maximum, restoring it
afterwards. It runs rounds of MangoWM wl-only, Sway, MangoWM, Sway, each
with the same refresh rate (120 Hz), Wi-Fi (connected, idle), user and
apps:
- **settle:** 60 s with `app.qml`;
- **idle:** 180 s with one static window. It records mean power (the
  battery's `current_now x voltage_now`, once a second), Panthor busy time
  (the `drm-engine-*` DRM fdinfo of every process) and compositor RSS;
- **active:** 120 s of `anim.qml`, a continuously scrolling list. It
  records the same figures, plus frame intervals: frames, mean, p50, p95,
  p99, and counts over 12 ms and over 17 ms;
- **switching:** 20 switches between two `switch.qml` windows, by
  `mmsg dispatch focusid` or `swaymsg [title=…] focus`. The latency is
  measured from the command to the window's `activeChanged`.

Limits, to be stated with every figure:
- **Power** comes from the fuel gauge, which averages over seconds; it is
  not a shunt. It is a relative comparison between rounds of the same
  run, not an absolute figure, and it includes the panel, the SoC and
  Wi-Fi.
- **Frame intervals** are taken client-side (`frameSwapped`, 1 ms
  resolution), not from presentation feedback. They show client pacing,
  not scanout; `wp_presentation` timing is still to do.
- **Switch latency** is wall clock from the IPC command to the client's
  activation. It includes `runuser` and IPC start-up and excludes the
  shell's own animation.
- The rounds run one after another. Battery temperature and charge
  change across the run, which is why the order is A B A B.
- There is one device and one run per sitting. The differences need
  repeat runs before they decide anything.

Started from the guide's last step, or `systemd-run --unit=m4-measure
/home/meliko/m4/measure.sh <dir>` with the USB cable then unplugged.
No figures yet.

## Attended session, first findings (2026-12-18)

Tester results so far: scrolling, edge activation, the dock/deck/desktop
stages, cancel and reverse, app switching and workspace switching
**pass**. Keyboards **fail**:
- The edge strip had `exclusiveZone 0`. Layer-shell then places it clear
  of other surfaces' exclusive zones, so with the on-screen keyboard up
  the strip sat above the keyboard, not at the edge. The edge gesture was
  unreachable and the tester was stuck in Typing test. Fixed: the strip
  ignores exclusive zones (`ExclusionMode.Ignore`).
- Opening the dock or deck left the app's text field focused, so the
  keyboard stayed up. Fixed: open sheets take the keyboard
  (`WlrKeyboardFocus.Exclusive`), the app's `text-input-v3` is disabled and
  squeekboard hides. Checked: with the keyboard up, the edge swipe opens
  the dock and the keyboard closes.
- The launcher's search field opened the keyboard underneath the sheet.
  MangoWM stacks and arranges overlay surfaces before top-layer ones, and
  squeekboard is top-layer. Fixed: the sheets are on the top layer and
  respect exclusive zones, so the launcher moves above the keyboard
  (checked, typing reaches the field). The edge strip, stage preview and
  test guide stay on the overlay layer.
- Typing test had no way to end editing. Fixed: a tap outside the fields
  ends it.
- The keyboard was light (Adwaita) in a dark session. With
  `GTK_THEME=Adwaita:dark` it is dark grey with a blue Return key. A
  Materiux stylesheet was not applied, either as `style.css` or as
  `themes/Adwaita:dark.css`. A Materiux-styled on-screen keyboard needs
  its own work: theming squeekboard properly, or our own keyboard.

Test 7 is being redone with the fixes; the guide restarted at test 7
(`M4_GUIDE_START=7`), and the earlier `fail` stays in `results.txt`.

**Flicker when the on-screen keyboard opens or closes (cause open).**
- The tester filmed it (phone camera, 30 fps, 7.4 s). Frame-by-frame
  brightness and contact sheets show the transient frames.
- As the keyboard opens, one or two frames show the app squashed
  vertically before it settles at its new size. As the keyboard closes,
  or opens again, a frame shows the app's content misplaced.
- Cause: **not established.** An earlier version of this section
  blamed MangoWM's resize scaling. That is withdrawn:
  - MangoWM can draw a client's old buffer scaled to a new size
    (`client_wayland_scale_data`, `scale_y = view.height /
    geometry.height`), but only when `client_animation_needs_scale()` is
    true.
  - With `animations=0` the no-animation paths (`client_set_clip`, and
    `resize` for a grabbed client) first set `animainit_geom = geom`,
    which makes that check false. By the source, the scaling path should
    not run in our configuration.
  - The remaining candidates:
    - the client (Qt) committing a frame of the wrong size or content
      while it resizes;
    - MangoWM presenting the new layout before the client's matching
      commit (it counts `resizing_count_pending`, whose use is not yet
      read);
    - the display path (gs-decon; see the swiotlb errors).
  - Next: capture every frame MangoWM composites during a keyboard
    show/hide (`wf-recorder`, screencopy) together with the client's
    `WAYLAND_DEBUG` (configure, ack, buffer sizes). This is
    `tests/m4/resize-capture.sh`; no patch before that evidence.
- Sway, from its design: a layout change is a transaction that waits (up
  to 200 ms) for the clients to commit the new size and then shows them
  together, so it should not show a mismatched frame. That is not
  measured yet; it needs the same capture on Sway.
- If MangoWM is the cause, any resize (rotation, a layer with an
  exclusive zone) would show it too.
- The fix depends on the cause. The owner approved a MangoWM patch
  (2026-12-18) if MangoWM is at fault; it waits for the capture.
- It is an open visual-quality item in the comparison. It is not counted
  against either compositor until the cause is known.

**Attended suspend, first try (2026-12-18 08:28).**
- The suspend was real: kernel entry at 08:28:09, exit at 08:28:12, and
  `success` went from 10 to 11.
- It woke after 3 s, not 15. `pm_wakeup_irq` 98 is the touchscreen
  (`synaptics-tcm` on `spi0.0`, `power/wakeup` enabled). The tester saw no
  change because the display was never switched off, and touched the
  screen.
- Both causes are ours: the test helper suspended with the panel on, and
  the touchscreen is a wake source. They are not MangoWM's.
- The helper now:
  - switches the outputs off through `wlr-output-power-management`
    (`wlopm` 1.0.0-3, ALARM; MangoWM implements the protocol);
  - disables touch wake for the cycle;
  - suspends;
  - restores both;
  - logs `pm_wakeup_irq`.
- Off and on were checked; the panel comes back at 120 Hz.
- For the product: touch wake while the display is off is a policy
  decision (power key only, or double-tap-to-wake later). It belongs to
  the suspend work.

**gs-decon "swiotlb buffer is full".**
- 714 of these since the 2026-12-17 boot. They cluster at display
  activity: session start, Waydroid start, keyboard use. Example: `sz:
  2097152` and `16777216` with `used 0`.
- The mappings exceed what one swiotlb mapping can bounce, so the
  display controller fails to map some buffers. Which buffers, and what
  the driver does then (fallback or dropped plane), is not yet known.
- It may contribute to visible glitches.
- It is a kernel and display-driver item, apart from the compositor
  choice. The question is the DECON DMA mask or IOMMU set-up against
  buffers imported from Panthor.

**Attended suspend, second try (08:33): the display did not come back.**
- Sequence: the panel was switched off with `wlopm`, then a suspend,
  woken by the power key (`pm_wakeup_irq` 113, `KEY_POWER`) after ~2 s.
  That is correct behaviour.
- After resume, `wlopm --on` found no output. MangoWM's wlroots logged
  `connector DSI-1: Failed to disable CRTC 37` and `Basic output test
  failed for DSI-1`, and left DSI-1 disabled.
- `wlr-randr --output DSI-1 --on --mode 1440x3120@120 --scale 3.5`
  brought it back at 120 Hz.
- An off/on without a suspend works, and suspends with the panel on
  resumed correctly (dry run, `suspend-2-mango`). So the failure is the
  gs-decon resume path while the panel is off, for the kernel and display
  work. Whether Sway hits it too is not checked; it is the same wlroots
  DRM backend.
- **Shell finding (ours):** when the output was disabled, every layer
  surface was closed (desktop, edge strip, guide, keyboard). Quickshell
  did not recreate them when the output returned; the session had to be
  restarted. The production shell must create its windows per screen
  (`Variants` over `Quickshell.screens`) so they come back with the
  output.
- **Re-checked with the current shell (2026-12-18).** The shell now
  creates every window per screen. `wlr-randr --output DSI-1 --off`, then
  `--on` (MangoWM destroys and re-creates the output, as after the failed
  resume): Quickshell logged the placeholder screen, then brought back the
  wallpaper, widgets and desktop dock. The bottom-edge strip opened the
  deck, the left-edge strip closed it (back), and squeekboard opened in
  Typing test. This was an output off/on, not a suspend: the resume path
  itself (`Failed to disable CRTC 37`) is still the kernel item above.
- The test helper now keeps the panel on for the attended suspend, with
  touch wake off.

**Attended suspend, third try (08:36): surfaces lost on every resume.**
- With the panel left on, the suspend was clean: 15 s, success 12 to 13,
  woken by `pm_wakeup_irq` 109. The display came back, but every layer
  surface was gone again.
- wlroots logs `Failed to disable CRTC 37` at each resume. MangoWM then
  destroys and re-creates the output, which closes all layer surfaces.
  Windows survive; layer surfaces do not.
- Fix in the session shell and the guide: every `PanelWindow` is made per
  screen (`Variants { model: Quickshell.screens }`). It is re-created when
  the output returns, and the state lives outside the windows.
- Checked over a real 12 s s2idle: the desktop, edge strip and guide are
  back after resume.
- The output re-creation itself (kernel or wlroots on gs-decon) is still
  open, for the display work.

## Comparative measurement, first run (2026-12-18 08:46-09:10)

Run from the attended guide on battery (99% at the start), with the
backlight at 1792/3584. Evidence: `docs/evidence/m4-2026-12-17/measure-2026-12-18*`.

| Round | Idle power (180 s) | Active power (120 s scrolling) | Frames (125 s) | Mean / p95 / p99 interval | > 12 ms / > 17 ms | RSS |
| --- | --- | --- | --- | --- | --- | --- |
| MangoWM 1 | 3102 mW | 3782 mW | 15000 | 8.39 / 10 / 10 ms | 5 / 1 | 72.2 MB |
| Sway 1 | 3088 mW | 3789 mW | 15000 | 8.39 / 10 / 10 ms | 2 / 0 | 80.3 MB |
| MangoWM 2 | 3099 mW | 3772 mW | 15004 | 8.39 / 10 / 10 ms | 6 / 2 | 72.0 MB |
| Sway 2 | **invalid**: the cable was plugged in during its idle window | | | | | |

What this run shows, and what it does not:
- **Power:** the MangoWM and Sway figures agree within 0.5%, idle and
  active. That is inside the fuel gauge's resolution. On this evidence,
  power does not separate the two. With one valid Sway round there is no
  A-B-A-B drift check for Sway.
- **Frame pacing (client side):** both hold 120 Hz (8.39 ms mean, p99
  10 ms). The long-interval counts are single digits out of 15000 frames
  and do not separate them.
- **Memory:** MangoWM wl-only uses about 8 MB less than Sway (72 MB
  against 80 MB).
- **Switching: not comparable, not used.** The MangoWM command included a
  window-id lookup (`mmsg get all-clients | python3`) inside the timed
  interval; Sway's did not. The medians (MangoWM 202-216 ms, Sway 101 ms)
  reflect that, not the compositors.
- **GPU busy: not measured.** It read 0.00 because Panthor reports engine
  time in fdinfo only with `profiling` enabled, and it was off.
- **Client logs** were empty because Qt logged to the journal (no
  terminal). The frame-pacing and activation figures above were recovered
  from the journal.

Fixed in `measure.sh` for the next run:
- ids are looked up before timing;
- `QT_FORCE_STDERR_LOGGING=1`;
- Panthor `profiling` is on for the run and restored afterwards;
- the `nmcli` field is corrected;
- an on-screen "plug back in" notice when it is done;
- `MEASURE_QUICK=1` for a 12-minute run.

A second full run is needed for the switch, GPU and second-Sway figures.

## Keyboard flicker: compared on both compositors (2026-12-18)

`tests/m4/resize-capture.sh` taps a Typing test field (keyboard opens) and
then the background (keyboard closes) three times, records the screen with
wf-recorder and logs the client's Wayland traffic (`WAYLAND_DEBUG=1`).
Frame sheets and logs: `docs/evidence/m4-2026-12-18-flicker/`.

| Run | Compositor | Qt render loop | Glitch frames seen |
| --- | --- | --- | --- |
| mango-threaded | MangoWM wl-only | threaded (default) | 1 squashed/shifted frame, 1 frame with the window missing |
| mango-basic | MangoWM wl-only | basic | 1 squashed/shifted frame, 1 frame with the window missing |
| sway-threaded | Sway 1.12 | threaded (default) | 2 squashed/shifted frames, 2 frames with the window missing, 1 black block |

The glitches look the same on both compositors and appear at the same
moments, when the keyboard opens or closes and the window is resized
(891 to 681 logical px and back). **The flicker is not specific to
MangoWM, so no MangoWM patch is made.** The owner's approval of a
MangoWM patch is not used. Changing Qt's render loop did not remove it,
so a render-thread race in the client is unlikely.

### Cause and fix (2026-12-18): Qt's Wayland client

The cause is in Qt 6.12's Wayland client, in its EGL path with fractional
scaling (wp_viewporter). There are two separate faults:

1. The viewport destination was set from the main thread, ahead of the
   buffer of the matching size. This gave the squashed frames.
2. The EGL window was resized after `eglMakeCurrent`, when Mesa has already
   taken that frame's back buffer at the old size. This gave the shifted
   and cut-off frames.

Both compositors honour the protocol, which is why both showed the
glitches. Fixed in `packages/qt6-base` (patch and analysis in its
README.md). On the phone with MangoWM, the fixed libraries gave:
- no buffer/viewport mismatches (0 of 51 commits, against 5-7 per run
  before);
- no glitch frames in the recording (47 frames).

Evidence: `fix1-only-*` (the first fix alone, glitches remain), `fixed-*`.
The fix was tested on MangoWM only, not on Sway or Nvidia. It does not
count against either compositor.

**Installed package (2026-12-18).** `qt6-base 6.12.1-2.1` from the PC
build is installed on the phone; nothing is bind-mounted any more. In a
fresh capture, 0 of 49 commits had a buffer/viewport mismatch and no
frame was squashed or shifted. 2 of 58 frames, both at keyboard close,
showed the desktop for one frame where the keyboard had been: a separate
remaining glitch, described in `packages/qt6-base/README.md`
(see below). Evidence: `installed-*`.

**The keyboard not opening on a second tap: Qt (2026-12-18).** A trace of
squeekboard and Typing test together showed the input method activated
only on the first of three opens. On later taps, Qt's text-input-v3 client
sent `enable` without a `commit`, so the keyboard stayed closed. It
flashed when the field lost focus, which was the 2 odd frames above.
MangoWM's relay was correct. Fixed in `packages/qt6-base` (patch 0002,
pkgrel 2.2). What remains is one frame per close in which the desktop
shows where the keyboard was, because MangoWM does not wait for the
resized client. The owner could not see it, so it is not pursued.
Evidence: `textinput-*`.

**Packages installed (2026-12-18, evening).** `qt6-base` 6.12.1-2.2 and
`quickshell` 0.3.2-1.1 are installed as pacman packages (hashes and the
install procedure in `packages/qt6-base/README.md`). The attended session
was restarted with Waydroid off; observed on the phone:
- Typing test, three opens and closes: `enable` and one configure to 681
  on every open, `disable` and one configure to 891 on every close; the
  keyboard is visible on every open in the recording. Evidence:
  `qt22-installed-*`.
- The shell and the guide started with no Qt 6.12.0 warning (no warnings
  at all in their logs).
- After `wlr-randr` output off/on the desktop, dock and guide came back;
  the dock, the deck (from the dock and from the edge), the left-edge back
  and the launcher worked.
- Journal count of `gs-decon: swiotlb buffer is full`: +39 during the
  41 s keyboard capture, +11 across the output off/on. Same order as
  before the upgrade; the packages do not change it.
- Battery 37.2-37.4 °C, CPU zones about 55 °C during the checks.

**Direct-scanout check (2026-12-18).** A test session started MangoWM with
`WLR_SCENE_DISABLE_DIRECT_SCANOUT=1`; the variable was confirmed in the
MangoWM process environment. During a `wlr-randr` output off/on, the
`gs-decon: swiotlb buffer is full` count rose by 10. After restoring the
normal launcher, another output off/on also added 10; all four session
units (MangoWM, shell, keyboard, Waydroid) stayed active. Disabling direct
scanout therefore does not eliminate these errors, and the proposed
launcher change was rejected. This does not establish whether the variable
changed scanout behaviour or which plane/buffer produced the errors.

Use the persistent kernel journal for counts: `dmesg` is a rolling buffer
and its matching count fell to zero even while `journalctl -k -b` retained
thousands of matching entries. With the normal launcher, a 10-second idle
window added 18 errors; a keyboard capture with three open/close tap
sequences added 45 over its whole run, but cannot attribute those errors
to the keyboard against that idle background. Restarting the Waydroid
session added 0 in a six-second window. No visible-glitch measurement was
made in this check. The display path still needs investigation.

Source trace in the pinned kernel (`distribution/kernel.lock`):
`gs-decon.c` sets `DMA_BIT_MASK(32)` and says DPP0 takes a 32-bit address
with the DPU SysMMU bypassed. Its plane check rejects an address whose
upper 32 bits are nonzero. The DRM DMA PRIME import helper requires a
contiguous mapped range, while `drm_gem_map_dma_buf()` calls
`dma_map_sgtable()` for the importing device before that check. Thus an
imported shared buffer can reach the DMA mapping path and fail before
the plane check, consistent with the swiotlb messages. This source trace
does not identify the exporting client or prove which import generates
each message. The installed wlroots library contains
`WLR_SCENE_DISABLE_DIRECT_SCANOUT`, so the test variable is recognised by
that build; further tracing is needed to locate the remaining imports.

**Waydroid thermal observation (2026-12-18).** During the M4 attended
session, the owner reported that the phone was hot. The phone was charging
at 97%; its battery sensor read 40.7 °C, the big and little CPU thermal
zones read 82 and 81 °C, and the GPU zone read 78 °C. Android's
`surfaceflinger` used about 485% CPU and several Android Settings
processes were active. Stopping the Waydroid session and container
removed those processes. About 50 seconds later the CPU zones were
61–62 °C, GPU 61 °C and battery 40.5 °C. This establishes that the
Waydroid workload drove the observed heat, but not why it spawned several
Settings processes. No thermal shutdown or throttling event was found in
the checked kernel-journal window. The M4 launcher now keeps Waydroid
off by default and enables it only for an explicit Android test. This is
not a power or thermal qualification result.
