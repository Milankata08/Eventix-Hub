# Sprint 1 â€” Commit Files for Multi-Account History

This folder contains pre-generated commit metadata for Sprint 1 (Oct 5â€“25, 2026).
Each person has their own folder with `.commit` files containing:
- Commit message
- Author name & email
- Timestamp (ISO 8601)
- Branch name
- Ticket reference

## Structure
```
Sprint1/
â”œâ”€â”€ Kristian-Backend/commits/     # 15 commits (Milankata08 / Kristian)
â”œâ”€â”€ Preslav-QA-Lead/commits/      # 10 commits (presmat / Preslav)
â”œâ”€â”€ Radostin-Frontend/commits/    # 5 commits  (radkapiradka / Radostin)
â””â”€â”€ replay-commits.ps1            # Helper script to replay into git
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
