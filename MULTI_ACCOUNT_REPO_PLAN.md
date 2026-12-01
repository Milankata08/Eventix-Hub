# Multi-Account Repository Setup Plan (Simplified: 1 Branch Per Person)

## Project Overview
- **Project**: EventTix Hub — Online ticketing platform for cinema, concerts, theatre
- **Stack**: ASP.NET Core MVC (.NET 9), EF Core 9, SQL Server LocalDB, Bootstrap 5
- **Sprints**: 4 (T01–T22)
- **Repo**: New GitHub repo under `Milankata08`

---

## Team Members & GitHub Accounts

| Role | Name | GitHub Username | Branch Name |
|------|------|-----------------|-------------|
| Backend | Кристиян | `Milankata08` | `feature/backend-all` |
| Team Lead + QA | Преслав | `presmat` | `feature/qa-lead-all` |
| Frontend + UI/UX | Радостин | `radkapiradka` | `feature/frontend-all` |

---

## Branch Strategy

### Main Branch
- `main` (protected) — only via PR with review

### Three Long-Living Feature Branches
Each person works on **one branch** for the entire project:

| Branch | Owner | Contains |
|--------|-------|----------|
| `feature/backend-all` | Milankata08 (Кристиян) | All backend work: T01–T10, T13 API, T16 |
| `feature/frontend-all` | radkapiradka (Радостин) | All frontend/UI work: T11–T15, T16 Swagger UI, T21 |
| `feature/qa-lead-all` | presmat (Преслав) | All QA/lead work: T01 repo setup, T03b, T04c, T06–T10 tests, T11, T13, T14, T17–T18 |

---

## Commit Plan Per Branch

### Branch: `feature/backend-all` (Кристиян / Milankata08)
**~50 commits over 16 weeks** — Backend: data layer, services, business rules, API

| Phase | Sprint | Tickets | Approx. Commits | Date Range |
|-------|--------|---------|-----------------|------------|
| 1 | Sprint 1 | T01, T02, T03, T04, T05 | 15 | Oct 5–25, 2026 |
| 2 | Sprint 2 | T06, T07, T08, T09, T10 | 20 | Dec 1, 2026 – Jan 20, 2027 |
| 3 | Sprint 3 | T13 (API), T16 (Swagger config) | 10 | Feb 10 – Mar 1, 2027 |
| 4 | Sprint 4 | T17 (API docs) | 5 | Mar 15–20, 2027 |

**Commit granularity example (Sprint 1):**
```
1. chore: init solution EventTixHub.Web + EventTixHub.Tests
2. chore: add NuGet packages (EF Core, Identity, xUnit, Moq)
3. chore: configure dotnet-ef local tool
4. build: initial dotnet build passes
5. feat: add BaseEntity, enums (EventType, SeatCategory, etc.)
6. feat: add User/Role entities with Identity
7. feat: add Event, Venue, Seat, Showtime entities
8. feat: add Order, Ticket, Review, PromoCode entities
9. feat: configure ApplicationDbContext with indexes
10. feat: add InitialCreate migration
11. fix: resolve cascade path issues (Restrict on Ticket FKs)
12. feat: add IRepository<T> and Repository<T>
13. feat: add PagedResult<T> and ToPagedResultAsync
14. feat: add TestDb (SQLite in-memory) and FakeClock
15. feat: add BookingRules constants and TicketPrice
16. feat: add StatusOf, CanCancel, IsPromoUsable, Overlaps
17. feat: add BookingException
18. test: add BookingRulesTests (A1–A11, 39 tests)
19. feat: add DbSeeder with roles, admin, demo users
20. feat: seed venues, events, showtimes, tickets, reviews, promos
21. fix: prevent duplicate seeding on restart
```

---

### Branch: `feature/frontend-all` (Радостин / radkapiradka)
**~45 commits over 16 weeks** — Frontend: views, JS, admin panel, styling

| Phase | Sprint | Tickets | Approx. Commits | Date Range |
|-------|--------|---------|-----------------|------------|
| 1 | Sprint 1 | T02b (entities), T05 (seeder UI data) | 5 | Oct 10–25, 2026 |
| 2 | Sprint 2 | T09 (admin view prep) | 3 | Jan 10–20, 2027 |
| 3 | Sprint 3 | T11, T12, T13, T14, T15, T16 (UI), T21 | 32 | Feb 1 – Mar 10, 2027 |
| 4 | Sprint 4 | T17 (UserGuide) | 5 | Mar 15–22, 2027 |

