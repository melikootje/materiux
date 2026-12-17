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
| C6 first-boot service | done: `materiux-firstboot` (keyring, host keys, owner account by SSH public key; passwords refused in the answers file). Not run on a device |
| C7 splash artwork | done: `distribution/splash/make-splash` (original, drawn by code); Omarchy's logo path removed from `bin/omamobile initramfs`. Seen only as a rendered preview, not on the panel |
| C8 rootfs package lists | done: `distribution/image/packages.headless`, `tools/build-image`; the forbidden-package check runs on every CI image build |
| C9 package identities | done by `tools/omamobile-rename`; on-disk paths, unit names and `linux-omamobile` deliberately unchanged |

Built in CI run 49916133035 (GitHub `ubuntu-24.04-arm`, makepkg with each package's own
`check()`), evidence level **built + automated tests**, not on device. Nothing
below has been tested on a device:

| Package | Result |
| --- | --- |
| `materiux-base` | built |
| `materiux-device-cheetah` | built as a **development build** (`OMAMOBILE_BOOT_FILES=none`: no dtbo or initramfs; boot files move to M3, see *Kernel and boot files*) |
| `materiux-boot-update`, `materiux-audio`, `materiux-sensors`, `materiux-waydroid` | built, package tests pass |
| `linux-omamobile` | `7.3.0rc6.r906.g00860bdedea4-1`, packed from the kernel job's staged kernel; package tests pass (see *Kernel and boot files*) |
| `materiux-gnss` | built with the CI bionic helpers (gnss shim, two stubs; no Pixel 9a client); package tests pass, including the aarch64 ELF check of the helpers |
| `materiux-modem`, `materiux-modem-sit`, `materiux-mmd` | built, package tests pass (simulator-dependent tests skip: no `SIT_SIM`, no ModemManager introspection XML) |
| `materiux-speaker-tuning` | built with the CI waves host; package tests pass. **Opt-in**: no default package depends on it and it enables nothing |
| `neard`, `lpac`, `libfprint` (2.1), `libcamera` (4.23) | built |
| `mesa`, `vulkan-panfrost`, `vulkan-mesa-implicit-layers` (`1:26.3.2-1.1`) | **rebased** from Omamobile's 26.2.4 onto ALARM's 26.3.2: 7 of 10 patches are upstream in 26.3 and dropped; G710, G78 and the panthor BO fix kept (fuzz 0). Tarball SHA-256 and release signature verified. Built in run 49924945885; whole pipeline green incl. upload in run 49929254842; fork guard passes (`1.1 > 1`). **Not run on the GPU** (see `hardware/omamobile/packages/mesa/README.md`) |

All passed `tools/check-built-packages`: no Omarchy/Hyprland/Omamobile dependencies; every fork sorts above ALARM (libfprint 2.1 > 2, libcamera 4.23 > 4).

**Bionic helpers (Android NDK).** The CI `bionic` job (x86-64; the NDK's
compilers are linux-x86_64 only) runs `tools/build-bionic --accept-google-terms`:
it fetches the NDK pinned in `hardware/omamobile/tools/ndk.lock` (r30,
30.0.16248370; size and SHA-256 checked by `fetch-ndk`), builds the
NDK-only targets, checks each is an aarch64 ELF and writes `SHA256SUMS`. The
result is cached on its inputs and uploaded as the `bionic-prebuilt`
artifact; the `packages` job re-checks the sums and copies each package's
part into its `bionic/prebuilt/` (ignored by git). The project owner accepted
Google's NDK terms for this download; the NDK is not committed or
redistributed. First built from source in run 49905824056 (NDK downloaded,
four helpers built); run 49916133035 used the cached result of the same
inputs.

| Target | Needs | Built |
| --- | --- | --- |
| gnss: `omamobile-fp-shim.so` (from `fingerprint/shim`), `stubs/*.so` | NDK only | CI |
| gnss: `omamobile-gnss-client` | NDK only, but Pixel 9a only | skipped; the package installs without it |
| speaker-tuning: `omamobile-waves-host` | NDK only | CI |
| fingerprint: `omamobile-fp-shim.so`, `omamobile-fp-bridge` | NDK **and** `CHROOT=` (libc, libdl, libbinder_ndk from the owner's factory image) | owner only: [OWNER_BUILD_FINGERPRINT](OWNER_BUILD_FINGERPRINT.md) (written, not run yet) |

Fixes found by building that are worth sending upstream: the audio UCM
test counted alsa-lib's error line; makepkg's default `srcdir` collides with
the device package's own `src/` directory; the `linux-omamobile` test still
expected the pre-rename `omamobile-boot-update` dependency (failed `check()`
in run 49905824056, fixed in `ce3edbb`).

Not built, and why:

| Package | Blocker | Who decides |
| --- | --- | --- |
| `materiux-fingerprint` | the HAL bridge links against Google's **proprietary** libraries from the owner's own factory image; it can never be built in public CI | owner-side step designed: `tools/build-fingerprint-owner`, [OWNER_BUILD_FINGERPRINT](OWNER_BUILD_FINGERPRINT.md); not run yet, and the built package is not published |

### Kernel and boot files

- **Kernel:** `tools/build-kernel` builds the tag in `distribution/kernel.lock`
  (`kernel-2026.11.24` = `00860bdedea4`) with Omamobile's release recipe and
  the pinned Android clang (`hardware/omamobile/tools/toolchain.lock`), in
  the CI `kernel` job (x86-64; the clang is linux-x86 only). The package's
  own `stage` script checks the published tag and branch. The package keeps
  the name `linux-omamobile` and the `-omamobile` release suffix for now:
  Omamobile's `pkgver` and boot-update logic depend on them. The host's make,
  flex and bison come from the runner image, which is not pinned.
  First built from source in run 49905024362 (43 min on a 4-core runner):
  release `7.3.0-rc6-omamobile-g00860bdedea4`, 906 commits, 1828 modules,
  10 board DTBs; `stage --verify` confirmed the tag on the published
  repository. Later runs restore it from the cache keyed on its inputs.
  **Not booted**: whether this build matches the kernel Omamobile ships
  byte for byte has not been compared.
- **Boot files** for `materiux-device-cheetah` (M3, CI run 49942784512):
  `tools/build-boot-files` builds the release initramfs, dtbo and 15
  overlays in the kernel job; the packages job re-checks them
  (`stage-boot-files --check`) and the device package is now built with
  them, no longer as a development build. The initramfs's Alpine packages
  come only from `tools/alpine.lock` (15 packages, Alpine 3.24.2): Materiux's
  `tools/alpine-fetch.py --lock` verified the APKINDEX RSA signatures with
  the pinned minirootfs's keys and each package's control hash against that
  index; builds then check each file's SHA-256. Checked in the built package:
  the splash is ours (same SHA-256 as a local render), and there are no
  builder SSH keys. **Not booted**: whether this initramfs brings the phone
  up is an on-device question (M3 acceptance).
