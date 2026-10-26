# Stage 5D · A City That Breathes

## Delivered

- One reusable, original vector illustration code module serving five fictional districts, plus the previous interactive Old Market environment. No third-party images, fonts or sound in offline preview.
- Costed travel network: 6 districts / 8 links. Walking requires one time per edge and one energy per edge; shared transit costs one time and fare of `round((18 + 28 * legs) * price_index)` in the fictional currency. This makes travel an opportunity cost instead of free teleportation in the main interface.
- 12 authored moments (two per district) with 3 choices per moment, explicit preconditions, direct effects and deferred reflection after 4–9 weeks. Different people can rationally disagree. No moral meter.
- Browser optional very quiet synthesized ambiance, off by default and disabled when backgrounded; no external audio files. Native Godot does not yet include this audio feature.
- Browser schema 8 and native schema 8 migrate older saved lives, preserving historical narrative and financial state. The engine retains the low-level `travel()` helper for compatibility with prior test scaffolding; all visible browser travel buttons now use `journey()`.
- Automated tests for affordability, no mutation on failure, authentic life-history records, migration, delayed outcomes and mortality; native city acceptance script awaits CI validation.

## Artistic & technical limitations

The illustrations are aesthetic hypotheses for a fictional city, not claims about Ghanaian architectural authenticity. Real cultural reviewers must inspect signs, streets, population representation, and institutional details before release. The scene does not currently include walkable 3D characters or free-roaming avatars; it is a hub-navigation presentation of the existing life sim. Native Godot is still a blockout with a different rendering system. No guaranteed sound support in embedded browser viewers.

## Follow-on production / version 1 acceptance

1. Artistic authenticity review and mobile performance test on multiple devices.
2. Narrative event expansion, meaningful mid/late-career arcs, thorough outcome balancing and longer complete lifetime playtests.
3. Accessibility audit including contrast, no autoplay audio, keyboard and screen-reader text.
4. Native feature parity audit and distribution builds.
5. No production-release label until complete life loops and cross-platform UI pass multiple independent testers.
