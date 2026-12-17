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
