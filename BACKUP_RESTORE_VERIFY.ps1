[CmdletBinding()]
param(
    [string]$BackupRoot = (Join-Path $HOME "NULLA_PUBLIC_BACKUPS\ZIP"),
    [string]$RunStamp = "20270101T172200Z"
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
$RecoveryBranch = "backup/pre-consolidation-2027-01-01/main"

$Repositories = @(
    [pscustomobject]@{ Name = "KAPTURA-by-Ethernium"; FullName = "NullaLabs/KAPTURA-by-Ethernium"; RecoverySha = "0eb5bbc6ea9006f4bd2109e8383fb887a7502e2b" },
    [pscustomobject]@{ Name = "FONTS-FORGE-by-Ethernium"; FullName = "NullaLabs/FONTS-FORGE-by-Ethernium"; RecoverySha = "396fd58d545a5fbc0848bf2973ed33aa0240b48e" },
    [pscustomobject]@{ Name = "NullaLabs"; FullName = "NullaLabs/NullaLabs"; RecoverySha = "c013c7909111e406259357eb73dd026a8d8aaec6" },
    [pscustomobject]@{ Name = "RYODAN-ART-CONTEST"; FullName = "NullaLabs/RYODAN-ART-CONTEST"; RecoverySha = "424f133be3624d94196fa53f166f40a2df048ea6" }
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
        [string[]]$Arguments,
        [string]$WorkingTree
    )

    $GitCommandArguments = @("--git-dir=$GitDirectory")
    if (-not [string]::IsNullOrWhiteSpace($WorkingTree)) {
        $GitCommandArguments += "--work-tree=$WorkingTree"
    }
    $GitCommandArguments += $Arguments
    $Output = & git @GitCommandArguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ("Git command failed: " + ($Arguments -join " ") + [Environment]::NewLine + ($Output | Out-String))
    }
    return ($Output | Out-String).Trim()
}

function Get-ReferenceMap {
    param(
        [string]$GitDirectory,
        [string[]]$Prefixes,
        [string]$WorkingTree
    )

    $Format = "%(refname) %(objectname)"
    $Arguments = @("for-each-ref", "--format=$Format") + $Prefixes
    $Output = Invoke-CheckedGit -GitDirectory $GitDirectory -Arguments $Arguments -WorkingTree $WorkingTree
    $Map = New-Object 'System.Collections.Generic.Dictionary[string,string]' ([StringComparer]::Ordinal)

    if ([string]::IsNullOrWhiteSpace($Output)) {
        return ,$Map
    }

    foreach ($Line in ($Output -split '\r?\n')) {
        $CleanLine = $Line.TrimEnd([char]13)
        if ([string]::IsNullOrWhiteSpace($CleanLine)) { continue }
        $Separator = $CleanLine.IndexOf(" ")
        if ($Separator -lt 1) {
            throw "Invalid git for-each-ref output."
        }
        $Map[$CleanLine.Substring(0, $Separator)] = $CleanLine.Substring($Separator + 1)
    }
    return ,$Map
}

