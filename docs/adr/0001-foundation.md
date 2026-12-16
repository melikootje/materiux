# ADR-0001: Distribution foundation

- Status: **proposed** (awaiting maintainer sign-off)
- Date: 2026-12-16
- Evidence: [FOUNDATION_EVALUATION](../FOUNDATION_EVALUATION.md) (source inspection only)

## Context

The brief asked whether to fork Omamobile and strip Omarchy/Hyprland, or to
start from a mobile Arch Linux ARM distribution and import Omamobile's
Pixel 7 Pro hardware enablement. Candidates: DanctNIX, Kupfer, Catacomb's
image builder, vanilla ALARM.

## Decision

Vanilla Arch Linux ARM plus our own signed `[materiux]` repository.
Omamobile's hardware packages are imported with history into
`hardware/omamobile/` and adapted. Catacomb is built from upstream source.
No runtime dependency on DanctNIX, Kupfer, Omarchy or Omamobile servers.

## Alternatives

- **Fork Omamobile:** same base distribution, but carries ~700 files of
  Omarchy shell and patch machinery to delete; weaker project identity.
- **DanctNIX:** Pine64-focused, one maintainer, no Android boot-image model;
  useful only for its Catacomb PKGBUILDs.
- **Kupfer:** Qualcomm-only, low activity, unsigned repositories.
- **Catacomb builder:** PinePhone/FP5 U-Boot model; fetches keyrings
  unpinned at build time. Its profile layout is worth copying.

## Consequences

- We own hardware sync tooling and must rebase Mesa (26.2.4 → 26.3.2).
- Revisit if hardware re-sync exceeds ~1 maintainer-day per Omamobile kernel
  release.
