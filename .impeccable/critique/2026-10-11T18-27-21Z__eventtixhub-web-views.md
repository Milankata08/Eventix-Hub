---
target: critique (whole web UI)
total_score: 29
max_score: 40
na_heuristics: 
p0_count: 0
p1_count: 2
target_identity: "file:C:\\Users\\Kris\\Desktop\\eventixhub\\.claude\\worktrees\\impeccable-critique-19ed42\\EventTixHub.Web\\Views"
timestamp: 2026-10-11T18-27-21Z
slug: eventtixhub-web-views
---
Method: dual-agent (A: design review · B: detector + browser overlay)

# Critique: EventTix Hub web views (live on :5226), 2026-10-11

## Design Health Score

| # | Heuristic | Score | Key Issue |
|---|-----------|-------|-----------|
| 1 | Visibility of System Status | 3 | Admin dashboard "Предстоящи" lists shows that already started today, at 0 % (`Areas/Admin/Controllers/HomeController.cs:11-12` filters from midnight). The hold badge is excellent. |
| 2 | Match System / Real World | 3 | The review rule says "прожекция" on concert and play pages (`Events/Details.cshtml:96`). |
| 3 | User Control and Freedom | 3 | The seat page has no link back to the event. The cart has no "change seats" link, only Премахни. |
| 4 | Consistency and Standards | 3 | The Афиш filters apply on change; admin filters need buttons. Concessions need a per-line Приложи. Cancel uses native `confirm()`, while admin uses a delete page. |
| 5 | Error Prevention | 3 | New showtime prices default to 0. On a phone, a closed hall looks bookable: the notice sits below the grid (`_Hall.cshtml:57-60`). |
| 6 | Recognition Rather Than Recall | 3 | A promo silently rewrites line prices, with no struck original and no saving shown. On a phone, row numbers scroll out of view. |
| 7 | Flexibility and Efficiency | 3 | The keyboard seat map is genuinely good. Admin Прожекции opens on past dates, and the Афиш has no quick dates. |
| 8 | Aesthetic and Minimalist Design | 3 | The title appears twice on details (poster plus h1), about 250px on a phone. Cart and checkout show two hold timers at desktop width. |
| 9 | Error Recovery | 2 | Any antiforgery failure renders a blank white page (400, 0 bytes). |
| 10 | Help and Documentation | 3 | The rules are stated where they matter. Register hides the password rule, and promo errors don't say expired vs used up. |
| **Total** | | **29/40** | **Good (up from 23)** |

## Design Specificity Verdict

**LLM assessment.** The design is authored for this product and no longer interchangeable.

- The poster wall has three real typographic voices: the film screen arc with the day figure, the concert stage bar, and the theatre stack with its double rule.
- The other signatures hold: the hall plan with its ЕКРАН arc or СЦЕНА block, the hold-badge stub, the invitation with QR stubs, and the admin programme board.
- There is no stray blue, no shadows and no pills.

Two weak spots remain:

- Login, register, profile and checkout are well-skinned Bootstrap forms with nothing house-specific.
- The theatre poster's title is set small, leaving a field of empty vermilion.

**Deterministic scan.**

- The CLI `detect` on `Views/` exited 0 with `[]`. This is meaningless, because the CLI skips `.cshtml`.
- The browser overlay ran on 8 page states: Афиш (desktop and 375px), details, login, cart, seats (light and dark), and the admin dashboard. Only `/Booking/Seats/5` had findings:
  - **low-contrast** on `.seat-sold` numbers: 4.4:1 light, 4.1:1 dark (`site.css:521`). The seats are `aria-disabled`, so WCAG 1.4.3 exempts them. Still, the dark-mode case matches A's note that sold and free seats differ by only about 1.5:1 in fill there. The two assessments agree this is weak for low vision. Treat it as a minor finding, not a false positive.
  - **repeating-gradient-stripes** on the held-seat hatch (`site.css:516`). This is a false positive: DESIGN.md specifies the hatch as the non-hue signal for held seats.
- The design choices you might expect to be flagged produced nothing: uppercase condensed titles, the 13px floor and square corners.

## Overall Impression

There is a big jump since 2026-10-06. The Persuade surfaces and the hall plan now carry the brand, and the booking path is honest and accessible. What is left is mostly failure and edge states rather than look:

- a blank page on token failure
- a layout shift at the pay button
- stale "upcoming" data that makes the admin look broken during a demo

The biggest opportunity is the payment-success moment. It is the peak, yet "Платено" is the quietest text on the page.

## What's Working

1. **The hall plan is properly accessible.**
   - It is a single tab stop with roving tabindex, arrows, Home/End and Enter.
   - Labels are full ("Ред 4, място 6, стандартно, 35,00 €, свободно").
   - The live region announces changes only.
   - The selected seat uses the event ink plus a 3px border.
2. **The posters are a typographic identity, not a template in three colours.**
   - Nothing is under 13px at 375px, and nothing overflows.
   - The first poster is above the fold on a phone.
3. **The copy is honest and Bulgarian.**
   - The hold promise sits beside the commit button, and the 24 h cancel rule appears inline.
   - Login errors are linked with `aria-describedby`, and focus moves to the first error.

## Priority Issues

