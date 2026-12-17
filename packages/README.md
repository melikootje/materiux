# Packages

One directory per pacman package, built by `tools/build-packages` in the
aarch64 builder (`tools/build-builder`). Naming and versioning rules:
[ADR-0002](../docs/adr/0002-packages-repositories-channels.md).

## Build cache

`tools/build-packages` does not rebuild a package whose inputs are
unchanged: it copies the packages built earlier from `out/pkgcache/<key>/`.
The key is a SHA-256 over:

- the build environment: `distribution/builder/rootfs.lock`, its
  `Containerfile`, `tools/build-packages` itself, and the ISO week;
- the `distribution/build-list` entry (directory and settings);
- every file in the package directory, git-ignored prebuilt files
  (kernel, bionic helpers) included;
- the keys of the packages in the same run that provide its `depends`,
  `makedepends` or `checkdepends`, so a change to one package rebuilds
  everything built against it.

The week is in the key because the builder image runs `pacman -Syu`: a
cached package may have been built against older ALARM libraries, so
everything is rebuilt at least once a week. A manual CI run with
`full_rebuild` (Actions → ci → Run workflow) ignores the cache, as does
`MATERIUX_NO_CACHE=1` locally. Each run prunes cache entries it did not
use. In CI the cache is saved under a new key per run and the newest one
is restored.
