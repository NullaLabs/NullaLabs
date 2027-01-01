# Public Profile Asset Catalog

This catalog identifies the role of assets stored in the profile repository root. It is a classification index, not an instruction to delete or rename assets.

## Institutional identity and brand assets
- `header-ethernium-v10.svg`, `header-ethernium.svg`: profile header variants. The README currently uses v10.
- `ethernium-brand-logo1.png`, `ethernium-logo-brand.png`: same Git blob; preserve both public paths until inbound URL use is inventoried.
- `ethernium-brand-roots.png`, `ethernium-roots-brand.png`: same Git blob; preserve both public paths until inbound URL use is inventoried.
- `ethernium-emblem-circle.png`, `ethernium-seal-brand.png`: same Git blob; preserve both public paths until inbound URL use is inventoried.
- `Nemeth-mark.png`, `ethernium-hologram.png`, `ethernium-sentinel.svg`, `core-initiatives.svg`, `sovereign-matrix.svg`, `system-telemetry.svg`: institutional identity, architecture, and status artwork.

## Project identity assets
- `logo-kaptura.png`, `kaptura-cinema-loop.gif`, `kaptura-video-hud.svg`: KAPTURA product visuals.
- `logo-fontforge.png`: Fonts Forge product visual.
- `logo-chronolith.png`, `logo-chronolith-card.svg`, `logo-seneschal.png`, `logo-seneschal-card.svg`, `logo-conekta.png`, `card-conekta.svg`, `logo-orb-antivirus.png`: separate project or product identities.

## Scientific demo and public presentation
- `demo/`: interactive scientific demo and its runtime source, vendor assets, tests, and evidence.
- `badges/` and root `badge-*.svg`: public profile status and project badges.
- `particle-*.gif`: profile/showcase render history. Several iterations are intentionally retained as visual development provenance.
- `ryodan-space-mave-vector.svg`: RYODAN portfolio artwork; not a build script or temporary file.

## Maintenance and generation scripts
- `update_companion.py`: operational script used by `.github/workflows/companion-telemetry.yml`; its root path is part of the current workflow contract.
- `crop_header.py`, `enlarge_header.py`, `make_huge_header.py`, `make_super_huge_header.py`, `render_*.py`, `update_all_engraved_svgs.py`, `embed_b64.py`, `fix_*.py`, `generate_tech_badges.py`: asset-generation or maintenance utilities. Before relocation, update all script-relative paths and references in one reviewed operation.
- `scratch/`: experimental verification scripts; retain until each script's role and evidence have been assessed.

## Duplicate blob groups observed at baseline
The following paths contain byte-identical Git blobs in the inspected baseline:
- `ethernium-brand-logo1.png` = `ethernium-logo-brand.png`
- `ethernium-brand-roots.png` = `ethernium-roots-brand.png`
- `ethernium-emblem-circle.png` = `ethernium-seal-brand.png`
- `particle-console.gif` = `particle-dna-console.gif`

These are duplicate contents, but their public path compatibility has not been established. No alias is removed by this consolidation.

## Root organization policy
- Keep profile-rendered resources at stable URLs while the README references them.
- Keep workflow entry points at their current paths unless workflow references are migrated and verified.
- Move obsolete variants only after an inbound-reference scan and an exact blob-preservation check.
- Keep experimental, source, and presentation assets distinguishable; do not call them all build output.
