# Hardware provenance

Status: Milestone 0 baseline, 2026-12-16. The authoritative, machine-readable
record is [`provenance/inventory.yaml`](../provenance/inventory.yaml); this
document explains how it was built and what it does not yet establish.

## 1. Scope and method

- Upstream: Omamobile at `f4d7e3c2c99d` (2026-12-15), 1,529 commits.
  Kernel: `linux-omamobile` branch `omamobile` at `ec98bdbef9ba`, newest
  release tag `kernel-2026.11.24` (read with `git ls-remote`; the kernel tree
  itself was not cloned or audited yet).
- Sources read: every `PKGBUILD` (`license=`, `depends=`, `source=`),
  README/plan documents, `rootfs/` package lists, `device/cheetah/device.conf`,
  and a grep of each hardware package for Hyprland, Omarchy and Quickshell
  references.
- Authorship: `git shortlog` / `git log --format=%an` on the relevant paths.
- **Not done yet:** file-by-file SPDX/licence scan, kernel patch audit,
  audit of the separate `omacam`, `omaphone`, `omamessages`, `omatel` and
  `omamobile-installer` repositories, and any audit of Omarchy itself.

## 2. Findings

### 2.1 Licensing

Omamobile is MIT (`Copyright (c) 2026 Derek Ross and Omamobile
contributors`) with per-file SPDX headers. Stated exceptions: kernel patches
and the board dtbo are GPL-2.0; `omamobile-bootctl.c` is an Apache-2.0 port
of Google's boot-control code, notice retained; squeekboard layouts are
GPL-3.0-or-later. Third-party packages carry their upstream licences
(Mesa MIT/BSD/SGI-B, libfprint LGPL-2.1+, libcamera LGPL, lpac includes
AGPL-3.0 parts, neard GPL-2.0).

Google's proprietary firmware, HALs and modem stack are **never committed**;
Omamobile's tools extract them from the user's own factory image. We keep
that rule exactly.

### 2.2 Authorship of the hardware paths

On the cheetah hardware paths (device package, audio, GNSS, modem, SIT,
mmd, sensors, fingerprint, boot-update, mesa, libfprint, libcamera,
initramfs, `device/cheetah`), commit authorship is dominated by Derek Ross
(393 commits), followed by W4HO (36), Victor (10), Lefteris (7) and a long
tail. Imports must preserve this history (see porting plan §4).

### 2.3 Omarchy-derived and Omarchy-coupled code

No commit in Omamobile carries an author identity belonging to Omarchy's
creator. Omarchy-derived material enters in three ways, all outside the
hardware layer:

1. `patches/omarchy/` (38 files): patches against Omarchy's own files.
2. `packages/omamobile-omarchy/` (141 files): Omarchy version handling,
   patch application hooks, update wrapper, lock PAM.
3. `packages/omamobile-firstboot/`: runs Omarchy's install and provisioning
   steps in Omarchy's order.

`packages/omamobile-shell/` (507 files) consists of plugins for Omarchy's
shell. None of these are imported. The rootfs also installs `omarchy`,
`omarchy-settings`, `omarchy-keyring` and `voxtype-bin` from `[omarchy]`;
our image will not.

This classification describes technical dependence, and only that. It
implies nothing about any contributor's views.

### 2.4 Hyprland coupling inside hardware packages

| Package | Files with references | Nature | Action |
| --- | --- | --- | --- |
| `omamobile-device-cheetah` | 9 / 70 | Mostly comments; `setup-system` follows "Omarchy's lifecycle contract"; display udev rule for Omarchy's DPMS patch | Adapt |
| `omamobile-sensors` | 4 / 20 | `autorotate.py` drives `hyprctl` and queries `omarchy-shell lock`; PKGBUILD depends on `hyprland` | Replace autorotate; keep sensor proxy |
| `omamobile-fingerprint` | 5 / 24 | PAM file named for and consumed by Omarchy's lock | Replace PAM integration |
| `omamobile-waydroid` | 3 / 14 | Comment: one Hyprland window per app | Adapt |
| `omamobile-modem-sit` | 1 / 62 | IMS device string "Omarchy Mobile" | Adapt (identity string) |
| `omamobile-boot-update` | 1 / 14 | Comment | Adapt |
| `omamobile-audio`, `-gnss`, `-modem`, `-mmd`, `linux-omamobile`, `omamobile-keyring` | 0 | None | Keep |

### 2.5 Unclear provenance (class 6)

- The app repositories (`omacam`, `omaphone`, `omamessages`, `omatel`) and
  the AI/voice packages: not audited.
- `omamobile-owl-widgets` packages Simon Schubert's `omarchy-widgets` (MIT):
  graphical, not imported.
- libcamera's 58 patches: authorship and upstream status per patch not yet
  established.

## 3. Open actions

1. Run a licence scanner (e.g. `reuse lint` or ScanCode) over each imported
   path and record results in the inventory.
2. ~~Audit the kernel branch commit by commit against mainline~~ First pass
   done: [KERNEL_AUDIT](KERNEL_AUDIT.md) (base identical to mainline
   v7.3-rc6; 127 of 905 commits cite or import Google/vendor code; finding
   K1, an Apache-2.0-only header in GPL code; configuration baseline).
3. Confirm Mesa patch upstream status against 26.3.2.
4. Record the per-file results in `THIRD_PARTY_NOTICES.md` before the first
   binary release.
