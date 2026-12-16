# Foundation evaluation (Milestone 0)

Status: **draft for decision**, 2026-12-16.
Evidence level: **source inspection and repository metadata only.** Nothing
here was compiled, booted or run on a Pixel 7 Pro. Hardware status quoted
from Omamobile is Omamobile's own claim, not something this project has
verified. Exact revisions: [upstream-pins.toml](upstream-pins.toml).

"Materiux" (the name of this working directory) is used as a provisional
project name throughout. It is not a decided brand.

## 1. Question

Should the distribution be (A) a fork of Omamobile with Omarchy and Hyprland
stripped out, or (B) built on an existing ARM Arch foundation with
Omamobile's Pixel 7 Pro hardware enablement imported selectively? If B,
which foundation?

## 2. Short answer

**Option B, with vanilla Arch Linux ARM as the foundation**, our own signed
`[materiux]` repository on top, Catacomb taken from upstream source (its
PKGBUILD is in DanctNIX), and Omamobile's hardware packages imported with
history into `hardware/` and maintained as a tracked downstream.

The key finding that makes this cheap: **Omamobile is already vanilla Arch
Linux ARM plus two overlay repositories** (`[omarchy]` and `[omamobile]`).
It does not use DanctNIX or Kupfer. So "option B on vanilla ALARM" and
"option A done properly" converge on almost the same package graph. The
difference is what we carry: B starts from an empty tree and imports only
hardware paths; A starts with 1,529 commits of Omarchy-shaped shell, apps,
installer and docs that we would spend months deleting.

The hardware maintenance cost of B is **not** substantially higher than A
(section 6), so the decision stands, with one condition: we keep Omamobile
as a pinned upstream and sync hardware fixes from it on a schedule.

## 3. Candidates inspected

### 3.1 Vanilla Arch Linux ARM

| Criterion | Finding |
| --- | --- |
| Maintenance | Live; `core`/`extra`/`alarm` databases fetched 2026-12-16 (13,247 packages in `extra`). |
| Package availability | Has everything the shell needs at the base level: `quickshell 0.3.2`, `waydroid 1.6.3`, `lxc 7.0.0`, `phoc`/`phosh 0.59.0`, `wlroots0.20 0.20.2`, `qt6-base 6.12.1`, `mesa 26.3.2`, `squeekboard`, `fprintd`, `libfprint 1.94.100`, `libcamera 0.7.2`, `modemmanager 1.24.2`, `iio-sensor-proxy`, `feedbackd`, `pipewire`, `wireplumber`, `greetd`, `flatpak`, `matugen`, `gnome-calls`, `chatty`, `android-tools`, `linux-firmware-other` (Mali CSF firmware). |
| Missing | `catacomb` and its tools, `neard`, `qrtr`/`rmtfs`/`pd-mapper`/`tqftpserv`, `hexagonrpc`, `lpac`, `wlrctl`, `mkbootimg`. None are hard to package. |
| Mobile infrastructure | None. No device packages, no phone kernels, no image builder. |
| Device porting / kernel / firmware | None for phones. Omamobile supplies all of this for cheetah already. |
| Image building | `os.archlinuxarm.org` rootfs tarballs; `pacstrap` works. |
| Cross-compilation | Not provided; native aarch64 or qemu-user builds. |
| Catacomb / Phoc | Phoc yes; Catacomb no. |
| Security / updates | Packages signed (`archlinuxarm-keyring`). Known historic concern: ALARM mirrors serve over plain HTTP; integrity relies on package signatures. |
| Long-term | The base the other three candidates already depend on. Largest community. |
| Licensing | Per package; standard Arch practice. |

### 3.2 DanctNIX

| Criterion | Finding |
| --- | --- |
| Maintenance | `danctnix-packages` active (228 commits in 2026, latest 2026-12-12). Practically **one maintainer** (Danct12) with occasional contributors; Catacomb's author pushes Catacomb package updates there. The old `Pine64-Arch` repo is now docs and tooling only. |
| Package availability | 116 packages in `[danctnix]`. The separate `[phosh]` and `[plasma]` databases are now empty (consolidated). Several key packages (phoc, phosh, modemmanager, feedbackd, greetd) are duplicates or forks of what ALARM already has. |
| Mobile infrastructure | Strong for **Pine64** (PinePhone, PinePhone Pro, PineTab, PineTab 2): `device-pine64-*`, `linux-megi`, `uboot-*`, `eg25-manager`, Megapixels. Also mobile UI metas for Phosh, Plasma Mobile, Sxmo and Catacomb. |
| Device porting | Per-device `device-*` packages; U-Boot plus SD/eMMC `dd` images. No Android boot-image (ABL, `vendor_boot`, AVB) model at all. |
| Catacomb | Yes: `catacomb 1.7.1`, `epitaph`, `tzompantli`, `tabula`, `gorm`, `pinax`, `aevum`, `tremor`. |
| Quickshell / Waydroid | Not carried; come from ALARM. |
| Ease of importing Omamobile | No help: nothing gs201-specific, different boot model. |
| Security | Signed repo (`danctnix-keyring`). |
| Long-term | Bus factor of one; Pine64-focused. Depending on its repo at runtime would tie our release cadence to one person's priorities for packages we mostly don't need. |

