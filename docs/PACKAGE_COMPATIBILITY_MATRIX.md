# Package compatibility matrix

Status: Milestone 0, 2026-12-16. **Every row is a version/metadata
comparison.** No package listed here has been built or installed by this
project. "Expected" means "plausible from metadata", never "verified".

Repository snapshots and their hashes: [upstream-pins.toml](upstream-pins.toml).

## 1. Omamobile's own and patched packages against current ALARM

| Package | Omamobile | ALARM (2026-12-16) | DanctNIX | Assessment | Action |
| --- | --- | --- | --- | --- | --- |
| `mesa` (+3 patches, Mali-G710/panthor) | 26.2.4 (10 patches) | 26.3.2 | – | **Rebased to 26.3.2** (pkgrel 1.1): 7 patches upstream, 3 kept. **Built in CI.** | Test `eglinfo`/`vulkaninfo` on device |
| `libfprint` (+udfps driver) | 1.94.100 (pkgrel 1.7) | 1.94.100-2 | – | Same base version; **Omamobile's pkgrel sorted below ALARM's**. Ours is 2.1. **Built in CI.** | Done |
| `libcamera` (+58 patches) | 0.7.2 (pkgrel 4.23) | 0.7.2-4 | – | Same base version; all patches apply. **Built in CI.** | Review patches |
| `neard` (patched) | 0.20 | absent | – | Not in ALARM. **Built in CI.** | Done |
| `lpac` | 2.3.0 snapshot | absent | – | Optional eSIM. **Built in CI.** | Done |
| `qrtr`, `rmtfs`, `pd-mapper`, `tqftpserv`, `hexagonrpc` | various | absent | – | Qualcomm only. | Drop for cheetah |
| `hyprland` (patched) | 0.57.0 | 0.57.2 | – | Not wanted. | Drop |
| `wlrctl` (patched) | 0.2.2 | absent | – | Hyprland-era remote control. | Drop |
| `linux-omamobile` | kernel-2026.11.24 | – | – | Our kernel. | Rename, build from tag |

## 2. Hardware packages: runtime dependencies against ALARM

| Our package (from) | Dependencies not satisfied by ALARM | Status |
| --- | --- | --- |
| device-cheetah (`omamobile-device-cheetah`) | `omamobile-keyring` | Replace with our keyring |
| audio (`omamobile-audio`) | none (`pipewire`, `wireplumber`, `alsa-ucm-conf`, `swh-plugins` present) | Expected OK |
| sensors (`omamobile-sensors`) | `hyprland` (removed with autorotate) | Adapt |
| gnss (`omamobile-gnss`) | none (`geoclue 2.8.2`, `gpsd 3.28` present) | Expected OK |
| fingerprint (`omamobile-fingerprint`) | patched `libfprint` | Ours |
| modem (`omamobile-modem`) | `omamobile-modem-policy` (provided by device pkg) | Rename |
| modem-sit (`omamobile-modem-sit`) | `lpac` (optional) | Package |
| mmd (`omamobile-mmd`) | conflicts `modemmanager` | Keep conflict |
| boot-update (`omamobile-boot-update`) | none (`dtc`, `lz4`, `cpio`, `android-tools` present) | Expected OK |
| waydroid (`omamobile-waydroid`) | none (`waydroid 1.6.3`, `lxc 7.0.0`) | Expected OK |

## 3. Graphical-session candidates

| Package | ALARM | DanctNIX | Notes |
| --- | --- | --- | --- |
| `quickshell` | 0.3.2 | – | Present in ALARM. |
| `catacomb` | – | 1.7.1 | Build from upstream source in `[materiux]`. GPL-3.0-only. |
| Catacomb tools (`epitaph`, `tzompantli`, `tabula`, `gorm`, `pinax`, `aevum`, `tremor`) | – | yes | Only for the Milestone 4 reference session, not the product. |
| `phoc` / `phosh` | 0.59.0 | 0.59.0 | Phoc from ALARM for evaluation. |
| `wlroots0.20` | 0.20.2 | – | Phoc embeds 0.20.2 + 5 patches by default. |
| `squeekboard` | 1.43.1 | – | Omamobile ships GPL layouts for it. |
| `qt6-base`, `qt6-declarative` | 6.12.1 | `qt6-base-es2` 6.12.1 | ALARM Qt uses desktop GL; DanctNIX ships a GLES2 build. **Which one Panthor needs for Quickshell must be measured.** |
| `matugen` | 4.2.0 | – | Candidate Material You generator (licence and algorithm fidelity to be audited, see design-system work). |
| `greetd` | 0.10.3 | 0.10.3 | Candidate session starter (replaces SDDM). |
| `feedbackd` | 0.8.9 | 0.8.11 | Haptics daemon used for CS40L26A. |
| `flatpak` | 1.18.6 | – | Milestone 9. |

## 4. ABI and conflict risks to check in Milestone 2

1. `mesa` provides/replaces/conflicts: Omamobile's split package overrides
   ALARM's `mesa`, `vulkan-panfrost`; pacman must prefer `[materiux]` (repo
   order) and our `pkgrel` must stay ahead of ALARM's to avoid silent
   replacement on `-Syu`.
2. `libfprint` and `libcamera` ditto: same version as ALARM means an ALARM
   `pkgrel` bump would silently replace our patched build. Use a distinct
   `pkgrel` scheme (`N.M`, as Omamobile does) and a CI check.
3. `omamobile-sensors` *provides* `iio-sensor-proxy`: keep that, so desktop
   consumers keep working.
4. The openssl 3 → 4 transition noted in Omamobile's builder (2026-11-12):
   rebuild all our C packages against current ALARM in one batch.
5. Kernel modules vs. `kernel-modules-hook` behaviour (Omamobile's boot
   update already handles stale module directories).
