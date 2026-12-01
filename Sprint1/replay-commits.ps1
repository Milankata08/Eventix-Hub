#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Replays commit files into a real git repository.

.USAGE
    .\replay-commits.ps1 -RepoPath "C:\path\to\repo" -Person "Kristian-Backend"
    .\replay-commits.ps1 -RepoPath "C:\path\to\repo" -Person "Preslav-QA-Lead" -Branch "feature/qa-lead-all"
    .\replay-commits.ps1 -RepoPath "C:\path\to\repo" -Person "Radostin-Frontend" -StartFrom 3
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$RepoPath,

    [Parameter(Mandatory=$true)]
    [ValidateSet("Kristian-Backend", "Preslav-QA-Lead", "Radostin-Frontend")]
    [string]$Person,

    [string]$Branch = "",

    [int]$StartFrom = 1
)

$commitDir = Join-Path $PSScriptRoot "$Person\commits"
if (-not (Test-Path $commitDir)) {
    Write-Error "Commit directory not found: $commitDir"
    exit 1
}

$files = Get-ChildItem "$commitDir\*.commit" | Sort-Object Name
if ($files.Count -eq 0) {
    Write-Error "No .commit files found in $commitDir"
    exit 1
}

# Determine branch from first commit file if not provided
if (-not $Branch) {
    $first = Get-Content ($files[0].FullName) -Raw
    if ($first -match '# Branch: (.+)') { $Branch = $matches[1] }
}

Write-Host "Replaying $($files.Count) commits for $Person into $RepoPath"
Write-Host "Branch: $Branch"
Write-Host ""

pushd $RepoPath

# Create/switch to branch (Windows-compatible)
$branchExists = git rev-parse --verify "$Branch" 2>$null
if ($LASTEXITCODE -eq 0) {
    git checkout "$Branch"
} else {
    git checkout -b "$Branch"
}

$count = 0
foreach ($file in $files) {
    $count++
    if ($count -lt $StartFrom) { continue }

    $content = Get-Content $file.FullName -Raw
    $msg = $content -replace '^#.*\n', '' -replace '^\s+', '' -replace '\s+$', ''
    if ($content -match '# Date: (.+)') { $date = $matches[1].Trim() }
    if ($content -match '# Author: (.+)') { $author = $matches[1].Trim() }

    Write-Host "[$count/$($files.Count)] $msg"
    Write-Host "  Date: $date"
    Write-Host "  Author: $author"

    # Create empty commit with metadata
    git commit --allow-empty -m "$msg" --date="$date" --author="$author"
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Commit failed at $count"
        exit 1
    }
}

popd
Write-Host "`nDone! Pushed $count commits to branch $Branch"
Write-Host "Now push with: git push -u origin $Branch"
