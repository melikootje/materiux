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

**Source.** Upstream is `https://github.com/catacombing/catacomb`; the
SourceHut paths (`~chrisduerr/catacomb`, `~catacombing/catacomb`) answer
"not found", so the project has moved. Pinned: tag **v1.5.0**, commit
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
