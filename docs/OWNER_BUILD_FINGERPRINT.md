# Owner-side build: materiux-fingerprint

Status 2026-12-16: designed and written (`tools/build-fingerprint-owner`);
**not run yet**, on any host. Nothing here has been tested on a device.

## Why public CI does not build it

`materiux-fingerprint` (`hardware/omamobile/packages/omamobile-fingerprint`)
installs two bionic programs built from `hardware/omamobile/fingerprint/`:

| Program | Links against |
| --- | --- |
| `omamobile-fp-shim.so` (preloaded into the HAL's processes) | `libc.so`, `libdl.so` from the phone's `com.android.runtime` |
| `omamobile-fp-bridge` (the HAL client fprintd's `omamobile_udfps` driver talks to) | `libbinder_ndk.so`, `libc.so` from the phone's `/system` |

`hardware/omamobile/fingerprint/Makefile` requires `CHROOT=`: those libraries
are taken from Google's proprietary files, which
`hardware/omamobile/tools/extract-fingerprint-vendor` extracts from the
owner's own factory image. They cannot be downloaded in public CI, and the
project never commits or redistributes them. So the package's `./install`
fails without `prebuilt/omamobile-fp-shim.so` and `prebuilt/omamobile-fp-bridge`,
on purpose, and the package is not in `distribution/build-list`.

The other bionic helpers (gnss shim and stubs, speaker-tuning's waves host)
need only Google's NDK and are built in CI by `tools/build-bionic`.

## The step

On an x86-64 Linux machine (the NDK's compilers are linux-x86_64 only), with
docker able to run `linux/arm64` containers for the package build:

```bash
tools/build-fingerprint-owner --factory-zip ~/Downloads/cheetah-<build>-factory-<sha>.zip --accept-google-terms
```

or, with a vendor tree extracted earlier:

```bash
tools/build-fingerprint-owner --vendor-root out/owner/fingerprint-vendor/root
```

It:

1. refuses to start unless every directory it writes is ignored by git
   (`out/owner/fingerprint-vendor/`, the package's `prebuilt/`,
   `out/repo/aarch64/`);
2. with `--factory-zip`, runs `extract-fingerprint-vendor -d cheetah` into
   `out/owner/fingerprint-vendor/` (`root/`, `MANIFEST`, `SOURCE`), and checks
   the three libraries above are in the tree;
3. fetches the pinned NDK (`hardware/omamobile/tools/ndk.lock`, SHA-256 and
   size checked by `fetch-ndk`; `--accept-google-terms` only for the first
   download, as the owner's own acceptance of Google's terms);
4. runs `make -C hardware/omamobile/fingerprint NDK=... CHROOT=...` into the
   package's `prebuilt/`, with build paths mapped out of the binaries, and
   checks that exactly the two programs came out, both aarch64;
5. unless `--no-package`, builds the builder image and runs
   `tools/build-packages hardware/omamobile/packages/omamobile-fingerprint`.

It never uploads, pushes or publishes. The vendor tree reaches the phone
only through `hardware/omamobile/tools/phone-provision` (as
`/usr/lib/omamobile-fp/{root,MANIFEST,SOURCE}`); the package carries none of
it.

## What the package contains, and publishing it

The package holds Materiux/Omamobile code (MIT) and the two programs. The
programs contain no Google code: linking records only the library names
(`DT_NEEDED`) and versioned symbol references. They are, however, built
against one particular factory image, and the build has not been reviewed
for redistribution. Until the owner decides otherwise, the built package
stays on the owner's machine and phone and is **not** added to any public
repository or release.

## Rules for this step

- Never commit anything under `out/`, the package's `prebuilt/` or a
  factory image; `.gitignore` covers them and the script checks it.
- Run it only on the owner's own factory image for their own phone.
- Record in the porting plan only what a named run showed.
