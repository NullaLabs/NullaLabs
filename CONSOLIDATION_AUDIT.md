# Consolidation Audit Log

Append-only record for the public NullaLabs profile repository. New observations are added chronologically; this is not a release/version history.

## 2027-01-01 — Public profile consolidation baseline

### Baseline and recovery
- Repository: `NullaLabs/NullaLabs`
- Default branch: `main`
- Pre-change commit: `c013c7909111e406259357eb73dd026a8d8aaec6`
- Verified recovery branch: `backup/pre-consolidation-2027-01-01/main`
- Recovery branch points to the exact pre-change commit SHA.
- Recursive baseline tree: 175 entries; tree was not truncated.

### Findings
- The root is a GitHub profile README plus public identity assets and supporting maintenance utilities.
- Four duplicate blob groups were detected; they may be compatibility aliases and were not deleted.
- `update_companion.py` is invoked by `.github/workflows/companion-telemetry.yml`; moving it without changing the workflow would break scheduled telemetry.
- The `scratch/` subtree contains experimental scripts and is not yet classified as disposable.
- The latest observed scheduled telemetry runs completed successfully on the baseline commit.
- The profile section for KAPTURA described its capabilities but did not identify the requested Synkron product identity.

### Applied changes
- Added `ASSET_CATALOG.md` to classify root resources, duplicate aliases, operational scripts, and relocation rules.
- Updated the KAPTURA project heading in the README to identify it as “KAPTURA by Synkron”.
- Added this append-only audit record.
- No assets, scripts, workflows, demo code, or historical artifacts were moved or removed.

### Validation and limits
- The profile README contract workflow and public static site workflow were inspected.
- The static deployment workflow and its push path filters were not manually dispatched.
- The automatic `companion-telemetry.yml` workflow is scheduled and writes telemetry to the root; no manual run was initiated.
- The new README heading preserves the existing section anchor and repository URL.
- CI status for the resulting commit must be checked after the commit.


## 2027-01-01 — PowerShell backup export correction

- The user ran the committed full-backup exporter on Windows. KAPTURA mirror cloning and exact `main` tree export completed, but `Compress-Archive` rejected the temporary destination because its filename ended in `.partial` rather than `.zip`.
- The run stopped at the first repository (KAPTURA); the other three exports were not started. No ZIP or SHA-256 sidecar was produced by this attempt.
- Corrected the shared exporter to use `.partial.zip` for the temporary archive while retaining collision refusal, post-compression file-existence checking, final rename, and cleanup limited to the temporary artifact.
- The correction is source-committed but still requires a fresh execution on the user's Windows workstation. No ZIP is claimed as generated or verified.

## 2027-01-01 — Full ZIP backup generated

- The user executed the corrected exporter on Windows. The console reported `Verified ZIP` and a SHA-256 sidecar for this repository.
- Filename: `NullaLabs_PUBLIC_FULL_BACKUP_20270101T133132Z.zip`.
- Captured `main` commit: `a77a97b23b7d485546cd1ab092a7f4ec4c2b8fa6`.
- Recovery branch `backup/pre-consolidation-2027-01-01/main` passed the exporter's expected-SHA check at `c013c7909111e406259357eb73dd026a8d8aaec6`.
- Reported SHA-256: `c72bc0304bb8e3698e76804d5e905009dc457bcd03ebda8db5a5f01843090d64`.
- Local creation is recorded from the user's PowerShell transcript. Independent archive opening, sidecar comparison and mirror/tree inspection remain pending.

## 2027-01-01 — Independent ZIP verification utility added

- Added `BACKUP_VERIFY.ps1` as a read-only verifier for the exact four ZIPs generated at `20270101T133132Z`.
- The verifier checks expected ZIP SHA-256 values against the sidecars and recomputed hashes, validates ZIP entries and package manifests, extracts each archive into an isolated temporary directory, verifies `main` and recovery refs, runs `git fsck --full`, and checks each source snapshot file against the Git blob SHA recorded in the captured main tree.
- The verifier is pinned to the four package names, captured commit IDs and hashes from the export run. It is not a generic verifier for future runs until those expected values are updated.
- It has been committed and documented in `BACKUP_EXPORT.md`. It has not yet been executed on the Windows workstation; independent package validation remains pending.

## 2027-01-01 — Verification script compatibility correction

- A source review found that an intermediate edit to `BACKUP_VERIFY.ps1` had left duplicated/incomplete text. That intermediate script was not executed and is not the version to use.
- Replaced the verifier file in full with a clean Windows PowerShell 5.1-compatible implementation and checked the published file has 146 lines, one sidecar parser, one Git tree parser, and one final verification marker.
- Final verifier source commit: `e3606a3882039a705700d58d69cbda14ce8bb120`. `BACKUP_EXPORT.md` now points to this immutable commit.
- The final verifier has not yet been executed on the user's workstation; all four ZIPs remain generated but independently unvalidated until it passes.

## 2027-01-01 — Verifier replaced after Windows PowerShell parse failure

- The user downloaded the prior verifier, but Windows PowerShell 5.1 rejected it during parsing before any verification work began. The ZIP files and sidecars were not opened or modified by that failed invocation.
- Replaced `BACKUP_VERIFY.ps1` with a fully ASCII implementation designed for Windows PowerShell 5.1. The replacement includes the four correct captured main SHAs, recovery anchors, and expected ZIP hashes.
- Final verifier commit: `7851661e54f2fd307333d0db7fd61d57b23ef131`; file blob: `5dbf021faa5c1c3a78693884f107ac43eddcb329`.
- Updated `BACKUP_EXPORT.md` to use the immutable URL and added a PowerShell parser preflight so syntax errors are detected before execution.
- The replacement verifier has not yet been executed on the workstation. Independent ZIP validation remains pending.