- **[P1] Blank white page on any antiforgery failure**
  - **Why it matters:** this happens after logging in on another tab, an expired session or a back-button resubmit. A user hit it mid-cart, and the page gives no feedback and no way back.
  - **Cause:** the global `AutoValidateAntiforgeryTokenAttribute` (`Program.cs:44`) also runs when `UseStatusCodePagesWithReExecute` (`Program.cs:90`) re-executes the POST into `Home/Status`. The status page itself then fails with 400.
  - **Fix:**
    - Add `[IgnoreAntiforgeryToken]` to `HomeController.Status` and `Error`.
    - Add a 400 case to `Home/Status.cshtml`: "Сесията ви е изтекла. Опитайте отново.", with a link back.
  - **Suggested command:** $impeccable harden
- **[P1] Layout shift swallows clicks at checkout**
  - **Why it matters:** the first "Плати" click after a bad card did nothing. Blur validation inserts an error line, which moves the button out from under the pointer. A dead click at the payment moment is peak anxiety.
  - **Fix:**
    - Reserve one line under each payment field (a min-height feedback slot).
    - Or validate on submit, then on input.
  - **Suggested command:** $impeccable harden
- **[P2] Stale and closed states look live**
  - **Why it matters:**
    - The dashboard filters from midnight, so shows that already started appear as "0 % · 0 от 140". To the evaluator this reads as broken.
    - Admin Прожекции opens on past dates.
    - On a phone, a closed hall looks bookable, because the "Продажбата приключи" line sits below the grid.
  - **Fix:**
    - Filter on `StartsAt > now`, and default Прожекции to upcoming.
    - Put the closed-hall notice above the legend and grey the hall.
  - **Suggested command:** $impeccable clarify
- **[P2] Repeated controls are unnamed for screen readers, and the heading order is off**
  - **Why it matters:** in the profile, "Покажи билета" and "Откажи" repeat N times with no object named (`Profile/Index.cshtml:52`, `_CancelControl.cshtml:6`). DESIGN.md requires destructive controls to name their object. Other problems:
    - Every ticket article is labelled "Билет за {title}" with no seat (`_TicketCard.cshtml:4`).
    - The invitation title is a `div`.
    - On details, the poster h2 comes before the h1, and the title is duplicated (`Details.cshtml:15`, `:21`).
    - Ratings are read twice (`Home/Index.cshtml:110-111`).
  - **Fix:**
    - Use `aria-label="Откажи билета: ред 5, място 6, „…“"` and add the seat to each article label.
    - Make the invitation title the `h2`.
    - Drop the duplicate poster title on details, or hide it from assistive technology.
  - **Suggested command:** $impeccable audit
- **[P2] Promo, concession and success feedback is weak**
  - **Why it matters:** the cart doesn't show what the promo saved. An invalid promo field keeps a neutral border despite `aria-invalid=true`. "Платено · поръчка №13" is a 13px muted kicker (`Confirmation.cshtml:7`), and the `success` token goes unused.
  - **Fix:**
    - Add "Промо WELCOME10 −7,00 €" with the original price struck through.
    - Give `[aria-invalid=true]` the danger border.
    - Open the confirmation with a large affirmative "Платено" in success ink.
  - **Suggested command:** $impeccable clarify

## Persona Red Flags

**Casey (distracted, on a phone at the door):**
- On details, the poster band and the duplicate h1 push "Избери места" below the fold.
- On the seat map, row numbers are scrolled out of view, even in the 10-seat Варна hall.
- A closed hall shows no signal on screen.
- Good: the profile puts "Покажи билета" first, and the QR code is large.

**Sam (screen reader / keyboard):**
- The seat map is excellent.
- The profile has unnamed, repeated "Откажи" and "Покажи билета" buttons.
- On details, the heading order runs h2 before h1, and the title is duplicated.
- Ratings are announced twice.
- After a token failure, the blank page is silence.

**Учителят (evaluator walking the demo data):**
- The dashboard is a wall of "0 % · 0 от 140", including shows that already ran.
- Admin Прожекции opens in the past.
- A spurious vertical scrollbar shows on the admin tab bar on Windows: `overflow-x:auto` (`site.css:794`) plus `margin-bottom:-1px` on the links (`site.css:802`).
- A logged-in user who visits /Account/Login sees a bare login form.
- The expired code SUMMER25 gets the generic "невалиден или изчерпан".

## Minor Observations

- Posters repeat the city: "Морска зала Варна, Варна".
- "Оценки" uses `h2.h4`, unlike the headline-style sibling sections (`Details.cshtml:67`). The review form defaults to 5★.
- Promo formatting is inconsistent: "(−10 %)" vs "(−10%)".
- Admin and report date inputs render in the English browser locale ("01-Oct-2026").
- In dark mode, sold vs free seats differ by about 1.5:1 in fill, and the sold numbers measure 4.1:1 (detector).
- The empty cart is bare: one sentence and a button.
- Clicking blank space focuses `main#content`, which shows a 3px frame around the page after keyboard use.
- On the details page, a theatre poster's title is small inside a large vermilion field.

## Questions to Consider

- If the invitation is the peak, why is "Платено" the quietest text on the page?
- The hold badge appears twice on cart and checkout at desktop width. Should the page header replace the nav stub there?
- People think in evenings, not seats. Should "Моите билети" group by showtime, with one "Покажи билетите" per evening?
