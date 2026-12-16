# ADR-0002: Package naming, repositories and release channels

- Status: **accepted** as part of Milestone 1 (2026-12-16)
- Builds on: [ADR-0001](0001-foundation.md)

## 1. Package names

| Kind | Rule | Example |
| --- | --- | --- |
| Our own packages | `materiux-<function>` | `materiux-base`, `materiux-audio` |
| Device support | `materiux-device-<codename>` with `provides=(materiux-device)` and `conflicts=(materiux-device)` | `materiux-device-cheetah` |
| Kernel | `linux-materiux` (one kernel for every supported Tensor board, as upstream does) | `linux-materiux` |
| Patched forks of ALARM packages | Keep the upstream name so dependents resolve | `mesa`, `libfprint`, `libcamera` |
| Third-party software ALARM lacks | Upstream name | `catacomb`, `neard`, `lpac` |
| Rust services | `materiux-<name>d` for daemons; D-Bus names `org.materiux.<Name>1` (provisional with the project name) | `materiux-orientationd` |

Packages imported from Omamobile are renamed from `omamobile-*` on import
(porting plan C9). There is no installed base to migrate, so no
`replaces=` entries are needed.

## 2. Versions

- Our own packages: `pkgver` is semantic (`0.MINOR.PATCH` until the first
  stable release), in the PKGBUILD; `pkgrel` counts packaging-only changes.
- Patched forks: same `epoch:pkgver` as the ALARM package they replace,
  `pkgrel=<alarm pkgrel>.<ours>` (e.g. ALARM `1:26.3.2-1` → ours
  `1:26.3.2-1.1`). `vercmp` orders ours above the ALARM build it is based
  on, and below ALARM's next rebuild.
- **CI must fail** when an ALARM package in the pinned snapshot sorts above
  one of our forks (it would silently replace our patched build on
  `pacman -Syu`). To be implemented with the first fork in M2.

## 3. Repositories

`/etc/pacman.conf` order on a device:

```
[materiux]      ours, signed by the project key (docs/SIGNING.md)
[core] [extra] [alarm]   Arch Linux ARM, signed by archlinuxarm-keyring
```

No other repositories: no `[omarchy]`, `[omamobile]`, `[danctnix]` or
Kupfer repositories, at build time or on devices.

ALARM has no official dated archive. For reproducible releases we record
each release's ALARM database hashes (as in `docs/upstream-pins.toml`) and
keep our own mirror of the exact packages an image contains. Hosting is not
decided; it must serve plain static files over HTTPS.

## 4. Channels

| Channel | Fed by | Signed by | Promoted |
| --- | --- | --- | --- |
| `development` | every merge to `main` | CI subkey | automatically |
| `testing` | a tagged candidate | CI subkey | when the candidate's automated suite passes |
| `stable` | a `testing` set | release subkey, by a maintainer, offline | when the device acceptance table passes on hardware |

Each channel is its own repository path (`<host>/<channel>/aarch64`).
Devices follow one channel, switched by changing the `Server=` line.

## 5. Consequences

- Our forks must track ALARM rebuilds; the CI check in §2 makes that
  visible rather than silent.
- Keeping our own package mirror is a storage cost we accept in exchange
  for being able to rebuild any released image.
