[CmdletBinding()]
param(
    [string]$BackupRoot = (Join-Path $HOME "NULLA_PUBLIC_BACKUPS\ZIP"),
    [string]$RunStamp = "20270101T133132Z"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$RecoveryBranch = "backup/pre-consolidation-2027-01-01/main"

$Repositories = @(
    [pscustomobject]@{
        Name = "KAPTURA-by-Ethernium"
        FullName = "NullaLabs/KAPTURA-by-Ethernium"
        RecoverySha = "0eb5bbc6ea9006f4bd2109e8383fb887a7502e2b"
    },
    [pscustomobject]@{
        Name = "FONTS-FORGE-by-Ethernium"
        FullName = "NullaLabs/FONTS-FORGE-by-Ethernium"
        RecoverySha = "396fd58d545a5fbc0848bf2973ed33aa0240b48e"
    },
    [pscustomobject]@{
        Name = "NullaLabs"
        FullName = "NullaLabs/NullaLabs"
        RecoverySha = "c013c7909111e406259357eb73dd026a8d8aaec6"
    },
    [pscustomobject]@{
        Name = "RYODAN-ART-CONTEST"
        FullName = "NullaLabs/RYODAN-ART-CONTEST"
        RecoverySha = "424f133be3624d94196fa53f166f40a2df048ea6"
    }
)

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git was not found on PATH."
}
if (-not (Get-Command Expand-Archive -ErrorAction SilentlyContinue)) {
    throw "Expand-Archive is unavailable."
}
if (-not (Test-Path -LiteralPath $BackupRoot -PathType Container)) {
    throw "Backup directory does not exist: $BackupRoot"
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

$OriginalConsoleOutputEncoding = [Console]::OutputEncoding
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)

function Invoke-CheckedGit {
    param(
        [string]$GitDirectory,
        [string[]]$Arguments
    )

    $output = & git "--git-dir=$GitDirectory" @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ("Git verification failed: " + ($Arguments -join " ") + [Environment]::NewLine + ($output | Out-String))
    }

    return ($output | Out-String).Trim()
}

$VerifyRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("nullalabs-backup-verify-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $VerifyRoot | Out-Null

try {
    $Results = @()
    foreach ($Repository in $Repositories) {
        $ZipName = $Repository.Name + "_PUBLIC_FULL_BACKUP_" + $RunStamp + ".zip"
        $ZipPath = Join-Path $BackupRoot $ZipName
        $SidecarPath = $ZipPath + ".sha256"

        Write-Host ("Checking " + $Repository.FullName) -ForegroundColor Cyan

        try {

        if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
            throw "ZIP is missing: $ZipPath"
        }
        if (-not (Test-Path -LiteralPath $SidecarPath -PathType Leaf)) {
            throw "SHA256 sidecar is missing: $SidecarPath"
        }

        $Sidecar = (Get-Content -LiteralPath $SidecarPath -Raw).Trim()
        $SidecarMatch = [regex]::Match($Sidecar, '^(?<hash>[0-9a-fA-F]{64})\s+(?<name>.+)$')
        if (-not $SidecarMatch.Success) {
            throw "Invalid SHA256 sidecar: $SidecarPath"
        }
        if ($SidecarMatch.Groups["name"].Value -ne $ZipName) {
            throw "Sidecar filename mismatch: $SidecarPath"
        }

        $SidecarHash = $SidecarMatch.Groups["hash"].Value.ToLowerInvariant()
        $ActualHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($ActualHash -ne $SidecarHash) {
            throw "SHA256 mismatch for $ZipName"
        }

        $Archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
        try {
            $EntryNames = @{}
            foreach ($Entry in $Archive.Entries) {
                $EntryName = $Entry.FullName.Replace('\', '/')
                if ($EntryName.StartsWith('/') -or (($EntryName -split '/') -contains '..')) {
                    throw "Unsafe ZIP entry: $EntryName"
                }
                $EntryNames[$EntryName] = $true
            }

            $RequiredEntries = @(
                "BACKUP_PACKAGE_MANIFEST.json",
                "BACKUP_README.txt",
                "_git-mirror/$($Repository.Name).git/HEAD"
            )
            foreach ($RequiredEntry in $RequiredEntries) {
                if (-not $EntryNames.ContainsKey($RequiredEntry)) {
                    throw "Missing ZIP entry: $RequiredEntry"
                }
            }

            $HasSnapshot = $false
            foreach ($EntryName in $EntryNames.Keys) {
                if ($EntryName.StartsWith("source-snapshot/")) {
                    $HasSnapshot = $true
                    break
                }
            }
            if (-not $HasSnapshot) {
                throw "Source snapshot is missing in $ZipName"
            }
        }
        finally {
            $Archive.Dispose()
        }

        $ExtractPath = Join-Path $VerifyRoot $Repository.Name
        Expand-Archive -LiteralPath $ZipPath -DestinationPath $ExtractPath

        $ManifestPath = Join-Path $ExtractPath "BACKUP_PACKAGE_MANIFEST.json"
        $Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json

        if ($Manifest.repository -ne $Repository.FullName) {
            throw "Manifest repository mismatch in $ZipName"
        }
        if ([string]::IsNullOrWhiteSpace([string]$Manifest.main_commit_sha)) {
            throw "Manifest main SHA is missing in $ZipName"
        }
        if ($Manifest.recovery_branch -ne $RecoveryBranch) {
            throw "Manifest recovery branch mismatch in $ZipName"
        }
        if ($Manifest.recovery_commit_sha -ne $Repository.RecoverySha) {
            throw "Manifest recovery SHA mismatch in $ZipName"
        }
        if ($Manifest.expected_recovery_commit_sha -ne $Repository.RecoverySha) {
            throw "Manifest expected recovery SHA mismatch in $ZipName"
        }
        if ($Manifest.recovery_ref_verified -ne $true) {
            throw "Manifest does not confirm recovery ref verification in $ZipName"
        }
        if ($Manifest.includes_full_git_mirror -ne $true -or $Manifest.includes_main_source_snapshot -ne $true) {
            throw "Manifest package flags are invalid in $ZipName"
        }

        $MirrorPath = Join-Path $ExtractPath ("_git-mirror\" + $Repository.Name + ".git")
        $SnapshotPath = Join-Path $ExtractPath "source-snapshot"

        if (-not (Test-Path -LiteralPath $MirrorPath -PathType Container)) {
            throw "Git mirror missing in $ZipName"
        }
        if (-not (Test-Path -LiteralPath $SnapshotPath -PathType Container)) {
            throw "Source snapshot missing in $ZipName"
        }

        $MirrorMain = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/main")
        $MirrorRecovery = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/$RecoveryBranch")

        if ($MirrorMain -ne $Manifest.main_commit_sha) {
            throw "Mirror main ref does not match package manifest in $ZipName"
        }
        if ($MirrorRecovery -ne $Repository.RecoverySha) {
            throw "Mirror recovery ref mismatch in $ZipName"
        }

        Write-Host ("Running git fsck for " + $Repository.FullName) -ForegroundColor Cyan
        $null = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("fsck", "--full", "--no-reflogs")

        $TreeLines = & git -c core.quotepath=false "--git-dir=$MirrorPath" ls-tree -r --full-tree "refs/heads/main" 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "Could not read main tree in $ZipName"
        }

        $ExpectedFiles = @{}
        foreach ($Line in $TreeLines) {
            if ([string]::IsNullOrWhiteSpace($Line)) {
                continue
            }

            $TabIndex = $Line.IndexOf([char]9)
            if ($TabIndex -lt 0) {
                throw "Invalid git ls-tree record in $ZipName"
            }

            $Metadata = $Line.Substring(0, $TabIndex) -split ' +'
            $RelativePath = $Line.Substring($TabIndex + 1)

            if ($Metadata.Count -lt 3 -or $Metadata[1] -ne "blob") {
                throw "Unexpected tree object in $ZipName"
            }

            $ExpectedFiles[$RelativePath] = $Metadata[2]
        }

        $ActualFiles = @{}
        Get-ChildItem -LiteralPath $SnapshotPath -Recurse -File -Force | ForEach-Object {
            $RelativePath = $_.FullName.Substring($SnapshotPath.Length + 1).Replace('\', '/')
            $ActualFiles[$RelativePath] = $_.FullName
        }

        $Missing = @()
        foreach ($RelativePath in $ExpectedFiles.Keys) {
            if (-not $ActualFiles.ContainsKey($RelativePath)) {
                $Missing += $RelativePath
            }
        }

        $Extra = @()
        foreach ($RelativePath in $ActualFiles.Keys) {
            if (-not $ExpectedFiles.ContainsKey($RelativePath)) {
                $Extra += $RelativePath
            }
        }

        if ($Missing.Count -gt 0 -or $Extra.Count -gt 0) {
            $Details = @()
            if ($Missing.Count -gt 0) {
                $Details += ("Missing paths (" + $Missing.Count + "): " + (($Missing | Select-Object -First 10) -join " | "))
            }
            if ($Extra.Count -gt 0) {
                $Details += ("Extra paths (" + $Extra.Count + "): " + (($Extra | Select-Object -First 10) -join " | "))
            }
            throw ("Source path mismatch in " + $ZipName + ". " + ($Details -join ". "))
        }

        $VerifiedFiles = 0
        foreach ($RelativePath in $ExpectedFiles.Keys) {
            $FilePath = $ActualFiles[$RelativePath]
            $ActualBlob = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("hash-object", "--no-filters", "--", $FilePath)

            if ($ActualBlob -ne $ExpectedFiles[$RelativePath]) {
                throw "Source content hash mismatch: $RelativePath"
            }

            $VerifiedFiles++
        }

        Write-Host ("PASS: " + $ZipName + " - " + $VerifiedFiles + " source files verified.") -ForegroundColor Green
        $Results += [pscustomobject]@{ Repository = $Repository.FullName; Status = "PASS"; VerifiedFiles = $VerifiedFiles; Error = "" }
        }
        catch {
            $FailureMessage = $_.Exception.Message
            Write-Host ("FAIL: " + $Repository.FullName + " - " + $FailureMessage) -ForegroundColor Red
            $Results += [pscustomobject]@{ Repository = $Repository.FullName; Status = "FAIL"; VerifiedFiles = 0; Error = $FailureMessage }
        }
    }

    Write-Host "`n=== VERIFICATION SUMMARY ===" -ForegroundColor Cyan
    $Results | Format-Table -AutoSize
    $FailedResults = @($Results | Where-Object { $_.Status -eq "FAIL" })
    if ($FailedResults.Count -gt 0) {
        throw ("Independent verification failed for " + $FailedResults.Count + " of " + $Repositories.Count + " repositories. Review the per-repository errors above.")
    }

    Write-Host "ALL FOUR BACKUP PACKAGES PASSED INDEPENDENT VERIFICATION." -ForegroundColor Green
    Write-Host "ZIP files and sidecars were not modified."
}
finally {
    [Console]::OutputEncoding = $OriginalConsoleOutputEncoding
    if (Test-Path -LiteralPath $VerifyRoot) {
        Remove-Item -LiteralPath $VerifyRoot -Recurse -Force
    }
}
