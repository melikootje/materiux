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
| Lock: capture privacy (one window) | not tested | needs the window's `ext-foreign-toplevel-list` identifier; no tool on the phone prints it yet (`lswt` is not in ALARM) |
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
