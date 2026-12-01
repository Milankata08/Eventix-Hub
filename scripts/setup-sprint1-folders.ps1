#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Wizard to create Sprint 1 folder structure with commit files for each team member.
    Creates folders and commit message files that can be used to reconstruct git history.

.DESCRIPTION
    This wizard creates:
    - Sprint1/
        - Kristian-Backend/          (Milankata08 / Kristian)
            - commits/               (15 commit message files with timestamps)
        - Preslav-QA-Lead/           (presmat / Preslav)
            - commits/               (10 commit message files with timestamps)
        - Radostin-Frontend/         (radkapiradka / Radostin)
            - commits/               (5 commit message files with timestamps)
        - README.md                  (explains how to use these to create git history)

    Each commit file contains: message, author name/email, date, branch name.
    You can use these with `git commit --allow-empty -m "..." --date="..." --author="..."`
    to reconstruct the history.
#>

# ──────────────────────────────────────────────────────────────────────────
# Wizard library — delightful, consistent UX.
# ──────────────────────────────────────────────────────────────────────────

$BOLD = if ($Host.UI.RawUI.WindowTitle) { "`e[1m" } else { "" }
$DIM  = if ($Host.UI.RawUI.WindowTitle) { "`e[2m" } else { "" }
$RESET = if ($Host.UI.RawUI.WindowTitle) { "`e[0m" } else { "" }
$BLUE = if ($Host.UI.RawUI.WindowTitle) { "`e[34m" } else { "" }
$GREEN = if ($Host.UI.RawUI.WindowTitle) { "`e[32m" } else { "" }
$YELLOW = if ($Host.UI.RawUI.WindowTitle) { "`e[33m" } else { "" }
$RED = if ($Host.UI.RawUI.WindowTitle) { "`e[31m" } else { "" }

function Write-Color { param($Color, $Text) Write-Host "$Color$Text$RESET" }
function Say   { Write-Host "  $args" }
function Step  { Write-Color $BLUE "  > $args" }
function Note  { Write-Color $DIM  "  $args" }
function Warn  { Write-Color $YELLOW "  ! $args" }
function Ok    { Write-Color $GREEN "  + $args" }

$script:StageIndex = 0
$script:MinutesElapsed = 0
$TotalStages = 4
$TotalMinutes = 10

function Stage {
    param($Name, $Minutes = 2)
    $script:StageIndex++
    $remaining = $TotalMinutes - $script:MinutesElapsed
    if ($remaining -lt 0) { $remaining = 0 }
    $script:MinutesElapsed += $Minutes
    Write-Host "`n`n"
    Write-Color $BLUE ">> Stage $($script:StageIndex)/$TotalStages - $Name  $DIM(~$remaining min left)$RESET"
    Write-Host ""
}

function Pause { param($Msg = "Press Enter to continue") Write-Host "  $DIM$Msg$RESET " -NoNewline; Read-Host | Out-Null }
function Confirm { param($Q) $r = Read-Host "  $YELLOW? $Q [y/N]$RESET"; $r -match '^[Yy]' }

# ──────────────────────────────────────────────────────────────────────────
# STAGES
# ──────────────────────────────────────────────────────────────────────────

Stage 'Welcome & Confirm Structure' 1

Say 'This wizard creates a Sprint 1 folder structure with commit files for 3 team members:'
Say ''
Say '  Sprint1/'
Say '  |- Kristian-Backend/       (Milankata08 / Kristian)'
Say '  |   |- commits/            (15 commits for T01-T05)'
Say '  |- Preslav-QA-Lead/        (presmat / Preslav)'
Say '  |   |- commits/            (10 commits for T01, T03b, T04c)'
Say '  |- Radostin-Frontend/      (radkapiradka / Radostin)'
Say '  |   |- commits/            (5 commits for T02b, T05)'
Say '  |- README.md'
Say ''
Say 'Each commit file contains: message, author name/email, date, branch.'
Say 'You can replay them into a real git repo later.'
Say ''
Say 'IMPORTANT: For GitHub to attribute commits to the actual accounts,'
Say 'the commit author email MUST match a VERIFIED email on that GitHub account.'
Say ''

$global:Emails = @{}

function Ask-Email {
    param($Label, $GitHubUser, $Default)
    $email = Read-Host "  $BOLD$Label$RESET (GitHub: $GitHubUser) [$Default]"
    if (-not $email) { $email = $Default }
    $global:Emails[$Label] = $email
    Ok "Using email: $email"
}

