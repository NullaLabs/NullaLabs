# NULLA-LABS Scientific Demo — Getting Started

The demo is a static browser application for interactive scientific visualization and educational exploration. It is separate from the organization's engineering repositories and does not require a backend service for its normal local presentation.

## Open the hosted demo

Launch the [live scientific demo](https://nullalabs.github.io/NullaLabs/demo/).

Use the interface controls to explore the available molecular, periodic-table and scientific visualization modes. The interface includes multiple presentation and learning levels.

## Run it locally

Requirements: a modern browser and Python 3 (or another static HTTP server).

1. Clone or download the NullaLabs repository.
2. Open a terminal in the repository root.
3. Start a static server:

```bash
python -m http.server 8000
```

4. Open [http://localhost:8000/demo/](http://localhost:8000/demo/).

Serve the repository root rather than opening `demo/index.html` directly. This keeps relative module and asset paths consistent with the hosted deployment.

## Project structure

- `index.html` — authoritative browser entry point and script load order.
- `app.js` — rendering and interaction façade.
- `src/` — modular scientific, educational, localization and experience logic.
- `vendor/` — locally bundled runtime dependencies.
- `tests/` — characterization and regression checks.
- `ARCHITECTURE.md` — module contracts and architectural boundaries.
- `SCIENTIFIC_METHOD.md` — evidence and scientific-method boundaries.

## Important scientific boundary

This is an educational and visualization tool, not a laboratory instrument, clinical system, engineering simulator or substitute for peer-reviewed scientific data. A visually plausible rendering is not experimental evidence. Consult the methodology and architecture documents before interpreting scientific outputs.

## Further information

- [Organization profile](../README.md)
- [Runtime architecture](ARCHITECTURE.md)
- [Scientific method and evidence boundaries](SCIENTIFIC_METHOD.md)
- [Contributing to the demo](CONTRIBUTING.md)
