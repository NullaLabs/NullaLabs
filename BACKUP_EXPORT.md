# Full Repository Backup Export

This is a local, read-only export procedure for the four public repositories under the `NullaLabs` owner.

## What every ZIP contains

- Exact source tree from the captured `main` commit.
- A full bare Git mirror with every branch, tag and reachable commit, including `backup/pre-consolidation-2027-01-01/main`.
- Repository-local `CONSOLIDATION_AUDIT.md`.
- Cross-repository `PUBLIC_REPOSITORIES_CONSOLIDATION_AUDIT.md`.
- `PUBLIC_REPO_RECOVERY_MANIFEST.json`.
- `ASSET_CATALOG.md`.
- `BACKUP_PACKAGE_MANIFEST.json`, `BACKUP_README.txt` and a SHA-256 sidecar beside the ZIP.

## Requirements

- Windows 10/11 with PowerShell 5.1 or PowerShell 7.
- Git for Windows on PATH.
- Network access to clone public GitHub repositories.
- Enough free disk space for a full mirror and four ZIP files. RYODAN contains large media assets and may require substantially more space.

## Run

From a PowerShell terminal in a writable directory:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\BACKUP_EXPORT.ps1 -OutputRoot .\PUBLIC_REPO_BACKUPS
```

The script creates one timestamped ZIP per repository and a separate `.sha256` file. It refuses to overwrite existing ZIPs and checks each recovery branch against its recorded SHA before packaging.

## Exact source-byte preservation

The exporter fixes Git's end-of-line behavior for every source archive operation:

```powershell
git -c core.autocrlf=input -c core.eol=lf --git-dir="$MirrorPath" archive --format=zip --output="$SnapshotArchive" refs/heads/main
```

This is required because `git archive` can apply CRLF conversion through `core.eol` even when `core.autocrlf=false`. The explicit `core.eol=lf` setting preserves the byte content of Git blobs in `source-snapshot/`. The combination was tested against the original `badge-clearance.svg` blob: the exported entry matched its Git blob SHA-1 and exact byte size (2466 bytes). This is a targeted reproduction; the complete four-repository export must still pass the independent verifier before it can be declared valid.

## Restore

Inside a ZIP, `source-snapshot/` is the browsable `main` tree. The `_git-mirror/<repo>.git/` directory contains full Git history and refs. Clone from the mirror to restore a working repository:

```powershell
git clone .\_git-mirror\KAPTURA-by-Ethernium.git .\KAPTURA-by-Ethernium
git -C .\KAPTURA-by-Ethernium checkout main
```

The recovery branch can be checked out from that mirror after cloning.

## Safety boundary

The script only clones public repositories and packages local files. It does not push, change GitHub refs, run workflows, start runners, publish releases or deploy Pages. It does not overwrite previous backups.

**ZIP status:** the current chat session has not produced the full repository ZIPs. The committed script is the reproducible local route to create them; do not treat GitHub recovery branches as ZIP files.


## Independent verification of the 2027-01-01 13:31:32 UTC export

`BACKUP_VERIFY.ps1` verifies the four packages created in the `20270101T133132Z` run. It checks each ZIP against both its `.sha256` sidecar and the recorded expected SHA-256, opens and extracts the ZIP into a unique temporary directory, validates the package manifest and required entries, checks `main` and the recovery ref, runs `git fsck --full`, and compares every extracted source-snapshot file's Git blob hash with the captured `main` tree.

Download the verifier from the immutable commit that contains it:

```powershell
$root = "$HOME\NULLA_PUBLIC_BACKUPS"
Invoke-WebRequest `
  "https://raw.githubusercontent.com/NullaLabs/NullaLabs/96c7d12f58b699721340555ede675bec17a5bcd3/BACKUP_VERIFY.ps1" `
  -OutFile "$root\BACKUP_VERIFY.ps1"

& "$root\BACKUP_VERIFY.ps1" -BackupRoot "$root\ZIP" -RunStamp "20270101T133132Z"
```

The verifier accepts a run stamp through `-RunStamp`. Its default remains `20270101T133132Z` for the original package set. For a later export, pass the timestamp printed in the ZIP filenames, for example `-RunStamp "20270101T173000Z"`. It validates each ZIP against its SHA-256 sidecar, then checks the embedded manifest against the mirror refs, verifies the recovery ref against the recorded recovery SHA, runs `git fsck --full --no-reflogs`, and compares every extracted snapshot file against its Git blob. The main commit SHA is read from the package manifest and cross-checked against the mirror, so the verifier does not need hard-coded ZIP hashes or main commit IDs for each new run. It continues through all four repositories after an individual failure and reports PASS/FAIL per repository; the process exits with an error if any package fails. It reads ZIPs and sidecars without changing them and removes only its unique temporary extraction workspace.
Before running the verifier, Windows PowerShell 5.1 can parse-check the downloaded file without executing it:

```powershell
$tokens = $null
$parseErrors = $null
[System.Management.Automation.Language.Parser]::ParseFile("$root\BACKUP_VERIFY.ps1", [ref]$tokens, [ref]$parseErrors) | Out-Null
if ($parseErrors.Count -gt 0) { $parseErrors | Format-List; throw "PowerShell parse check failed." }
Write-Host "PowerShell parse check passed." -ForegroundColor Green
```