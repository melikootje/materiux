# Hardware porting plan (Milestone 2)

Status: **in progress** (Milestone 2), 2026-12-16. Import and coupling
fixes done; see §7 for what builds in CI. Nothing has run on a device.
Inputs: [FOUNDATION_EVALUATION](FOUNDATION_EVALUATION.md),
[provenance inventory](../provenance/inventory.yaml),
[PACKAGE_COMPATIBILITY_MATRIX](PACKAGE_COMPATIBILITY_MATRIX.md).

## 1. Goal

A set of `[materiux]` packages that bring up the Pixel 7 Pro on vanilla
Arch Linux ARM **with no graphical session at all**, built from imported
Omamobile code with its history intact, and with every Hyprland/Omarchy
coupling removed.

## 2. What is reused, adapted, or written new

| Category | Components |
| --- | --- |
| **Reuse as is** (rename only) | `omamobile-audio`, `omamobile-speaker-tuning`, `omamobile-gnss`, `omamobile-modem`, `omamobile-mmd`, kernel config, `omamobile-bootctl.c`, `libfprint` patch, `neard`, `lpac` |
| **Adapt** (functional edits) | kernel package (build from tag), `omamobile-device-cheetah`, `omamobile-boot-update`, initramfs, `omamobile-sensors` (keep proxy), `omamobile-fingerprint` (PAM), `omamobile-modem-sit` (IMS identity), `omamobile-waydroid`, `mesa` (rebase), `libcamera` (prune), firmware extraction tools, image builder, installer |
| **Write new** | orientation service (replaces `autorotate.py`), first-boot service (replaces `omamobile-firstboot`), keyring and repo, update tool (replaces `omamobile-update`/Omarchy wrapper), hardware diagnostics CLI |
| **Drop** | Hyprland, wlrctl, `omamobile-remote`, everything Omarchy, Qualcomm-only daemons, other devices' packages |

## 3. Coupling fixes (exhaustive list from inspection)

| # | Where | Change |
| --- | --- | --- |
| C1 | `omamobile-sensors/lib/autorotate.py` + its unit + `depends=hyprland` | Remove. New Rust `orientation` service reads `iio-sensor-proxy` D-Bus and asks the compositor adapter to set the output transform. Lock state comes from our session service, not `omarchy-shell`. |
| C2 | `omamobile-fingerprint/vendor/pam.d/omarchy-lock-fingerprint` | New PAM service file for our lock screen (`materiux-lock`), stacked `pam_fprintd` + `pam_unix`. |
| C3 | `omamobile-device-cheetah/bin/omamobile-setup-system` | Rewrite as idempotent systemd oneshot without Omarchy lifecycle hooks. |
| C4 | `omamobile-device-cheetah/etc/omamobile-mirrorlist`, `omamobile-keyring` dependency | Our mirrorlist and keyring. |
| C5 | `omamobile-modem-sit/lib/ims.py` device strings | Neutral identity. Test registration again: the network sees this string. |
| C6 | `omamobile-firstboot` | Not imported; replaced by our first-boot service. |
| C7 | Initramfs/Plymouth Omarchy logo | Our own artwork. |
| C8 | `rootfs/packages.base` (`omarchy*`, `voxtype-bin`, `sddm`) | Our package lists; `greetd` instead of SDDM once a compositor is chosen. |
| C9 | Path and unit names `omamobile-*` | Rename to `materiux-*` with `provides=`/`replaces=` only where an upgrade path matters (none yet: we have no installed base). |

## 4. Import method (history-preserving)

1. Add Omamobile as a remote, pinned at the audited revision.
2. Extract each imported path with its history (`git filter-repo --path …`
   into a temporary clone, then merge that unrelated history into our repo
   under `hardware/omamobile/…`). Do **not** copy files flat.
3. Do the renames and coupling fixes as separate, reviewable commits on top.
4. Keep `LICENSE`, `LICENSE.Apache-2.0` and SPDX headers; add each import
   to `THIRD_PARTY_NOTICES.md`.
5. Record the import revision in `docs/upstream-pins.toml`.
6. Sync: a script lists Omamobile commits since the last pin that touch
   imported paths, for cherry-pick review. Target cadence: per Omamobile
   kernel release tag.

## 5. Work order

1. Build the kernel from `kernel-2026.11.24` in our CI (container,
   aarch64 cross). Compare the produced Image/modules with Omamobile's
   release where possible.
2. Rebuild `mesa`, `libfprint`, `libcamera`, `neard` against today's ALARM.
3. Import + adapt device, boot-update, initramfs; produce boot images;
   compare byte-for-byte with Omamobile's tooling for the same inputs.
4. Import audio, sensors (minus autorotate), GNSS, modem, SIT, mmd,
   fingerprint.
5. Barebones image (Milestone 3).

## 6. Acceptance (headless, physical device)

Each item must be run on the phone and recorded with date, image hash and
evidence (logs). Until then, the status is "not verified".

