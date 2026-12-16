# Image builder design

Status: design, Milestone 1 (2026-12-16). Implemented so far: the verified
package builder (`distribution/builder/`, `tools/build-builder`,
`tools/build-packages`). The root image and boot-image stages come in M2/M3.

## 1. Pipeline

```
fetch-rootfs ──► builder image ──► build-packages ──► out/repo (unsigned)
 (sig + sha256)   (ALARM aarch64)                         │
                                                          ▼ sign (docs/SIGNING.md)
device profile ─┐                                    [materiux] repo
ui profile     ─┼──► build-rootfs (pacstrap) ──► rootfs.img + MANIFEST
channel        ─┘                                         │
kernel package ──► build-boot-images ──► boot/init_boot/vendor_boot/
                    (from Omamobile's        vendor_kernel_boot/dtbo (+AVB footers)
                     bin/omamobile images)                │
                                                          ▼
                                               release bundle + SHA256SUMS (+ sig)
                                                          │
                                                          ▼
                                     installer (fastboot: slot B + userdata only)
```

## 2. Inputs are pinned and verified

| Input | Pin | Verification |
| --- | --- | --- |
| ALARM rootfs | `distribution/builder/rootfs.lock` (URL, SHA-256, signer) | OpenPGP signature by the ALARM key in `distribution/keys/` plus SHA-256 |
| ALARM packages | database hashes per release | pacman signature checks (`archlinuxarm-keyring`) |
| Our packages | git revision | built in CI, signed per channel |
| Kernel | `linux-materiux` tag | built from tag in CI |
| Proprietary firmware | none: never an input | extracted on the owner's machine from their own factory image |

No step downloads and executes a script from the network. No step trusts a
key it did not get from the repository.

## 3. Profiles

Borrowed idea: Catacomb's `arch-pin64-build` composes `devices/<device>`
and `ui/<profile>` package lists. Ours, reimplemented:

```
distribution/profiles/
  devices/cheetah.conf      # DEVICE_PACKAGE, extra packages, descriptor path
  ui/barebones.list         # M3: nothing graphical
  ui/catacomb-eval.list     # M4 evaluation sessions only
  ui/phoc-eval.list
  ui/materiux.list          # the product shell, from M5
```

The device descriptor stays Omamobile's data-only `device.conf` format
(see [DEVICE_BOOT_ARCHITECTURE](DEVICE_BOOT_ARCHITECTURE.md)).

## 4. Outputs

- `rootfs.img` (ext4 first; f2fs/LUKS evaluated in M3) and a `MANIFEST`
  listing every package and version, the ALARM database hashes, the git
  revision and the kernel release. CI fails if the manifest contains
  `omarchy*`, `hyprland*`, `aquamarine*` or any `omamobile*` name.
- Boot images for slot B with the AVB footer parameters from the
  descriptor.
- A release bundle the installer consumes offline.

## 5. Where it runs

- CI: GitHub-hosted `ubuntu-24.04-arm` runners (native aarch64, no
  emulation), Docker.
- Developers: any aarch64 Docker host (Apple silicon with Colima/Docker
  Desktop works); x86_64 hosts need binfmt + qemu-user and are slow.
- Root image assembly needs a privileged container (loop devices,
  `pacstrap` mounts), as Omamobile's `rootfs/build-inside` does.