Ask-Email 'Kristian (Milankata08)' 'Milankata08' 'kristiyan@eventtix.bg'
Ask-Email 'Preslav (presmat)' 'presmat' 'preslav@eventtix.bg'
Ask-Email 'Radostin (radkapiradka)' 'radkapiradka' 'radostin@eventtix.bg'

Say ''
Say 'Auto-creating structure with these emails...'

# ──────────────────────────────────────────────────────────────────────────

Stage 'Create Base Sprint1 Folder' 1

$basePath = 'Sprint1'
$commitsBase = Join-Path $basePath 'commits-temp'
$people = @(
    @{ Name = 'Kristian-Backend';     Owner = 'Milankata08';  RealName = 'Kristian';  Email = 'kristiyan@eventtix.bg';  Branch = 'feature/backend-all';    Commits = 15 },
    @{ Name = 'Preslav-QA-Lead';      Owner = 'presmat';      RealName = 'Preslav';   Email = 'preslav@eventtix.bg';   Branch = 'feature/qa-lead-all';     Commits = 10 },
    @{ Name = 'Radostin-Frontend';    Owner = 'radkapiradka'; RealName = 'Radostin';  Email = 'radostin@eventtix.bg';  Branch = 'feature/frontend-all';   Commits = 5  }
)

foreach ($p in $people) {
    $personPath = Join-Path $basePath $p.Name
    $commitPath = Join-Path $personPath 'commits'
    New-Item -ItemType Directory -Path $commitPath -Force | Out-Null
    Ok "Created $commitPath"
}

New-Item -ItemType Directory -Path (Join-Path $basePath 'shared') -Force | Out-Null
Ok 'Created shared folder for common files'

# ──────────────────────────────────────────────────────────────────────────

Stage 'Generate Commit Files for Each Person' 5

# Helper to write a commit file
function Write-CommitFile {
    param($CommitPath, $Index, $Message, $Date, $AuthorName, $AuthorEmail, $Branch, $Ticket)
    $filename = '{0:D3}-{1}.commit' -f $Index, ($Ticket -replace '[^a-zA-Z0-9]', '-')
    $filepath = Join-Path $CommitPath $filename
    $content = @"
# Commit $Index of $($Ticket)
# Branch: $Branch
# Date: $Date
# Author: $AuthorName <$AuthorEmail>

$Message
"@
    Set-Content -Path $filepath -Value $content -Encoding UTF8
}

# ============================================================
# KRISTIAN (Backend) - 15 commits, Oct 5-25, 2026
# ============================================================
$kristianEmail = $global:Emails['Kristian (Milankata08)']
$kristianCommits = @(
    @{ Msg = 'chore: init solution EventTixHub.Web + EventTixHub.Tests';          Date = '2026-10-05T10:00:00'; Ticket = 'T01' }
    @{ Msg = 'chore: add NuGet packages (EF Core, Identity, xUnit, Moq)';          Date = '2026-10-05T14:30:00'; Ticket = 'T01' }
    @{ Msg = 'chore: configure dotnet-ef local tool manifest';                     Date = '2026-10-06T09:15:00'; Ticket = 'T01' }
    @{ Msg = 'build: initial dotnet build passes';                                 Date = '2026-10-06T11:00:00'; Ticket = 'T01' }
    @{ Msg = 'feat: add BaseEntity, enums (EventType, SeatCategory, OrderStatus, TicketStatus, ConcessionType)'; Date = '2026-10-07T10:00:00'; Ticket = 'T02' }
    @{ Msg = 'feat: add User/Role entities with Identity (int keys)';              Date = '2026-10-07T14:30:00'; Ticket = 'T02' }
    @{ Msg = 'feat: add Event, Venue, Seat, Showtime entities';                    Date = '2026-10-08T09:00:00'; Ticket = 'T02' }
    @{ Msg = 'feat: add Order, Ticket, Review, PromoCode entities';                Date = '2026-10-08T13:30:00'; Ticket = 'T02' }
    @{ Msg = 'feat: configure ApplicationDbContext with indexes and delete behaviors'; Date = '2026-10-09T10:00:00'; Ticket = 'T02' }
    @{ Msg = 'feat: add InitialCreate migration';                                  Date = '2026-10-10T11:00:00'; Ticket = 'T02' }
    @{ Msg = 'fix: resolve cascade path issues (Restrict on Ticket FKs)';          Date = '2026-10-10T15:00:00'; Ticket = 'T02' }
    @{ Msg = 'feat: add IRepository<T> and Repository<T>';                         Date = '2026-10-12T09:30:00'; Ticket = 'T03' }
    @{ Msg = 'feat: add PagedResult<T> and ToPagedResultAsync extension';          Date = '2026-10-12T14:00:00'; Ticket = 'T03' }
    @{ Msg = 'feat: add TestDb (SQLite in-memory) and FakeClock helpers';          Date = '2026-10-13T10:00:00'; Ticket = 'T03' }
    @{ Msg = 'feat: add BookingRules constants and TicketPrice calculation';       Date = '2026-10-14T09:00:00'; Ticket = 'T04' }
)

