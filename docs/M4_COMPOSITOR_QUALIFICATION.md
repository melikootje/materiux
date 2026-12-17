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

The pool's size also bounds every compositor: four full-screen scanout
buffers in all. A second output or rotation reallocation will have to fit
in that.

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
