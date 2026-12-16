# Signing

Status: procedure defined in Milestone 1 (2026-12-16). **No project key
exists yet.** Creating it is the project owner's job, on their own machine,
following §2. Packages built today (`out/repo`) are unsigned and must not
be installed on a device that holds personal data.

## 1. Keys

| Key | Purpose | Where it lives |
| --- | --- | --- |
| Primary (certify only), ed25519 | Certifies subkeys; revocation | Offline: encrypted storage plus a paper or hardware backup. Never on a networked machine after the ceremony. |
| Release signing subkey | Signs `stable` packages and databases, release images | Hardware token (e.g. OpenPGP smartcard) held by a maintainer |
| CI signing subkey | Signs `development` and `testing` | GitHub Actions secret, scoped to an environment that only runs on `main` and tags |

Devices trust the primary key through `materiux-keyring` (`*.gpg`,
`*-trusted`, `*-revoked`, the same layout as `archlinuxarm-keyring`).
Revoking a leaked CI subkey therefore needs only a keyring update, not a
new trust root.

## 2. Ceremony (owner, once)

1. On an offline machine (or a live USB with networking disabled), with
   GnuPG 2.4 or Sequoia:
   create an ed25519 certify-only primary with the project's name and a
   project (not personal) email; set a 3-year expiry.
2. Add two signing subkeys (release, CI), 1-year expiry.
3. Generate a revocation certificate; store it with the primary.
4. Export: the public key (for `materiux-keyring`), the CI subkey's secret
   part alone (`--export-secret-subkeys <CI-subkey>!`), the release subkey
   to the hardware token.
5. Record the primary fingerprint in `distribution/keys/README.md` and in
   this file, in a commit signed by the owner.
6. Add the CI subkey as an Actions secret in a protected environment.

## 3. What gets signed

- Every package file (`.sig` beside it) and every repository database.
- Release images and their `SHA256SUMS`.
- Git tags for releases.

## 4. Verification

- Devices: `SigLevel = Required DatabaseRequired` for `[materiux]`.
- Builds: inputs are verified before use, e.g. the ALARM rootfs by
  `distribution/builder/fetch-rootfs` against the pinned ALARM key
  `68B3537F39A313B3E574D06777193F152BDBE6A6` and a pinned SHA-256.