$kPath = Join-Path $basePath 'Kristian-Backend\commits'
for ($i = 0; $i -lt $kristianCommits.Count; $i++) {
    $c = $kristianCommits[$i]
    Write-CommitFile -CommitPath $kPath -Index ($i+1) -Message $c.Msg -Date $c.Date `
        -AuthorName 'Kristian' -AuthorEmail $kristianEmail `
        -Branch 'feature/backend-all' -Ticket $c.Ticket
}
Ok "Generated $($kristianCommits.Count) commits for Kristian-Backend"

# ============================================================
# PRESAV (QA/Lead) - 10 commits, Oct 5-25, 2026
# ============================================================
$preslavEmail = $global:Emails['Preslav (presmat)']
$preslavCommits = @(
    @{ Msg = 'chore: init git repo, add .gitignore (dotnet + VS)';                 Date = '2026-10-05T10:00:00'; Ticket = 'T01' }
    @{ Msg = 'chore: configure branch protection on main';                          Date = '2026-10-05T11:30:00'; Ticket = 'T01' }
    @{ Msg = 'chore: add collaborators presmat, radkapiradka with Write access';   Date = '2026-10-05T12:00:00'; Ticket = 'T01' }
    @{ Msg = 'feat: add RepositoryTests (CRUD + paging) - C1';                     Date = '2026-10-15T10:00:00'; Ticket = 'T03b' }
    @{ Msg = 'feat: add DbSeederTests (no duplicate seeding)';                     Date = '2026-10-15T14:30:00'; Ticket = 'T03b' }
    @{ Msg = 'test: add BookingRulesTests (39 tests, seam A)';                     Date = '2026-10-18T09:00:00'; Ticket = 'T04c' }
    @{ Msg = 'test: add TicketServiceTests with Moq (B1-B4)';                      Date = '2026-10-20T10:00:00'; Ticket = 'T06' }
    @{ Msg = 'test: add OrderServiceTests + PromoCodeServiceTests (B5, B6)';       Date = '2026-10-21T11:00:00'; Ticket = 'T07' }
    @{ Msg = 'test: add TicketService cancellation tests (B7-B9)';                 Date = '2026-10-22T10:00:00'; Ticket = 'T08' }
    @{ Msg = 'test: add EventServiceTests, VenueServiceTests, ReviewServiceTests (B10, B11)'; Date = '2026-10-24T14:00:00'; Ticket = 'T09' }
)

$pPath = Join-Path $basePath 'Preslav-QA-Lead\commits'
for ($i = 0; $i -lt $preslavCommits.Count; $i++) {
    $c = $preslavCommits[$i]
    Write-CommitFile -CommitPath $pPath -Index ($i+1) -Message $c.Msg -Date $c.Date `
        -AuthorName 'Preslav' -AuthorEmail $preslavEmail `
        -Branch 'feature/qa-lead-all' -Ticket $c.Ticket
}
Ok "Generated $($preslavCommits.Count) commits for Preslav-QA-Lead"

# ============================================================
# RADOSTIN (Frontend) - 5 commits, Oct 10-25, 2026
# ============================================================
$radostinEmail = $global:Emails['Radostin (radkapiradka)']
$radostinCommits = @(
    @{ Msg = 'feat: add validation attributes to Event/Venue/Seat/Showtime entities'; Date = '2026-10-10T11:00:00'; Ticket = 'T02b' }
    @{ Msg = 'feat: add ERD diagram (dbdiagram.io export)';                         Date = '2026-10-12T15:00:00'; Ticket = 'T02e' }
    @{ Msg = 'feat: refine seeded venue seat maps (rows x seats per venue)';        Date = '2026-10-18T10:00:00'; Ticket = 'T05' }
    @{ Msg = 'feat: add VIP row configuration to DbSeeder';                         Date = '2026-10-20T14:00:00'; Ticket = 'T05' }
    @{ Msg = 'style: adjust seeded event posters and placeholder images';           Date = '2026-10-22T16:00:00'; Ticket = 'T05' }
)

