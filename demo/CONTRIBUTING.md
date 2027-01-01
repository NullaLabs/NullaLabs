# Contributing to the NULLA-LABS Scientific Demo

The demo is a static browser experience with scientific and educational visualizations. Changes must preserve its offline-first behavior, explicit evidence boundaries and established runtime contracts.

## Read first

- [Run the demo locally](GETTING_STARTED.md)
- [Runtime architecture](ARCHITECTURE.md)
- [Scientific method and evidence boundaries](SCIENTIFIC_METHOD.md)

## Local setup

Serve the repository root so the demo's relative paths resolve correctly:

```bash
python -m http.server 8000
```

Open [http://localhost:8000/demo/](http://localhost:8000/demo/).

## Required checks

From the repository root:

```bash
node --check demo/app.js
node demo/tests/smoke.mjs
node demo/tests/release-baseline.mjs
```

The release-baseline test protects the established runtime files. A baseline change must be intentional and accompanied by the relevant characterization and regression evidence; do not update hashes merely to make a failing check pass.

## Scientific and educational integrity

- Distinguish sourced data, derived calculations, approximations and illustrative visualizations.
- Do not invent scientific values or imply experimental validation from a rendered scene.
- Preserve conservation and validation rules documented in the architecture.
- Unknown or unsupported inputs must remain explicitly unsupported rather than receiving fabricated results.
- Keep scientific explanations accessible without hiding assumptions or limitations.
- Preserve equivalent meaning across supported interface locales when changing localized content.

## UI and runtime changes

- Keep pure scientific modules independent from the DOM and rendering engine.
- Respect the authoritative script load order in `demo/index.html`.
- Add characterization tests before changing established interaction or rendering contracts.
- Dispose of per-structure rendering resources and check repeated interactions for leaks.
- Keep the demo usable as a static site; do not introduce a mandatory backend or silent external data dependency.

## Change description

Include the user-facing purpose, files affected, checks run, screenshots for visible changes and any scientific assumptions introduced. Do not include private datasets, credentials or copyrighted assets without permission.