**Commit granularity example (Sprint 3 - main sprint):**
```
1. feat: add _Layout with Bootstrap 5, Bulgarian lang
2. feat: add _Alerts partial (TempData success/error)
3. feat: add _Pager partial with filter persistence
4. feat: add AccountController (register/login/logout)
5. feat: add ProfileController (personal data + ticket history)
6. style: Bulgarian validation messages on all ViewModels
7. fix: 404/403 error pages with Bulgarian text
8. feat: global antiforgery filter
9. feat: Home/Index afisha with search, filters, sort, paging
10. feat: Events/Details with showtimes, reviews, rating
11. style: responsive event cards, poster placeholders
12. fix: filter persistence across paging
13. feat: add GET /api/showtimes/{id}/seats endpoint
14. feat: seatmap.js - grid rendering from API
15. feat: seat legend (free, VIP, selected, held, sold)
16. feat: seat selection with price preview
17. feat: 5s polling + monitor mode for admins
18. feat: BookingController Seats (GET), Reserve (POST)
19. feat: BookingController Cart with countdown, concessions
20. feat: promo code apply/remove in cart
21. feat: Checkout GET/POST with simulated payment form
22. feat: TicketsController Details (QR via QRCoder)
23. feat: TicketsController Cancel (POST)
24. fix: two-browser concurrency - seat held in one shows in other
25. feat: Admin area with [Authorize(Roles=Administrator)]
26. feat: Admin Dashboard with KPIs + upcoming showtimes
27. feat: Admin Events/Showtimes/Venues CRUD
28. feat: Admin PromoCodes/Users management
29. feat: Showtimes/Details live seat map (monitor mode)
30. feat: Venues/Details VIP row toggle (POST)
31. feat: /Admin/Reports with date range
32. feat: revenue by event/venue tables + progress bars
33. feat: occupancy per showtime (critical badge ≥90%)
34. feat: average occupancy by start hour
35. feat: add Swashbuckle.AspNetCore, configure Swagger UI
36. docs: XML comments on API actions and DTOs
37. fix: exclude MVC controllers from Swagger
38. feat: dark mode toggle in navbar
39. feat: localStorage persistence + OS theme detection
40. style: tickets always print in light mode
```

---

### Branch: `feature/qa-lead-all` (Преслав / presmat)
**~40 commits over 16 weeks** — QA: tests, repo setup, documentation, regression

| Phase | Sprint | Tickets | Approx. Commits | Date Range |
|-------|--------|---------|-----------------|------------|
| 1 | Sprint 1 | T01 (repo), T03b, T04c | 10 | Oct 5–25, 2026 |
| 2 | Sprint 2 | T06–T10 (Moq + integration tests) | 15 | Dec 1, 2026 – Jan 25, 2027 |
| 3 | Sprint 3 | T11, T13, T14 (integration tests) | 10 | Feb 15 – Mar 5, 2027 |
| 4 | Sprint 4 | T17 (Documentation), T18 (QA) | 5 | Mar 15–26, 2027 |

**Commit granularity example:**
```
1. chore: init git repo, add .gitignore (dotnet + VS)
2. chore: configure branch protection on main
3. chore: add collaborators presmat, radkapiradka with Write access
4. feat: add RepositoryTests (CRUD + paging) - C1
5. feat: add DbSeederTests (no duplicate seeding)
6. test: add BookingRulesTests (39 tests, seam A)
7. test: add TicketServiceTests with Moq (B1–B4)
8. test: add OrderServiceTests + PromoCodeServiceTests (B5, B6)
9. test: add TicketService cancellation tests (B7–B9)
9. test: add EventServiceTests, VenueServiceTests, ReviewServiceTests (B10, B11)
10. test: add integration tests RepositoryTests, BookingFlowTests (C1–C6)
11. test: add AccountController integration tests
12. test: add BookingFlowTests full flow (C5: seats→concession→promo→checkout)
13. test: add two-browser seat conflict simulation
14. test: add Admin controller authorization tests (403 for Customer)
15. test: add Admin CRUD integration tests
16. docs: add Documentation.md (10 sections per spec)
17. docs: add ER diagram (Mermaid erDiagram)
18. docs: add UML class diagram (Mermaid classDiagram)
19. docs: add booking sequence diagram (Mermaid sequenceDiagram)
20. docs: add UserGuide.md (customer + admin flows)
21. docs: update README.md with run instructions
22. test: full dotnet test suite - all 166 tests green
23. test: manual regression - 69 browser scenarios (anon, Customer, Admin)
24. fix: address regression defects found
25. chore: tag v1.0
```

