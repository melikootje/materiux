# Architecture

Status: proposed, 2026-12-16. Builds on the foundation decision in
[FOUNDATION_EVALUATION](FOUNDATION_EVALUATION.md) (ADR-0001).

## 1. Layers

```
┌─────────────────────────────────────────────────────────────────────┐
│ Shell (Quickshell, Qt 6, QML)        shell/                         │
│   design system · desktop dashboard · dock · Gesture Deck ·         │
│   launcher · workspace overview · system controls · lock UI ·       │
│   settings app   (UX: SHELL_UX_SPEC.md + design/prototype/)         │
├──────────────────────── D-Bus (documented) ─────────────────────────┤
│ Rust services (zbus, tokio)          services/                      │
│   compositor-bridge · apps · android · notifications · theme ·      │
│   wallpaper · orientation · settings · update · device-status       │
├─────────────────────────────────────────────────────────────────────┤
│ Compositor (Phoc first, Catacomb the alternative; M4)  compositor/  │
├─────────────────────────────────────────────────────────────────────┤
│ Standard services: systemd, logind, NetworkManager, PipeWire,       │
│ WirePlumber, BlueZ, UPower, polkit, fprintd, GeoClue, feedbackd,    │
│ greetd, iio-sensor-proxy API                                        │
├─────────────────────────────────────────────────────────────────────┤
│ Hardware (imported from Omamobile)   hardware/, devices/cheetah/    │
│   kernel · boot images · AoC · audio · modem · GNSS · fingerprint   │
├─────────────────────────────────────────────────────────────────────┤
│ Arch Linux ARM core/extra/alarm  +  [materiux] signed repository    │
└─────────────────────────────────────────────────────────────────────┘
```

Rules:

- QML does presentation and interaction only. No privileged operation and
  no shell command assembled from user input in QML/JS.
- New services are Rust. No new mandatory Python. Existing Omamobile
  Python services stay until replaced on their own merits.
- Prefer standard Wayland protocols; compositor IPC only behind the
  compositor-bridge service.
- Secure locking is enforced by the compositor (`ext-session-lock-v1`),
  never an overlay.
- Applications own the screen, the shell owns the edges
  ([SHELL_UX_SPEC](SHELL_UX_SPEC.md)): touch ownership is decided by the
  compositor, never by an invisible fullscreen input-catching overlay, and
  real window management is the compositor's, never simulated by showing
  and hiding QML surfaces.

## 2. Repository layout

As in the project brief (`shell/`, `compositor/`, `services/`, `android/`,
`hardware/`, `devices/cheetah/`, `packages/`, `distribution/`, `tests/`,
`tools/`, `docs/`, `licenses/`), plus:

- `provenance/` — machine-readable inventory.
- `hardware/omamobile/` — history-preserving imports (see porting plan §4).
- `upstream/` — local, git-ignored clones used for audits.

One repository until a component has its own release cadence (the
compositor fork, if any, is the likely first split).

## 3. Package and release architecture

- Base: ALARM `core`, `extra`, `alarm`, pinned per release by snapshot
  date; mirror kept by us for reproducibility.
- `[materiux]`: our packages, signed with a project key held offline; CI
  signs with a subkey.
- Channels: `development` → `testing` → `stable`, as separate repo paths.
- Repo order: `[materiux]` before ALARM. CI check fails if any ALARM
  `pkgver-pkgrel` would supersede one of our patched forks.
- No remote bootstrap scripts; image builds take pinned inputs only.

## 4. Compositor abstraction

Division of work ([SHELL_UX_SPEC](SHELL_UX_SPEC.md) §19). The compositor
owns window geometry, focus, workspaces, input arbitration (including the
bottom-edge activation zone and per-sequence touch ownership, §8), secure
session locking, global gesture recognition and any application-surface
animation. The shell (Quickshell) owns presentation: the desktop and its
widgets, the docks, the Gesture Deck, the launcher, system panels,
workspace presentation, design tokens and shell-level animation, as native
QML translated from the prototype
([SHELL_PROTOTYPE_REFERENCE](SHELL_PROTOTYPE_REFERENCE.md); never a
WebView). Features
are exposed by capability: what the qualified compositor cannot do is
hidden or shown as unavailable, never emulated.

