# Trusted keys

| File | Fingerprint | Origin |
| --- | --- | --- |
| `archlinuxarm.gpg` | `68B3537F39A313B3E574D06777193F152BDBE6A6` (Arch Linux ARM build system) | Extracted from `archlinuxarm-keyring-20240419-2-any.pkg.tar.xz`, sha256 `3cb36869edfe413672a6e932cc55d7f8386e1a9d3b38663cfb3bc6fe0d146e21`, which matched the `[core]` database entry on 2026-12-16 |

Only the fingerprint above is trusted for verifying the ALARM rootfs
tarball (`distribution/builder/fetch-rootfs`). Changing this file or the
fingerprint is a reviewed change of its own.

The project's own `[materiux]` key does not exist yet; see
[docs/SIGNING.md](../../docs/SIGNING.md).