### 3.3 Kupfer Linux

| Criterion | Finding |
| --- | --- |
| Maintenance | Low. `kupferbootstrap` (Python): 3 commits in 2026, last 2026-04-10. `pkgbuilds`: 26 commits in 2026, last 2026-09-27. |
| Device porting | The best-designed of the four for Android phones: device/flavour profiles, `boot.img` and fastboot flows. But **Qualcomm-only** (`msm8916`, `msm8953`, `sdm670`, `sdm845`). No Exynos/Tensor. |
| Image building | `kupferbootstrap` drives makepkg, pacstrap, chroot, mkfs and fastboot; supports cross-builds via binfmt. Python and Docker required on the host. |
| Security | **Every repository in `repos.yml` is `SigLevel: Never`** (unsigned packages, served from a GitLab raw URL). That alone rules it out as a runtime foundation. |
| Catacomb / Phoc | Phosh and Plasma Mobile packages; no Catacomb. |
| Verdict | Use as **design reference** for device profiles only. Do not depend on it. |

### 3.4 Catacomb's image builder

| Criterion | Finding |
| --- | --- |
| What it is | A web front end (catacombing.org/builder) over **Isotopia** (Rust dispatcher, 34 commits) and **arch-pin64-build** (a 442-line `build.sh`, GPL-3.0, derived from DanctNIX's builder per its copyright header). |
| Devices | PinePhone, PinePhone Pro, PineTab, PineTab 2, Fairphone 5 (alpha). |
| Modularity | Good idea worth copying: `ui/<profile>/{packages,postinstall}` and `devices/<device>/{config,packages}` composed at build time. |
| Security | The script fetches the DanctNIX and Catacomb keyrings with `curl` from `raw.githubusercontent.com` at build time, unpinned, then `pacman-key --lsign-key`s them. That breaks our "no unaudited remote bootstrap" rule. |
| Boot model | U-Boot + `dd`; FP5 uses a U-Boot image flashed to `boot`. Not the Pixel ABL path. |
| Verdict | **Reference for the profile layout**, not a dependency. |

## 4. Weighted comparison

Scores 1 (poor) to 5 (strong), from the evidence above. Weights reflect the
project's goals: independence, the Pixel 7 Pro and a signed, maintainable
release.

| Criterion | Weight | ALARM | DanctNIX | Kupfer | Catacomb builder |
| --- | --- | --- | --- | --- | --- |
| Maintenance activity | 15 | 5 | 4 | 2 | 3 |
| Package availability / repo reliability | 15 | 5 | 3 | 2 | 3 (uses ALARM + DanctNIX) |
| Mobile infrastructure | 10 | 1 | 4 | 3 | 3 |
| Device-porting architecture fit for Pixel | 10 | 2 | 1 | 3 | 1 |
| Kernel / firmware packaging for gs201 | 5 | 1 | 1 | 1 | 1 |
| Image building | 5 | 2 | 3 | 4 | 4 |
| Catacomb + Phoc | 5 | 3 | 5 | 2 | 4 |
| Quickshell + Waydroid | 10 | 5 | 3 (via ALARM) | 2 | 3 (via ALARM) |
| Ease of importing Omamobile hardware | 10 | **5** (same base) | 3 | 2 | 3 |
| Security / update / recovery | 10 | 4 | 4 | 1 | 2 |
| Licensing clarity | 5 | 4 | 4 | 4 | 4 |
| **Weighted total (/500)** | 100 | **385** | 315 | 220 | 280 |

Scores are judgement on inspected evidence, not measurements. The ranking is
robust to reasonable weight changes because ALARM leads on the four
highest-weighted rows and the other three candidates sit on top of ALARM
anyway.

## 5. Decision (proposed; recorded as ADR-0001)

1. **Base:** vanilla Arch Linux ARM `core`, `extra`, `alarm`, pinned by date
   snapshot for each release.
2. **Our repository:** `[materiux]`, signed with our own key, containing:
   imported hardware packages, Catacomb and its dependencies built from
   upstream source, Phoc only if it wins Milestone 4, the shell, Rust
   services, and patched forks (`mesa`, `libfprint`, `libcamera`, kernel).
3. **No runtime dependency** on DanctNIX, Kupfer, Omarchy or Omamobile
   infrastructure. DanctNIX's Catacomb PKGBUILDs are a starting point for
   ours (attribution kept). Kupfer's device-profile model and the Catacomb
   builder's `ui/`+`devices/` composition inform our image builder design.
4. **Image builder:** our own, derived from Omamobile's
   `tools/build-rootfs` + `rootfs/build-inside` + `bin/omamobile images`
   (MIT), because those are the only inspected tools that already produce
   gs201 ABL boot images, AVB footers and the storage guard.

## 6. Direct fork (A) versus independent foundation (B)

| Aspect | A: fork Omamobile, strip | B: ALARM + import hardware |
| --- | --- | --- |
| Starting tree | 1,529 commits; shell, Omarchy patches (38 files in `patches/omarchy`), `omamobile-omarchy` (141 files), `omamobile-shell` (507 files), apps, AI/voice packages, 18 device ports | Empty tree; import ~15 hardware package paths and device/cheetah with history |
| Package base | ALARM + `[omarchy]` + `[omamobile]` | ALARM + `[materiux]` |
| Removing Omarchy | Delete or rewrite every coupling point, then prove nothing reaches back (e.g. `omamobile-firstboot` sources Omarchy install leaves; rootfs pulls `omarchy`, `omarchy-settings`, `voxtype-bin` from `[omarchy]`) | Coupling points are rewritten as they are imported (list in [HARDWARE_PORTING_PLAN](HARDWARE_PORTING_PLAN.md) §3); nothing else arrives |
| Hardware sync with upstream | `git merge` from Omamobile, then conflicts in every deleted area | Cherry-pick or re-import per path (`git subtree`-style); conflicts only where we changed hardware code |
| Git history / attribution | Kept automatically | Kept by importing with path-filtered history (not squashed copies) |
| Governance independence | Fork carries upstream's identity, branding, issue numbers and docs throughout | Clean project identity from day one |
| Hardware maintenance cost | Lowest initially | Slightly higher: we own the import and sync tooling |

**Finding on the revision's condition:** the independent foundation does
**not** introduce substantially greater hardware maintenance complexity,
because (a) the base distribution is identical, (b) the cheetah hardware
packages have few graphical-session couplings (9 of 70 files in
`omamobile-device-cheetah` mention Hyprland/Omarchy, mostly comments; 0 in
`omamobile-audio`, `-gnss`, `-modem`, `-mmd`, `linux-omamobile`), and (c)
the kernel is already a separate repository we can follow by tag. The real
extra costs are the sync tooling and re-basing `mesa` (Omamobile pins
26.2.4; ALARM is at 26.3.2). Both are bounded.

Reconsider this decision if, during Milestone 2, re-syncing Omamobile
hardware changes takes more than roughly one maintainer-day per upstream
release, or if Omamobile moves hardware logic into Omarchy-specific code.

## 7. Risks

- **Single-upstream dependency for hardware.** Almost all Pixel 7 Pro
  enablement comes from one project with one dominant author (Derek Ross:
  393 of the commits touching the cheetah hardware paths). Mitigation: own
  the imported code, upstream kernel patches to mainline where possible.
- **Proprietary blobs in chroots.** GNSS, fingerprint HAL, modem SIT stack
  and speaker protection run Google's binaries from the user's own factory
  image in vendor chroots. We can't redistribute those; our installer must
  keep extracting them on the user's machine as Omamobile does.
- **Emergency calls do not work** on Omamobile's cheetah today (their
  README: 911/112 not working). No release of ours may be described as
  suitable for primary-phone use until this is qualified.
- **Phoc lacks `ext-session-lock-v1`** (section 5 of
  [ARCHITECTURE](ARCHITECTURE.md)); Catacomb lacks
  `wlr-foreign-toplevel-management`. Both affect Milestone 4.
- **Python runtime.** 30 executables in the imported hardware packages are
  Python. Existing services may keep it; new services must not add it.