The shell talks to one D-Bus service, `org.materiux.Compositor1`
(name provisional), which exposes: toplevel list, app id, activate, close,
state (maximised/fullscreen), workspaces, previews (screencopy handles),
split-screen, outputs/orientation, gestures, session state and lock state.
Adapters behind it:

| Function | Standard protocol | Catacomb 1.7.1 | Phoc 0.59.0 |
| --- | --- | --- | --- |
| Shell surfaces | `wlr-layer-shell` | yes | yes |
| Lock | `ext-session-lock-v1` | **yes** | **no** (Phosh locks with its own surfaces via `phosh-private`) |
| List toplevels | `ext-foreign-toplevel-list-v1` | yes | yes |
| Activate / close toplevels | `wlr-foreign-toplevel-management` | **no** (needs patch or IPC) | yes |
| Output config / rotation | `wlr-output-management` | no (own IPC `Orientation`, auto from sensors) | yes |
| Output power | `wlr-output-power-management` | own IPC `Dpms` | yes |
| Previews | `ext-image-copy-capture` / `wlr-screencopy` | yes / yes | yes / yes |
| Text input / IME | `text-input-v3`, `input-method-v2` | yes | yes (+ text-input-v2 patches) |
| Fractional scale, viewporter, presentation | – | yes | yes |
| Idle notify / inhibit | – | yes | yes |
| Xwayland | – | no | yes |
| Gestures | – | compositor-bound via IPC `BindGesture` | `pointer-gestures` + Phosh-private |
| App overview | – | built into compositor (`overview.rs`) | shell-drawn (Phosh) |

(From reading each tree's global creation code at the pinned revisions.
Protocol *behaviour* is untested.)

Implications for Milestone 4, to be confirmed on hardware:

- Phoc would need `ext-session-lock-v1` added (wlroots 0.20 already has a
  helper for it; a small, upstreamable patch) to pass the lock gate.
- Catacomb would need foreign-toplevel management (or an IPC extension)
  for a shell-drawn overview, or we use its built-in overview and style it.
  That conflicts with a Quickshell-drawn Material overview; patch scope
  must be measured before choosing.
- Neither ships shared-element/app-launch animation hooks; coordinated
  transitions require compositor work either way.
- Phoc is qualified first (SHELL_UX_SPEC §19), Catacomb kept as the
  alternative until practical evaluation is complete. Added gate for both:
  edge-gesture input arbitration (a gesture that starts inside an
  application stays the application's; a bottom-edge gesture is the
  shell's; side edges are never the shell's, SHELL_UX_SPEC §7a), measured
  on the phone, with Waydroid apps as well as native ones. Also measured
  (SHELL_UX_SPEC §7b): delivering `KEY_BACK` to the focused Waydroid
  window only. `virtual-keyboard-unstable-v1` is a possible seat-level
  route, not a guarantee of targeted delivery: verify compositor-enforced
  focus, that press and release both arrive, and behaviour when focus
  changes in between; a Back must never reach a native Linux app or
  another Android window. And that a launch maximises an Android window
  once, with no redundant `configure`, while Android's own IME insets
  keep working.

## 5. Security notes

- The lock is the compositor's: on lock, no client but the lock surface
  receives input or is drawn; app previews and notification content are
  hidden from the lock screen by the shell *and* not captured while locked
  by the bridge.
- Credentials never pass through QML: the lock UI hands the PIN to a
  PAM conversation in a small privileged helper (or greetd-style IPC) and
  only gets a yes/no.
- Android container permissions mediated by the android service, not by
  the shell.