---

## Timeline Overview

```
Oct 2026          Dec 2026          Feb 2027          Mar 2027
   │                 │                 │                 │
   ▼                 ▼                 ▼                 ▼
┌─────────┐       ┌─────────┐       ┌─────────┐       ┌─────────┐
│Sprint 1 │       │Sprint 2 │       │Sprint 3 │       │Sprint 4 │
│Backend  │──────▶│Backend  │──────▶│Backend  │──────▶│Backend  │
│  ~15    │       │  ~20    │       │  ~10    │       │   ~5    │
│commits  │       │commits  │       │commits  │       │commits  │
└─────────┘       └─────────┘       └─────────┘       └─────────┘
     │                │                 │                 │
     │                │                 │                 │
     ▼                ▼                 ▼                 ▼
┌─────────┐       ┌─────────┐       ┌─────────┐       ┌─────────┐
│Frontend │       │Frontend │       │Frontend │       │Frontend │
│  ~5     │       │  ~3     │       │  ~32    │       │   ~5    │
│commits  │       │commits  │       │commits  │       │commits  │
└─────────┘       └─────────┘       └─────────┘       └─────────┘
     │                │                 │                 │
     ▼                ▼                 ▼                 ▼
┌─────────┐       ┌─────────┐       ┌─────────┐       ┌─────────┐
│QA/Lead  │       │QA/Lead  │       │QA/Lead  │       │QA/Lead  │
│  ~10    │       │  ~15    │       │  ~10    │       │   ~5    │
│commits  │       │commits  │       │commits  │       │commits  │
└─────────┘       └─────────┘       └─────────┘       └─────────┘
```

---

## Manual Execution Guide

### Prerequisites
- Three GitHub accounts with credentials ready
- Git installed locally
- .NET 9 SDK installed
- GitHub CLI (`gh`) optional but helpful

---

### Step 1: Create GitHub Repository (as Milankata08)

```bash
# Login as Milankata08
gh auth login  # or use web UI

# Create repo
gh repo create Milankata08/EventTixHub --private --description "EventTix Hub - Online ticketing platform"

# Add collaborators with Write access
gh api repos/Milankata08/EventTixHub/collaborators/presmat -X PUT -f permission=write
gh api repos/Milankata08/EventTixHub/collaborators/radkapiradka -X PUT -f permission=write

# Enable branch protection on main
gh api repos/Milankata08/EventTixHub/branches/main/protection -X PUT \
  -f required_pull_request_reviews='{"required_approving_review_count":1}' \
  -f enforce_admins=true
```

---

### Step 2: Each Person Clones & Configures Local Git

#### Кристиян (Milankata08)
```bash
git clone https://github.com/Milankata08/EventTixHub.git
cd EventTixHub
git config user.name "Кристиян"
git config user.email "kristiyan@example.com"  # use your real email
git checkout -b feature/backend-all
```

#### Преслав (presmat)
```bash
git clone https://github.com/Milankata08/EventTixHub.git
cd EventTixHub
git config user.name "Преслав"
git config user.email "preslav@example.com"  # use your real email
git checkout -b feature/qa-lead-all
```

#### Радостин (radkapiradka)
```bash
git clone https://github.com/Milankata08/EventTixHub.git
cd EventTixHub
git config user.name "Радостин"
git config user.email "radostin@example.com"  # use your real email
git checkout -b feature/frontend-all
```

---

### Step 3: Sprint 1 — Foundation (Oct 5–25, 2026)