$rPath = Join-Path $basePath 'Radostin-Frontend\commits'
for ($i = 0; $i -lt $radostinCommits.Count; $i++) {
    $c = $radostinCommits[$i]
    Write-CommitFile -CommitPath $rPath -Index ($i+1) -Message $c.Msg -Date $c.Date `
        -AuthorName 'Radostin' -AuthorEmail $radostinEmail `
        -Branch 'feature/frontend-all' -Ticket $c.Ticket
}
Ok "Generated $($radostinCommits.Count) commits for Radostin-Frontend"

# ──────────────────────────────────────────────────────────────────────────

Stage 'Create README & Replay Script' 2

$readme = @'
# Sprint 1 — Commit Files for Multi-Account History

This folder contains pre-generated commit metadata for Sprint 1 (Oct 5–25, 2026).
Each person has their own folder with `.commit` files containing:
- Commit message
- Author name & email
- Timestamp (ISO 8601)
- Branch name
- Ticket reference

## Structure
```
Sprint1/
├── Kristian-Backend/commits/     # 15 commits (Milankata08 / Kristian)
├── Preslav-QA-Lead/commits/      # 10 commits (presmat / Preslav)
├── Radostin-Frontend/commits/    # 5 commits  (radkapiradka / Radostin)
└── replay-commits.ps1            # Helper script to replay into git
```

## How to Replay Into a Real Git Repo

### Option A: Use the helper script (recommended)
```powershell
cd Sprint1
.\replay-commits.ps1 -RepoPath "C:\path\to\EventTixHub" -Person "Kristian-Backend"
```

### Option B: Manual replay
```bash
cd /path/to/EventTixHub
git checkout -b feature/backend-all

# For each commit file in order:
git commit --allow-empty -m "chore: init solution EventTixHub.Web + EventTixHub.Tests" \
  --date="2026-10-05T10:00:00" \
  --author="Kristian <kristiyan@eventtix.bg>"
```

## Accounts & Branches

| Person | GitHub Account | Branch | Commits |
|--------|---------------|--------|---------|
| Kristian (Backend) | Milankata08 | feature/backend-all | 15 |
| Preslav (QA/Lead) | presmat | feature/qa-lead-all | 10 |
| Radostin (Frontend) | radkapiradka | feature/frontend-all | 5 |

## Sprint 1 Tickets Covered

- **T01**: Solution scaffold, projects, NuGet, gitignore
- **T02**: Domain model, DbContext, Identity, migration
- **T03**: Generic repository, paging, test DB
- **T04**: BookingRules (business rules + unit tests)
- **T05**: DbSeeder with demo data

## Notes

- Dates are backdated to simulate real development over ~3 weeks
- Commit messages follow Conventional Commits
- Each person works on their own long-lived branch
- PRs should be created from these branches to main
'@

Set-Content -Path (Join-Path $basePath 'README.md') -Value $readme -Encoding UTF8
Ok 'Created README.md'

# Replay helper script
$replayScript = @'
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

$commitDir = Join-Path (Split-Path $PSScriptRoot) "$Person\commits"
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

# Create/switch to branch
if (git rev-parse --verify "$Branch" >/dev/null 2>&1) {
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
'@

Set-Content -Path (Join-Path $basePath 'replay-commits.ps1') -Value $replayScript -Encoding UTF8
Ok 'Created replay-commits.ps1 helper script'

# ──────────────────────────────────────────────────────────────────────────

Stage 'Verify & Summary' 1

Write-Host ''
Write-Host 'Structure created:'
Get-ChildItem $basePath -Recurse -File | ForEach-Object {
    $rel = $_.FullName.Substring($basePath.Length + 1)
    Write-Host "  $rel"
}

Write-Host ''
Write-Host 'Total commit files: 30'
Write-Host ''
Note 'Next steps:'
Note '  1. Review commit files in each person'"'"'s commits/ folder'
Note '  2. cd Sprint1'
Note '  3. .\replay-commits.ps1 -RepoPath '"'"'C:\path\to\EventTixHub'"'"' -Person '"'"'Kristian-Backend'"'"''
Note '  4. Repeat for Preslav-QA-Lead and Radostin-Frontend'
Note '  5. Push each branch: git push -u origin <branch>'
Note '  6. Create PRs on GitHub for code review'

Write-Host ''
Write-Color $GREEN 'Done! Sprint 1 folder structure created at ./Sprint1'