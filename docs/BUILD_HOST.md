<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
# Local build host

CI builds every push and is the record. For development, packages, the
kernel and images are built on a local x86_64 Linux machine over SSH,
with the same scripts and pinned containers as CI, and installed on the
phone from there. The owner's machine: CachyOS, i7-12700, Docker.

## One-time setup (needs root, so the owner runs it)

Docker, with the build user in the `docker` group. Then arm64 emulation
for the aarch64 builder image (`tools/build-builder`):

```bash
sudo pacman -S --needed qemu-user-static qemu-user-static-binfmt
```

The package registers qemu with the flags `FP`. The builder installs
build dependencies through `sudo` inside the container, and a setuid
program under emulation needs the `C` flag as well (credentials from the
binary, not from qemu), or `sudo` fails with "effective uid is not 0".
An `/etc/binfmt.d` file of the same name replaces the package's:

```bash
sed 's/:FP$/:FPC/' /usr/lib/binfmt.d/qemu-aarch64-static.conf | sudo tee /etc/binfmt.d/qemu-aarch64-static.conf >/dev/null && sudo systemctl restart systemd-binfmt
```

Check: `cat /proc/sys/fs/binfmt_misc/qemu-aarch64` shows `flags: POCF`
(or the same letters in another order), and
`docker run --rm --platform linux/arm64 docker.io/library/alpine uname -m`
prints `aarch64`.

## Times measured on the owner's machine (2026-12-17)

| Step | Time |
| --- | --- |
| `tools/build-builder` (aarch64 image, emulated) | 8 min 22 s |
| `tools/build-packages` materiux-base + materiux-firstboot | 1 min 11 s |
| Kernel, clean (`tools/build-kernel-container`, cross-compiled, no emulation) | 582 s |
| `tools/pack-kernel` | 9 s |