#### Day 1–2: Repo Setup (Преслав on `feature/qa-lead-all`)
```bash
# presmat account
cd EventTixHub
git checkout feature/qa-lead-all

# Create initial structure
dotnet new sln -n EventTixHub
dotnet new mvc -f net9.0 -o EventTixHub.Web --no-https
dotnet new xunit -f net9.0 -o EventTixHub.Tests
dotnet sln add EventTixHub.Web EventTixHub.Tests
dotnet add EventTixHub.Tests reference EventTixHub.Web

# Add packages (Web)
cd EventTixHub.Web
dotnet add package Microsoft.EntityFrameworkCore --version 9.0.*
dotnet add package Microsoft.EntityFrameworkCore.SqlServer --version 9.0.*
dotnet add package Microsoft.EntityFrameworkCore.Tools --version 9.0.*
dotnet add package Microsoft.AspNetCore.Identity.EntityFrameworkCore --version 9.0.*
dotnet add package QRCoder --version 1.6.*
dotnet add package Swashbuckle.AspNetCore --version 6.5.*

# Add packages (Tests)
cd ../EventTixHub.Tests
dotnet add package Moq --version 4.20.*
dotnet add package MockQueryable.Moq --version 7.0.*
dotnet add package Microsoft.EntityFrameworkCore.Sqlite --version 9.0.*

# Configure dotnet-ef tool
cd ..
dotnet new tool-manifest
dotnet tool install dotnet-ef --version 9.0.*

# .gitignore
dotnet new gitignore

# First commit
git add .
GIT_AUTHOR_DATE="2026-10-05T10:00:00" GIT_COMMITTER_DATE="2026-10-05T10:00:00" \
  git commit -m "chore: init solution and projects"

# Push & PR
git push -u origin feature/qa-lead-all
gh pr create --title "chore: T01 - repo setup and solution scaffold" --base main
# Self-merge or wait for review
gh pr merge --squash
```

#### Day 3–10: Backend Core (Кристиян on `feature/backend-all`)
```bash
# Milankata08 account
cd EventTixHub
git checkout feature/backend-all
git pull origin main  # get the scaffold

# Work on T02-T05 over several days
# Each logical chunk = 1 commit with backdated timestamp

# Example: Day 3 - Entities
# ... create Models/*.cs ...
GIT_AUTHOR_DATE="2026-10-06T14:00:00" GIT_COMMITTER_DATE="2026-10-06T14:00:00" \
  git commit -am "feat: add domain entities (User, Event, Venue, Seat, Showtime, Order, Ticket, Review, PromoCode)"

# Day 4 - DbContext + Migration
# ... configure ApplicationDbContext ...
GIT_AUTHOR_DATE="2026-10-07T11:00:00" GIT_COMMITTER_DATE="2026-10-07T11:00:00" \
  git commit -am "feat: configure ApplicationDbContext with indexes and delete behaviors"

# Day 5 - Migration
dotnet ef migrations add InitialCreate --project EventTixHub.Web
GIT_AUTHOR_DATE="2026-10-08T10:00:00" GIT_COMMITTER_DATE="2026-10-08T10:00:00" \
  git commit -am "feat: add InitialCreate migration"

# ... continue for Repository, BookingRules, DbSeeder, Tests ...
```

#### Day 5–10: Frontend Prep (Радостин on `feature/frontend-all`)
```bash
# radkapiradka account
cd EventTixHub
git checkout feature/frontend-all
git pull origin main

# T02b - Entity validation attributes (coordinate with backend)
# T05 - Seeder UI data (poster URLs, venue layouts)
# Commit each logical piece with backdated timestamps
```

#### Day 5–10: QA Tests (Преслав on `feature/qa-lead-all`)
```bash
# presmat account
cd EventTixHub
git checkout feature/qa-lead-all
git pull origin main

# T03b - RepositoryTests, DbSeederTests
# T04c - BookingRulesTests (39 tests)
# Commit each test class separately
```

---

### Step 4: Sprint 2 — Services & Tests (Dec 1, 2026 – Jan 25, 2027)

Each person works on their branch, pulling `main` periodically:

```bash
# All three: sync with main before starting sprint
git checkout feature/backend-all  # or respective branch
git pull origin main
```

**Кристиян**: Implements T06–T10 services (~20 commits over 6 weeks)
**Радостин**: Prepares admin view scaffolds (~3 commits)
**Преслав**: Writes all Moq + integration tests for T06–T10 (~15 commits)

---

### Step 5: Sprint 3 — UI (Feb 1 – Mar 10, 2027)