| Area | Test |
| --- | --- |
| Boot | Boots slot B to SSH over USB NCM twice in a row; slot A still boots stock |
| Storage guard | `blockdev --getro` true for every non-allowlisted partition |
| Display | DRM device present, `modetest` lists 120 Hz mode; `kmscube` runs on panthor |
| Touch | `libinput debug-events` shows multitouch |
| Wi-Fi / BT | `nmcli` connects; `bluetoothctl` pairs |
| Battery / charging | `upower -d` sane on and off cable |
| Audio | speaker, earpiece, mic loopback via `pw-play`/`pw-record`; protection watchdog active |
| Sensors | `monitor-sensor` |
| GNSS | fix via GeoClue (outdoors) |
| Fingerprint | `fprintd-enroll`, `fprintd-verify` |
| Modem | registration, SMS, data, call on an approved test SIM. **No calls to live emergency numbers.** |
| Suspend | s2idle enter/resume ×20, wake by Power |
| Thermal | `/sys/class/thermal` readings under load |

## 7. Status (2026-12-16)

Import: done, with history (687 + 16 upstream commits), recorded in
[hardware/omamobile/IMPORT.md](../hardware/omamobile/IMPORT.md).

| Fix | Status |
| --- | --- |
| C1 sensors without Hyprland auto-rotate | done |
| C2 fingerprint PAM for our lock | done (consumer arrives with the lock screen, M7) |
| C3 setup-system wording | done |
| C4 no `[omamobile]` repo in the device package | done; tests assert it |
| C5 IMS identity strings | done; **needs re-validation on a network** |
| C6 first-boot service | not started (M3) |
| C7 splash artwork | not started (M3) |
| C8 rootfs package lists | not started (M3, image builder) |
| C9 package identities | done by `tools/omamobile-rename`; on-disk paths, unit names and `linux-omamobile` deliberately unchanged |

Built in CI run 49902244114 (GitHub `ubuntu-24.04-arm`, makepkg with each package's own
`check()`), evidence level **built + automated tests**, not on device:

| Package | Result |
| --- | --- |
| `materiux-base` | built |
| `materiux-device-cheetah` | built as a **development build** (`OMAMOBILE_BOOT_FILES=none`: no kernel boot files until the kernel is built in CI) |
| `materiux-boot-update`, `materiux-audio`, `materiux-sensors`, `materiux-waydroid` | built, package tests pass |
| `neard`, `lpac`, `libfprint` (2.1), `libcamera` (4.23) | built |

All passed `tools/check-built-packages`: no Omarchy/Hyprland/Omamobile dependencies; every fork sorts above ALARM (libfprint 2.1 > 2, libcamera 4.23 > 4).

Fixes found by building that are worth sending upstream: the audio UCM
test counted alsa-lib's error line; makepkg's default `srcdir` collides with
the device package's own `src/` directory.

Not built, and why:

| Package | Blocker | Who decides |
| --- | --- | --- |
| `materiux-gnss` (+ `modem`, `modem-sit`, `mmd`, which depend on it) | bionic shims built with Google's Android NDK; downloading it requires accepting Google's NDK terms | project owner |
| `materiux-speaker-tuning` | bionic helper built with the NDK (opt-in package) | project owner |
| `materiux-fingerprint` | the HAL bridge links against Google's **proprietary** libraries from the owner's own factory image; it can never be built in public CI | design: owner-side build step (as Omamobile does) |
| `mesa` | 26.2.4 is older than ALARM's 26.3.2; patches must be rebased | next M2 step |

### Kernel and boot files

- **Kernel:** `tools/build-kernel` builds the tag in `distribution/kernel.lock`
  (`kernel-2026.11.24` = `00860bdedea4`) with Omamobile's release recipe and
  the pinned Android clang (`hardware/omamobile/tools/toolchain.lock`), in
  the CI `kernel` job (x86-64; the clang is linux-x86 only). The package's
  own `stage` script checks the published tag and branch. The package keeps
  the name `linux-omamobile` and the `-omamobile` release suffix for now:
  Omamobile's `pkgver` and boot-update logic depend on them. The host's make,
  flex and bison come from the runner image, which is not pinned.
- **Boot files** for `materiux-device-cheetah` (dtbo, initramfs) are not
  staged yet. Omamobile's release initramfs starts from a checksum-pinned
  Alpine minirootfs, but `tools/alpine-fetch.py` (not imported) adds
  dropbear, kexec-tools and e2fsprogs from Alpine's index **without
  verifying the index signature**, checking each package only by the size
  that index states; its own RELEASES §9 lists pinning as open. The same
  initramfs draws Omarchy's boot logo (C7). Both move to **M3**: a lock
  file with every package's SHA-256 (or a signature check against Alpine's
  keys, kept in the repository), and our own splash. Until then
  `materiux-device-cheetah` stays a development build.
