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
        MainSha = "a90c5646dc7e2d263177acc1d2529893110a3cd0"
        RecoverySha = "0eb5bbc6ea9006f4bd2109e8383fb887a7502e2b"
        ZipSha256 = "cb34a023e73b5e2875bd08e47ea8dec0e376372e62323673dbfa64e57bd88105"
    },
    [pscustomobject]@{
        Name = "FONTS-FORGE-by-Ethernium"
        FullName = "NullaLabs/FONTS-FORGE-by-Ethernium"
        MainSha = "d27de7a83c7cd6db9d4c6215596312e55514d3cf"
        RecoverySha = "396fd58d545a5fbc0848bf2973ed33aa0240b48e"
        ZipSha256 = "0e10de7c3bbc8e39492894ca74a067b0d52c73bfb94bf38ebf2e0be3bb225239"
    },
    [pscustomobject]@{
        Name = "NullaLabs"
        FullName = "NullaLabs/NullaLabs"
        MainSha = "a77a97b23b7d485546cd1ab092a7f4ec4c2b8fa6"
        RecoverySha = "c013c7909111e406259357eb73dd026a8d8aaec6"
        ZipSha256 = "c72bc0304bb8e3698e76804d5e905009dc457bcd03ebda8db5a5f01843090d64"
    },
    [pscustomobject]@{
        Name = "RYODAN-ART-CONTEST"
        FullName = "NullaLabs/RYODAN-ART-CONTEST"
        MainSha = "3c061e1f52ad4539ae00e03c85acacbac34611a0"
        RecoverySha = "424f133be3624d94196fa53f166f40a2df048ea6"
        ZipSha256 = "912400af7119625a7e876a0ec58450bd8653940ce9c6642ec0452282f3d6cf0d"
    }
)

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "Git was not found on PATH."
}
if (-not (Get-Command Expand-Archive -ErrorAction SilentlyContinue)) {
    throw "Expand-Archive is unavailable. Use Windows PowerShell 5.1 or PowerShell 7."
}
if (-not (Test-Path -LiteralPath $BackupRoot -PathType Container)) {
    throw "Backup directory does not exist: $BackupRoot"
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

function Invoke-CheckedGit {
    param(
        [string]$GitDirectory,
        [string[]]$Arguments
    )

    $output = & git "--git-dir=$GitDirectory" @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ("Git verification failed in " + $GitDirectory + " for: " + ($Arguments -join " ") + [Environment]::NewLine + ($output | Out-String))
    }
    return ($output | Out-String).Trim()
}

$VerifyRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("nullalabs-backup-verify-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $VerifyRoot | Out-Null

try {
    foreach ($Repository in $Repositories) {
        $ZipName = $Repository.Name + "_PUBLIC_FULL_BACKUP_" + $RunStamp + ".zip"
        $ZipPath = Join-Path $BackupRoot $ZipName
        $SidecarPath = $ZipPath + ".sha256"

        Write-Host "[$($Repository.FullName)] Checking ZIP and SHA-256..." -ForegroundColor Cyan

        if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
            throw "ZIP is missing: $ZipPath"
        }
        if (-not (Test-Path -LiteralPath $SidecarPath -PathType Leaf)) {
            throw "SHA-256 sidecar is missing: $SidecarPath"
        }

        $Sidecar = (Get-Content -LiteralPath $SidecarPath -Raw).Trim()
        $SidecarMatch = [regex]::Match($Sidecar, '^(?<hash>[0-9a-fA-F]{64})\s+(?<name>.+)
        $ActualHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($SidecarHash -ne $Repository.ZipSha256 -or $ActualHash -ne $Repository.ZipSha256) {
            throw "SHA-256 mismatch for $ZipName. Sidecar=$SidecarHash Actual=$ActualHash Expected=$($Repository.ZipSha256)"
        }

        $Archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
        try {
            $EntryNames = @{}
            foreach ($Entry in $Archive.Entries) {
                $NormalizedName = $Entry.FullName.Replace('\', '/')
                if ($NormalizedName.StartsWith('/') -or ($NormalizedName -split '/') -contains '..') {
                    throw "Unsafe path found inside ZIP: $($Entry.FullName)"
                }
                $EntryNames[$NormalizedName] = $true
            }

            foreach ($RequiredEntry in @(
                "BACKUP_PACKAGE_MANIFEST.json",
                "BACKUP_README.txt",
                "_git-mirror/$($Repository.Name).git/HEAD"
            )) {
                if (-not $EntryNames.ContainsKey($RequiredEntry)) {
                    throw "Required ZIP entry is missing from $ZipName : $RequiredEntry"
                }
            }

            if (-not ($EntryNames.Keys | Where-Object { $_ -like "source-snapshot/*" })) {
                throw "The source-snapshot directory is empty or missing in $ZipName"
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
            throw "Repository identity mismatch inside $ZipName"
        }
        if ($Manifest.main_commit_sha -ne $Repository.MainSha) {
            throw "Main commit in manifest does not match captured commit for $ZipName"
        }
        if ($Manifest.recovery_branch -ne $RecoveryBranch -or $Manifest.recovery_commit_sha -ne $Repository.RecoverySha) {
            throw "Recovery reference in manifest does not match expected anchor for $ZipName"
        }
        if ($Manifest.recovery_ref_verified -ne $true -or $Manifest.includes_full_git_mirror -ne $true -or $Manifest.includes_main_source_snapshot -ne $true) {
            throw "Manifest flags are incomplete or invalid for $ZipName"
        }

        $MirrorPath = Join-Path $ExtractPath ("_git-mirror\" + $Repository.Name + ".git")
        $SnapshotPath = Join-Path $ExtractPath "source-snapshot"
        if (-not (Test-Path -LiteralPath $MirrorPath -PathType Container)) {
            throw "Bare Git mirror is missing in $ZipName"
        }
        if (-not (Test-Path -LiteralPath $SnapshotPath -PathType Container)) {
            throw "Source snapshot is missing in $ZipName"
        }

        $MirrorMain = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/main")
        $MirrorRecovery = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/$RecoveryBranch")
        if ($MirrorMain -ne $Repository.MainSha) {
            throw "Mirror main ref mismatch in $ZipName"
        }
        if ($MirrorRecovery -ne $Repository.RecoverySha) {
            throw "Mirror recovery ref mismatch in $ZipName"
        }

        Write-Host "[$($Repository.FullName)] Running git fsck..." -ForegroundColor Cyan
        $null = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("fsck", "--full", "--no-reflogs")

        Write-Host "[$($Repository.FullName)] Comparing every source file to the captured Git tree..." -ForegroundColor Cyan
        $TreeLines = & git "--git-dir=$MirrorPath" ls-tree -r --full-tree "refs/heads/main" 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "Could not read the main tree in the mirror for $ZipName"
        }

        $ExpectedFiles = @{}
        foreach ($Line in $TreeLines) {
            if ([string]::IsNullOrWhiteSpace($Line)) { continue }
            $TabIndex = $Line.IndexOf([char]9)
            if ($TabIndex -lt 0) {
                throw "Unexpected git ls-tree output in $ZipName"
            }

            $Metadata = $Line.Substring(0, $TabIndex) -split '\s+'
            $RelativePath = $Line.Substring($TabIndex + 1)
            if ($Metadata.Count -lt 3 -or $Metadata[1] -ne "blob") {
                throw "Unexpected non-blob tree entry in $ZipName : $Line"
            }
            $ExpectedFiles[$RelativePath] = $Metadata[2]
        }

        $ActualFiles = @{}
        Get-ChildItem -LiteralPath $SnapshotPath -Recurse -File -Force | ForEach-Object {
            $RelativePath = $_.FullName.Substring($SnapshotPath.Length + 1).Replace('\', '/')
            $ActualFiles[$RelativePath] = $_.FullName
        }

        $Missing = @($ExpectedFiles.Keys | Where-Object { -not $ActualFiles.ContainsKey($_) })
        $Extra = @($ActualFiles.Keys | Where-Object { -not $ExpectedFiles.ContainsKey($_) })
        if ($Missing.Count -gt 0 -or $Extra.Count -gt 0) {
            throw "Source snapshot path mismatch in $ZipName. Missing=$($Missing.Count) Extra=$($Extra.Count)"
        }

        $VerifiedFiles = 0
        foreach ($RelativePath in $ExpectedFiles.Keys) {
            $FilePath = $ActualFiles[$RelativePath]
            $ActualBlob = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("hash-object", "--no-filters", "--", $FilePath)
            if ($ActualBlob -ne $ExpectedFiles[$RelativePath]) {
                throw "Source content hash mismatch in $ZipName at: $RelativePath"
            }
            $VerifiedFiles++
        }

        Write-Host "[$($Repository.FullName)] PASS — SHA-256, ZIP structure, manifest, refs, git fsck and $VerifiedFiles source files verified." -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "ALL FOUR BACKUP PACKAGES PASSED INDEPENDENT VERIFICATION." -ForegroundColor Green
    Write-Host "The ZIP files and their SHA-256 sidecars were read only; only a temporary verification workspace was created and then removed."
}
finally {
    if (Test-Path -LiteralPath $VerifyRoot) {
        Remove-Item -LiteralPath $VerifyRoot -Recurse -Force
    }
}
)
        if (-not $SidecarMatch.Success) {
            throw "Invalid SHA-256 sidecar format: $SidecarPath"
        }
        if ($SidecarMatch.Groups["name"].Value -ne $ZipName) {
            throw "Sidecar filename does not match ZIP: $SidecarPath"
        }

        $SidecarHash = $SidecarMatch.Groups["hash"].Value.ToLowerInvariant()
        $ActualHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($SidecarHash -ne $Repository.ZipSha256 -or $ActualHash -ne $Repository.ZipSha256) {
            throw "SHA-256 mismatch for $ZipName. Sidecar=$SidecarHash Actual=$ActualHash Expected=$($Repository.ZipSha256)"
        }

        $Archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
        try {
            $EntryNames = @{}
            foreach ($Entry in $Archive.Entries) {
                $NormalizedName = $Entry.FullName.Replace('\', '/')
                if ($NormalizedName.StartsWith('/') -or ($NormalizedName -split '/') -contains '..') {
                    throw "Unsafe path found inside ZIP: $($Entry.FullName)"
                }
                $EntryNames[$NormalizedName] = $true
            }

            foreach ($RequiredEntry in @(
                "BACKUP_PACKAGE_MANIFEST.json",
                "BACKUP_README.txt",
                "_git-mirror/$($Repository.Name).git/HEAD"
            )) {
                if (-not $EntryNames.ContainsKey($RequiredEntry)) {
                    throw "Required ZIP entry is missing from $ZipName : $RequiredEntry"
                }
            }

            if (-not ($EntryNames.Keys | Where-Object { $_ -like "source-snapshot/*" })) {
                throw "The source-snapshot directory is empty or missing in $ZipName"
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
            throw "Repository identity mismatch inside $ZipName"
        }
        if ($Manifest.main_commit_sha -ne $Repository.MainSha) {
            throw "Main commit in manifest does not match captured commit for $ZipName"
        }
        if ($Manifest.recovery_branch -ne $RecoveryBranch -or $Manifest.recovery_commit_sha -ne $Repository.RecoverySha) {
            throw "Recovery reference in manifest does not match expected anchor for $ZipName"
        }
        if ($Manifest.recovery_ref_verified -ne $true -or $Manifest.includes_full_git_mirror -ne $true -or $Manifest.includes_main_source_snapshot -ne $true) {
            throw "Manifest flags are incomplete or invalid for $ZipName"
        }

        $MirrorPath = Join-Path $ExtractPath ("_git-mirror\" + $Repository.Name + ".git")
        $SnapshotPath = Join-Path $ExtractPath "source-snapshot"
        if (-not (Test-Path -LiteralPath $MirrorPath -PathType Container)) {
            throw "Bare Git mirror is missing in $ZipName"
        }
        if (-not (Test-Path -LiteralPath $SnapshotPath -PathType Container)) {
            throw "Source snapshot is missing in $ZipName"
        }

        $MirrorMain = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/main")
        $MirrorRecovery = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/$RecoveryBranch")
        if ($MirrorMain -ne $Repository.MainSha) {
            throw "Mirror main ref mismatch in $ZipName"
        }
        if ($MirrorRecovery -ne $Repository.RecoverySha) {
            throw "Mirror recovery ref mismatch in $ZipName"
        }

        Write-Host "[$($Repository.FullName)] Running git fsck..." -ForegroundColor Cyan
        $null = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("fsck", "--full", "--no-reflogs")

        Write-Host "[$($Repository.FullName)] Comparing every source file to the captured Git tree..." -ForegroundColor Cyan
        $TreeLines = & git "--git-dir=$MirrorPath" ls-tree -r --full-tree "refs/heads/main" 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "Could not read the main tree in the mirror for $ZipName"
        }

        $ExpectedFiles = @{}
        foreach ($Line in $TreeLines) {
            if ([string]::IsNullOrWhiteSpace($Line)) { continue }
            $TabIndex = $Line.IndexOf([char]9)
            if ($TabIndex -lt 0) {
                throw "Unexpected git ls-tree output in $ZipName"
            }

            $Metadata = $Line.Substring(0, $TabIndex).Split([char]32)
            $RelativePath = $Line.Substring($TabIndex + 1)
            if ($Metadata.Count -lt 3 -or $Metadata[1] -ne "blob") {
                throw "Unexpected non-blob tree entry in $ZipName : $Line"
            }
            $ExpectedFiles[$RelativePath] = $Metadata[2]
        }

        $ActualFiles = @{}
        Get-ChildItem -LiteralPath $SnapshotPath -Recurse -File -Force | ForEach-Object {
            $RelativePath = $_.FullName.Substring($SnapshotPath.Length + 1).Replace('\', '/')
            $ActualFiles[$RelativePath] = $_.FullName
        }

        $Missing = @($ExpectedFiles.Keys | Where-Object { -not $ActualFiles.ContainsKey($_) })
        $Extra = @($ActualFiles.Keys | Where-Object { -not $ExpectedFiles.ContainsKey($_) })
        if ($Missing.Count -gt 0 -or $Extra.Count -gt 0) {
            throw "Source snapshot path mismatch in $ZipName. Missing=$($Missing.Count) Extra=$($Extra.Count)"
        }

        $VerifiedFiles = 0
        foreach ($RelativePath in $ExpectedFiles.Keys) {
            $FilePath = $ActualFiles[$RelativePath]
            $ActualBlob = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("hash-object", "--no-filters", "--", $FilePath)
            if ($ActualBlob -ne $ExpectedFiles[$RelativePath]) {
                throw "Source content hash mismatch in $ZipName at: $RelativePath"
            }
            $VerifiedFiles++
        }

        Write-Host "[$($Repository.FullName)] PASS — SHA-256, ZIP structure, manifest, refs, git fsck and $VerifiedFiles source files verified." -ForegroundColor Green
    }

    Write-Host ""
    Write-Host "ALL FOUR BACKUP PACKAGES PASSED INDEPENDENT VERIFICATION." -ForegroundColor Green
    Write-Host "The ZIP files and their SHA-256 sidecars were read only; only a temporary verification workspace was created and then removed."
}
finally {
    if (Test-Path -LiteralPath $VerifyRoot) {
        Remove-Item -LiteralPath $VerifyRoot -Recurse -Force
    }
}