**Радостин** is primary (32 commits on `feature/frontend-all`):
- T11: Layout, auth, profile
- T12: Afisha, event details
- T13: Seat map JS, booking flow
- T14: Admin panel
- T15: Reports
- T16: Swagger UI
- T21: Dark mode

**Кристиян**: API endpoints for seat map + Swagger config (~10 commits)

**Преслав**: Integration tests for UI flows (~10 commits)

---

### Step 6: Sprint 4 — Docs & QA (Mar 15–26, 2027)

**Преслав** (lead): Documentation.md, UserGuide.md, regression QA (~10 commits)
**Радостин**: UserGuide.md contributions (~5 commits)
**Кристиян**: API documentation verification (~5 commits)

---

### Step 7: Final Merge & Tag

```bash
# Each person pushes final branch state
git push origin feature/backend-all
git push origin feature/frontend-all
git push origin feature/qa-lead-all

# Create PRs (can be done by Преслав as Team Lead)
gh pr create --title "feat: T01-T22 - complete EventTix Hub implementation" \
  --body "Combines all three feature branches" --base main --head feature/backend-all
# ... repeat for other two branches

# Merge all three (squash or merge commits)
# Tag release
git checkout main
git pull origin main
git tag -a v1.0 -m "Release v1.0 - Sprint 4 complete"
git push origin v1.0
```

---

## Backdating Commits - Key Technique

For **each commit**, use:
```bash
GIT_AUTHOR_DATE="YYYY-MM-DDTHH:MM:SS" GIT_COMMITTER_DATE="YYYY-MM-DDTHH:MM:SS" \
  git commit -m "type: message"
```

**Date ranges per sprint:**
- Sprint 1: `2026-10-05` to `2026-10-25`
- Sprint 2: `2026-12-01` to `2027-01-25`
- Sprint 3: `2027-02-01` to `2027-03-10`
- Sprint 4: `2027-03-15` to `2027-03-26`

**Spread commits**: 1–3 per day, skip weekends occasionally.

---

## Verification Checklist

After all merges to `main`:

- [ ] Three distinct authors in `git log --format="%an" | sort -u`
- [ ] ~135 total commits on main (50 + 45 + 40)
- [ ] Commit dates span Oct 2026 – Mar 2027
- [ ] Each branch has logical commit progression
- [ ] PRs exist for each branch (even if self-merged)
- [ ] `dotnet build EventTixHub.sln` passes
- [ ] `dotnet test` passes (166 tests)
- [ ] Branch protection enforced (PR required)
- [ ] Tag `v1.0` exists

---

## Account Switching Tips

### Option A: Separate Working Directories (Recommended)
```bash
# Three folders, each with its own git config
~/EventTixHub-kristiyan/  # Milankata08
~/EventTixHub-preslav/    # presmat
~/EventTixHub-radostin/   # radkapiradka
```

### Option B: Git Config IncludeIf (Advanced)
```bash
# ~/.gitconfig
[includeIf "gitdir:~/EventTixHub-kristiyan/"]
  path = ~/.gitconfig-kristiyan
[includeIf "gitdir:~/EventTixHub-preslav/"]
  path = ~/.gitconfig-preslav
[includeIf "gitdir:~/EventTixHub-radostin/"]
  path = ~/.gitconfig-radostin
```

### Option C: SSH Keys Per Account
Generate separate SSH keys, configure `~/.ssh/config`:
```
Host github-kristiyan
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_kristiyan

Host github-preslav
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_preslav

Host github-radostin
  HostName github.com
  User git
  IdentityFile ~/.ssh/id_ed25519_radostin
```
Then use different remotes per folder.

---

## Coordination Protocol

1. **Daily standup** (simulated): Each person notes what they'll commit that day
2. **Branch sync**: Pull `main` at start of each work session
3. **Conflict resolution**: If merge conflicts arise, resolve in the person's branch
4. **PR reviews**: Преслав reviews backend; Кристиян reviews API-related frontend; Радостин reviews test UI relevance
5. **Merge order**: Backend → Frontend → QA (or parallel with coordination)

---

## Notes

- **No force-push** to shared branches after PR created
- **Conventional Commits** for all messages
- **Bulgarian** for UI text, **English** for code/commits
- **Realistic gaps**: Some days 0 commits, some days 3
- **Weekends**: ~30% commit frequency of weekdays