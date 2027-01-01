<!-- NULLALABS PUBLIC PROFILE -->

# NullaLabs — Research, Engineering & Scientific Demonstrations

> **An independent R&D and engineering laboratory focused on understandable systems, bounded automation and reproducible evidence.**

> **Explore NullaLabs:** [Live scientific demo](https://nullalabs.github.io/NullaLabs/demo/) · [Run the demo locally](demo/GETTING_STARTED.md) · [Runtime architecture](demo/ARCHITECTURE.md) · [Scientific method](demo/SCIENTIFIC_METHOD.md) · [Public systems](#public-systems)

**Contents:** [Public experiences](#try-the-public-experiences) · [Organization](#nemeth-corp--nullalabs--ethernium) · [Public systems](#public-systems) · [Engineering doctrine](#engineering-doctrine) · [Visual research](#visual-research)
<div align="center">

  <img src="header-ethernium-v10.svg?v=512" alt="Ethernium / NullaLabs" width="92%" />

  <p>
    <code>[ LOCAL-FIRST ]</code> &nbsp;•&nbsp;
    <code>[ EVIDENCE-LED ]</code> &nbsp;•&nbsp;
    <code>[ REVERSIBLE ]</code> &nbsp;•&nbsp;
    <code>[ SOVEREIGN BY DESIGN ]</code> &nbsp;•&nbsp;
    <code>[ FRUGAL ]</code> &nbsp;•&nbsp;
    <code>[ PORTABLE ]</code> &nbsp;•&nbsp;
    <code>[ INTERACTIVE ]</code> &nbsp;•&nbsp;
    <code>[ USER-FRIENDLY ]</code>
  </p>

  <p align="center">
    <a href="https://nullalabs.github.io/NullaLabs/demo/" target="_blank" title="Launch IUPAC 3D Molecular &amp; Nuclear Platform">
      <img src="badge-launch.svg?v=512" alt="Launch Live 3D Scientific Demo" width="420" />
    </a>
  </p>
  
</div>

---
KNOWLEDGE IS NOT INDIVIDUAL BUT OF THE EXPANSION ITSELF // 
A NEW ERA IS ARRIVING

## Try the public experiences

<table>
<tr>
<td width="33%" valign="top">

**KAPTURA**

Capture, convert and inspect media in a local-first browser studio.

[Open live studio](https://nullalabs.github.io/KAPTURA-by-Ethernium/) · [Source and guides](https://github.com/NullaLabs/KAPTURA-by-Ethernium#readme)

</td>
<td width="33%" valign="top">

**FONTS FORGE**

Build desktop and web fonts from raster specimen sheets with a local Python compiler and visual studio.

[Source and setup guide](https://github.com/NullaLabs/FONTS-FORGE-by-Ethernium#readme)

</td>
<td width="33%" valign="top">

**NULLA-LABS SCIENTIFIC DEMO**

Explore interactive molecular, nuclear and periodic-table visualizations in the browser.

[Launch live demo](https://nullalabs.github.io/NullaLabs/demo/) · [Run locally](demo/GETTING_STARTED.md)

</td>
</tr>
</table>

---

---

## Nemeth Corp. :: NullaLabs :: Ethernium

- **Nemeth Corp.** is the overarching parent holding and sovereign brand architecture encompassing the entire organization, IP, and long-term direction.
- **NullaLabs** is the independent R&D, engineering, and governance laboratory building deterministic systems, bounded automation, and reproducible evidence gates.
- **Ethernium** is the public-facing transmedia technology platform and creative universe uniting **Art, Web3, Lore, Technology, AI, and Local-First Tools** (`KAPTURA`, `Fonts Forge`, `Ryodan`, `KPRverse`) while keeping technical claims proportional to reproducible proof.

The profile deliberately separates three things:

| Surface | Meaning | Evidence boundary |
| :--- | :--- | :--- |
| **Public software** | Repositories and packages that can be inspected now | Source, tests and releases are linked below |
| **Private engineering** | Active ecosystem components under controlled development | A name or diagram is not a public release |
| **Visual research** | Interface language, shaders and interaction studies | Visual artifacts are not physical or scientific proof |

<div align="center">
  <a href="https://nullalabs.github.io/NullaLabs/demo/" target="_blank" title="Explore Interactive 3D Platform">
    <img src="particle-public-projects.gif?v=512" alt="Visual index of NullaLabs public projects" width="100%" />
  </a>
  <p><sub>Engineering surface — independently inspectable systems, packages and tools. Click to explore interactive 3D platform.</sub></p>
</div>

---

## Public systems

### 03 // Fonts Forge

<table>
<tr>
<td width="58%" valign="middle">

**Raster-specimen to OpenType tooling**

Automatic layout detection, vector generation, a local studio and regression
tests for producing TTF/WOFF/WOFF2 artifacts. The repository is
source-available under its own license; it is not MIT.

- Raster layout analysis and glyph extraction
- Bézier/vector generation and font assembly
- Local workflow with test-backed release metadata

[Source repository](https://github.com/NullaLabs/FONTS-FORGE-by-Ethernium)

</td>
<td width="42%" valign="middle">
  <img src="logo-fontforge.png?v=512" alt="Fonts Forge by Ethernium" width="100%" />
</td>
</tr>
</table>

---

### 04 // KAPTURA

<table>
<tr>
<td width="42%" valign="middle">
  <img src="logo-kaptura.png?v=512" alt="KAPTURA by Ethernium" width="100%" />
</td>
<td width="58%" valign="middle">

**KAPTURA by Ethernium — Local-first capture studio, real browser transcoding & forensic optical inspection**

Unified local-first video studio combining two verified tiers with zero cloud uploads:

- **In-browser studio (`Zero-Install`)**: Screen/tab capture, 2-pass WebGL Lanczos-3 + Contrast Adaptive Sharpening (`CAS`), pure-JS `GIF89a` encoder (median-cut, Floyd–Steinberg, LZW, sub-rectangle delta under `< 14.8 MB`), multi-layer `<path>` SVG vectorizer, target-budget compressor, IndexedDB vault, and the **Forensic Optical Inspector** (`SPLIT A/B`, `Δ ×8` pixel-delta heatmap, `SIDE×SIDE`, `1×–8×` optical loupe, frame-step `-1f/+1f`, live Sobel + Laplacian edge sharpness and RGB delta telemetry).
- **Optional local GPU daemon (`127.0.0.1:3370`) & companion boundary**: Unlocks WebSocket disk-streamed capture (`/ws/capture`), lossless `/trim`, hardware `h264_nvenc`/`amf`/`qsv` encoding, AMD FidelityFX `cas`, 4× Real-ESRGAN Vulkan super-resolution, 2× RIFE v4.6 Vulkan motion interpolation (`30 → 60 fps`), and a reproducible Ground-Truth benchmark (`npm run benchmark` measuring SSIM, PSNR, VMAF, FPS drift, audio preservation, and zero temp leaks). When local neural binaries are absent, KAPTURA never simulates AI — it runs mathematical scaling or hands off the untouched master with a signed CLI command.

[Launch Live Studio](https://nullalabs.github.io/KAPTURA-by-Ethernium/) ·
[Source repository](https://github.com/NullaLabs/KAPTURA-by-Ethernium) ·
[Empirical Benchmark Proof](https://github.com/NullaLabs/KAPTURA-by-Ethernium/blob/main/BENCHMARK_PROOF.md)

</td>
</tr>
</table>

---

### 05 // SCRIBA (WRCP 1.2.1)

<table>
<tr>
<td width="58%" valign="middle">

**Workpiece Release Contract Protocol and fail-closed qualification gate**

Eliminates race conditions, duplicate submissions and unverified promotions
through formal release contract gates (`GO`, `GO_DEGRADED`, `NO_GO`). Built on
native Node.js 24 (`node:sqlite`, `node:http`, `node:crypto`) with zero
third-party npm dependencies.

- Deterministic SQLite idempotency (40 concurrent replays → 1 record; mutated payload → `409 Conflict`)
- Chaos-injection harness (`crm-delay`, `api-500`, `api-latency`, `response-lost`)
- Fail-closed qualification verifier with 89/89 deterministic test assertions

</td>
<td width="42%" valign="middle">
  <img src="scriba-pipeline.svg?v=512" alt="SCRIBA WRCP 1.2.1 Silicon Pipeline" width="100%" />
</td>
</tr>
</table>

---

### Ethernium Orb // Windows endpoint research

<table>
<tr>
<td width="58%" valign="middle">

**Private Windows endpoint-security project within the Ethernium family**

Orb packages a native Windows host/service and AMSI-related binaries alongside
the PROTEKTA TypeScript defense engine. Android, Linux and robotics variants
exist as separate private repositories under the unified `ISovereignProbe`
contract. PROTEKTA is the shared defensive research layer; Orb is a
product-facing family, not a synonym for the entire ecosystem.

**Current maturity: private implementation under validation, not a certified
EDR release.** Unit tests exist, but clean build, durable recovery and physical
endpoint-protection gates have not all passed. Claims such as 0% idle CPU,
hostile-attack resistance or deployment readiness are not made by this profile.

</td>
<td width="42%" valign="middle">
  <img src="logo-orb-antivirus.png" alt="Ethernium Orb visual identity" width="100%" />
</td>
</tr>
</table>

---

### 01 // Chronolith

<table>
<tr>
<td width="58%" valign="middle">

**Continuity and integrity evidence for long-running human–AI projects**

Canonical state, Merkle evidence, signatures and independently checkable
provenance. Hashes establish byte integrity; they do not by themselves prove
authorship, safety or semantic truth.

- Deterministic evidence records and project baselines
- Continuity artifacts for work that spans sessions
- Python distributions with explicit edition boundaries

<sub>[Proprietary Core Engine]</sub> ·

</td>
<td width="42%" valign="middle">
  <img src="logo-chronolith.png" alt="Chronolith by Ethernium" width="100%" />
</td>
</tr>
</table>

---

### 02 // Seneschal

<table>
<tr>
<td width="42%" valign="middle">
  <img src="logo-seneschal.png" alt="Seneschal by Ethernium" width="100%" />
</td>
<td width="58%" valign="middle">

**Consultative context-cost and security preflight for AI workflows**

Bounded BM25 retrieval, secret and prompt-injection checks, signed grants and
an audit ledger. Seneschal advises; the authorized runtime retains execution
authority.

- Local and deterministic context selection
- Explicit findings instead of hidden mutation
- Zero-runtime-dependency Python package

</td>
</tr>
</table>

---

### Sovereign Custody Pipeline & Holonic Architecture

<table>
<tr>
<td align="center"><strong>FRUGAL</strong><br/><sub>local cognitive kernel (Zone 0)</sub></td>
<td align="center"><strong>SENESCHAL</strong><br/><sub>consultative preflight (L2)</sub></td>
<td align="center"><strong>CHRONOLITH</strong><br/><sub>Merkle &amp; OTS evidence</sub></td>
</tr>
<tr>
<td align="center"><strong>SCRIBA</strong><br/><sub>WRCP 1.2.1 fail-closed gate</sub></td>
<td align="center"><strong>EXEKUTION</strong><br/><sub>bounded execution broker</sub></td>
<td align="center"><strong>NULLA-LABS</strong><br/><sub>47 rules &amp; O(1) ontology</sub></td>
</tr>
<tr>
<td align="center"><strong>INVICTVS</strong><br/><sub>60 FPS visual control surface</sub></td>
<td align="center"><strong>THESTRAL</strong><br/><sub>IDE / control plane</sub></td>
<td align="center"><strong>LEGION</strong><br/><sub>deterministic multi-cohort swarm</sub></td>
</tr>
</table>

Every governed workflow and scale-invariant cybernetic cell
($\mathcal{F} = \langle \mathcal{S}, \mathcal{I}, \Theta, \mathcal{A}, \mathcal{L} \rangle$:
*Sensorium → Integrator → Homeostatic Threshold → Actuator → Immutable Ledger*)
enforces strict separation of authority across four operational stages:

1. **Preflight (`SENESCHAL`):** Bounded BM25 context retrieval, token-budget guard and prompt/secret inspection without hidden state mutation.
2. **Integrity (`CHRONOLITH`):** Canonical SHA-256 Merkle tree sealing, Ed25519 signatures and verifiable provenance baselines.
3. **Qualification (`SCRIBA`):** Fail-closed evaluation of evidence bundles against explicit policy sets (`GO` / `GO_DEGRADED` / `NO_GO`), where `UNKNOWN` never grants an exemption.
4. **Execution (`EXEKUTION`):** Allowlisted local/edge broker execution only after cryptographic and contractual qualification succeeds.

These labels describe the intended separation of responsibilities. Components
without a linked public repository and reproducible release remain private in
Zone Beta or air-gapped in Zone Zero under Invariants 3 and 7. Internal
screenshots, simulations and unit tests do not prove deployment in a physical or
hostile environment.

> **Evidence rule:** latency, bypass ratio, CPU/GPU use, frame rate, security
> efficacy and external anchoring apply only to the exact artifact, hardware
> and procedure recorded with the measurement.

---

## Visual research

<div align="center">
  <a href="https://nullalabs.github.io/NullaLabs/demo/" target="_blank" title="Launch IUPAC 3D Molecular Platform">
    <img src="particle-dna-console-v16-helix.gif?v=512" alt="Educational stylized DNA helix visualization" width="100%" />
  </a>
  <p><sub>Educational repeating base-pair motif — not a genomic sequence. Click to launch interactive 3D platform.</sub></p>
</div>

<div align="center">
  <a href="https://nullalabs.github.io/NullaLabs/demo/" target="_blank" title="Launch IUPAC Periodic Table in 3D">
    <img src="particle-periodic-table-au.gif?v=512" alt="Periodic-table visualization with gold highlighted" width="100%" />
  </a>
  <p><sub>
      <strong>Educational 3D Molecular &amp; Nuclear Visualization Engine · Complete 118-Element IUPAC Periodic Table (60 FPS Local-First)</strong><br/>
      <a href="https://nullalabs.github.io/NullaLabs/demo/" target="_blank">🚀 Launch Live 3D Platform (GitHub Pages)</a> ·
      <a href="demo/">Local Source Directory</a> ·
      <a href="demo/ARCHITECTURE.md">Architecture Contract</a>
    </sub>
  </p>
</div>

---

## Engineering doctrine

| Principle | Operational consequence |
| :--- | :--- |
| **Frugal routing** | Deterministic and symbolic paths precede neural/cloud escalation |
| **Controlled authority** | A UI, model or advisory component has no hidden mutation power |
| **Promotion gates** | External input moves through source → mapped → adapter → tested → promoted |
| **Release hygiene** | Source, release, evidence and cold archive remain distinct |
| **Honest limits** | Missing physical or external proof is recorded, never simulated as success |
| **Rollback** | Meaningful changes remain reviewable, reconstructable and reversible |

## Working stack

<div align="center">

  <img src="badges/badge-c.svg" alt="C" />
  <img src="badges/badge-cpp.svg" alt="C++" />
  <img src="badges/badge-python.svg" alt="Python" />
  <img src="badges/badge-rust.svg" alt="Rust" />
  <img src="badges/badge-markdown.svg" alt="Markdown" />

  <br/><br/>

  <img src="badges/badge-git.svg" alt="Git" />
  <img src="badges/badge-github.svg" alt="GitHub" />
  <img src="badges/badge-vscode.svg" alt="Visual Studio Code" />
  <img src="badges/badge-windows.svg" alt="Windows" />
  <img src="badges/badge-ubuntu.svg" alt="Ubuntu" />

</div>

---

## Visuals & Interactive WebGL Developments

### RYODAN // SPACE MAVE — 4K Sovereign Audio-Reactive Studio ([@Ryodan](https://x.com/Ryodan_mave?s=20) Art Contest Project)

<div align="center">
  <a href="https://nullalabs.github.io/RYODAN-ART-CONTEST/?autoplay=1" title="Click Play to Launch 4K Studio with Audio">
    <img src="ryodan-space-mave-vector.svg?v=514" alt="RYODAN // SPACE MAVE — 4K Sovereign Audio-Reactive WebGL Studio" width="100%" />
  </a>
  <p>
    <sub>
      <strong>Official Art Contest Project for <a href="https://x.com/Ryodan_mave?s=20">@Ryodan (@Ryodan_mave)</a> · 25-Layer Real-Time WebGL &amp; Custom GLSL Shader Engine (60 FPS Local-First)</strong><br/>
      <a href="https://nullalabs.github.io/RYODAN-ART-CONTEST/?autoplay=1">▶️ Play Live 4K Web Experience (with Audio)</a> ·
      <a href="https://github.com/NullaLabs/RYODAN-ART-CONTEST">Source Repository</a> ·
      <a href="https://x.com/Ryodan_mave?s=20">@Ryodan on X</a>
    </sub>
  </p>
</div>

---

## Direction

Build useful local-first systems whose components remain understandable on
their own, whose integrations are contractual, and whose claims can be tested
without trusting the presentation.

<div align="center">
  <img src="Nemeth-mark.png" alt="Nemeth Corp visual identity" width="110" />
  <br/><br/>
  <h3>NEMETH CORP.</h3>
  <sub><strong>NEMETH CORP. // NULLALABS</strong> · Public profile contract reviewed 2026-11-19</sub>
</div>