$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("nullalabs-restore-verify-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $TempRoot | Out-Null

try {
    $Results = @()

    foreach ($Repository in $Repositories) {
        $ZipName = $Repository.Name + "_PUBLIC_FULL_BACKUP_" + $RunStamp + ".zip"
        $ZipPath = Join-Path $BackupRoot $ZipName
        $SidecarPath = $ZipPath + ".sha256"
        Write-Host ("Testing restore: " + $Repository.FullName) -ForegroundColor Cyan

        try {
            if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
                throw "ZIP is missing: $ZipPath"
            }
            if (-not (Test-Path -LiteralPath $SidecarPath -PathType Leaf)) {
                throw "SHA256 sidecar is missing: $SidecarPath"
            }

            $Sidecar = (Get-Content -LiteralPath $SidecarPath -Raw).Trim()
            $SidecarMatch = [regex]::Match($Sidecar, '^(?<hash>[0-9a-fA-F]{64})\s+(?<name>.+)$')
            if (-not $SidecarMatch.Success -or $SidecarMatch.Groups["name"].Value -ne $ZipName) {
                throw "Invalid SHA256 sidecar: $SidecarPath"
            }

            $ActualZipHash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
            if ($ActualZipHash -ne $SidecarMatch.Groups["hash"].Value.ToLowerInvariant()) {
                throw "ZIP SHA256 does not match its sidecar: $ZipName"
            }

            $Archive = [System.IO.Compression.ZipFile]::OpenRead($ZipPath)
            try {
                foreach ($Entry in $Archive.Entries) {
                    $EntryName = $Entry.FullName.Replace('\', '/')
                    if ($EntryName.StartsWith('/') -or $EntryName -match '^[A-Za-z]:' -or (($EntryName -split '/') -contains '..')) {
                        throw ("Unsafe ZIP entry: " + $EntryName)
                    }
                }
            }
            finally {
                $Archive.Dispose()
            }

            $ExtractPath = Join-Path $TempRoot ($Repository.Name + "-package")
            $RestorePath = Join-Path $TempRoot ($Repository.Name + "-restored")
            Expand-Archive -LiteralPath $ZipPath -DestinationPath $ExtractPath

            $ManifestPath = Join-Path $ExtractPath "BACKUP_PACKAGE_MANIFEST.json"
            if (-not (Test-Path -LiteralPath $ManifestPath -PathType Leaf)) {
                throw "Package manifest is missing: $ZipName"
            }
            $Manifest = Get-Content -LiteralPath $ManifestPath -Raw | ConvertFrom-Json

            if ($Manifest.repository -ne $Repository.FullName) {
                throw "Manifest repository mismatch: $ZipName"
            }
            if ($Manifest.recovery_branch -ne $RecoveryBranch -or $Manifest.recovery_commit_sha -ne $Repository.RecoverySha) {
                throw "Manifest recovery reference mismatch: $ZipName"
            }
            if ([string]::IsNullOrWhiteSpace([string]$Manifest.main_commit_sha)) {
                throw "Manifest main commit is missing: $ZipName"
            }

            $MirrorPath = Join-Path $ExtractPath ("_git-mirror\" + $Repository.Name + ".git")
            if (-not (Test-Path -LiteralPath $MirrorPath -PathType Container)) {
                throw "Bare Git mirror is missing: $ZipName"
            }

            $MirrorMain = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/main")
            $MirrorRecovery = Invoke-CheckedGit -GitDirectory $MirrorPath -Arguments @("rev-parse", "refs/heads/$RecoveryBranch")
            if ($MirrorMain -ne $Manifest.main_commit_sha) {
                throw "Mirror main ref differs from package manifest: $ZipName"
            }
            if ($MirrorRecovery -ne $Repository.RecoverySha) {
                throw "Mirror recovery ref differs from recorded SHA: $ZipName"
            }

            $MirrorRefs = Get-ReferenceMap -GitDirectory $MirrorPath -Prefixes @("refs/heads", "refs/tags")
            if (-not $MirrorRefs.ContainsKey("refs/heads/main") -or -not $MirrorRefs.ContainsKey("refs/heads/$RecoveryBranch")) {
                throw "Required branch refs are absent from mirror: $ZipName"
            }

            Write-Host ("Cloning independent working copy: " + $Repository.Name) -ForegroundColor Cyan
            $CloneOutput = & git clone --no-hardlinks --no-checkout $MirrorPath $RestorePath 2>&1
            if ($LASTEXITCODE -ne 0) {
                throw ("Local restore clone failed: " + ($CloneOutput | Out-String))
            }

            $RestoreGitDirectory = Join-Path $RestorePath ".git"
            $CloneRefs = Get-ReferenceMap -GitDirectory $RestoreGitDirectory -WorkingTree $RestorePath -Prefixes @("refs/remotes/origin", "refs/tags")
            foreach ($Reference in $MirrorRefs.Keys) {
                if ($Reference.StartsWith("refs/heads/")) {
                    $RestoredReference = "refs/remotes/origin/" + $Reference.Substring("refs/heads/".Length)
                }
                else {
                    $RestoredReference = $Reference
                }

                if (-not $CloneRefs.ContainsKey($RestoredReference)) {
                    throw "Reference was not restored: $Reference"
                }
                if ($CloneRefs[$RestoredReference] -ne $MirrorRefs[$Reference]) {
                    throw "Restored reference SHA mismatch: $Reference"
                }
            }

            if ($CloneRefs.Count -ne $MirrorRefs.Count) {
                throw "Restored branch/tag reference count differs from mirror: $ZipName"
            }

            $CheckoutOutput = & git -C $RestorePath checkout -b main --track origin/main 2>&1
            if ($LASTEXITCODE -ne 0) {
                throw ("Main checkout failed: " + ($CheckoutOutput | Out-String))
            }

            $RestoredHead = Invoke-CheckedGit -GitDirectory $RestoreGitDirectory -WorkingTree $RestorePath -Arguments @("rev-parse", "HEAD")
            if ($RestoredHead -ne $Manifest.main_commit_sha) {
                throw "Restored HEAD does not match captured main commit: $ZipName"
            }

            $RestoredRecovery = Invoke-CheckedGit -GitDirectory $RestoreGitDirectory -WorkingTree $RestorePath -Arguments @("rev-parse", "refs/remotes/origin/$RecoveryBranch")
            if ($RestoredRecovery -ne $Repository.RecoverySha) {
                throw "Restored recovery branch SHA mismatch: $ZipName"
            }

            $null = Invoke-CheckedGit -GitDirectory $RestoreGitDirectory -WorkingTree $RestorePath -Arguments @("fsck", "--full", "--no-reflogs")
            $Status = Invoke-CheckedGit -GitDirectory $RestoreGitDirectory -WorkingTree $RestorePath -Arguments @("status", "--porcelain")
            if (-not [string]::IsNullOrWhiteSpace($Status)) {
                throw "Restored working tree is not clean: $ZipName"
            }

            $BranchCount = @($MirrorRefs.Keys | Where-Object { $_.StartsWith("refs/heads/") }).Count
            $TagCount = @($MirrorRefs.Keys | Where-Object { $_.StartsWith("refs/tags/") }).Count
            Write-Host ("PASS: " + $Repository.FullName + " | branches=" + $BranchCount + " | tags=" + $TagCount + " | main=" + $RestoredHead) -ForegroundColor Green
            $Results += [pscustomobject]@{
                Repository = $Repository.FullName
                Status = "PASS"
                BranchRefs = $BranchCount
                TagRefs = $TagCount
                RestoredMain = $RestoredHead
                Error = ""
            }
        }
        catch {
            $Message = $_.Exception.Message
            Write-Host ("FAIL: " + $Repository.FullName + " - " + $Message) -ForegroundColor Red
            $Results += [pscustomobject]@{
                Repository = $Repository.FullName
                Status = "FAIL"
                BranchRefs = 0
                TagRefs = 0
                RestoredMain = ""
                Error = $Message
            }
        }
    }

    Write-Host "=== RESTORE VERIFICATION SUMMARY ===" -ForegroundColor Cyan
    $Results | Format-Table -AutoSize
    $Failures = @($Results | Where-Object { $_.Status -eq "FAIL" })
    if ($Failures.Count -gt 0) {
        throw ("Restore verification failed for " + $Failures.Count + " of " + $Repositories.Count + " repositories.")
    }

    Write-Host "ALL FOUR REPOSITORIES RESTORED SUCCESSFULLY IN TEMPORARY WORKSPACES." -ForegroundColor Green
    Write-Host "ZIP files and SHA256 sidecars were not modified."
}
finally {
    [Console]::OutputEncoding = $OriginalConsoleOutputEncoding
    if (Test-Path -LiteralPath $TempRoot) {
        Remove-Item -LiteralPath $TempRoot -Recurse -Force
    }
}
