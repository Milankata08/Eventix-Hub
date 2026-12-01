---
target: the site (public Views + Admin area)
total_score: 27
max_score: 40
na_heuristics: 
p0_count: 0
p1_count: 3
target_identity: "file:C:\\Users\\Kris\\Desktop\\eventixhub\\EventTixHub.Web\\Views"
timestamp: 2026-10-07T11-33-31Z
slug: eventtixhub-web-views
---
Method: dual-agent (A: design-review sub-agent · B: detector sub-agent)

**Target:** whole site: `EventTixHub.Web/Views` plus `Areas/Admin/Views`, `site.css`, `site.js`, `seatmap.js`. Live app on localhost:5226, checked at desktop 1280px and phone 390px, in light and dark themes. The parent checked every P1 code claim against the source.

### Design Health Score

| # | Heuristic | Score | Key Issue |
|---|---|---|---|
| 1 | Visibility of System Status | 2 | The hold countdown is excellent. But every visit to a seat plan raises a false `role="alert"` about "място 0" (seatmap.js:213-224). On phones, notices render under the fixed summary bar. The nav marks Количка as the current page on the seat plan (_Layout.cshtml:41) |
| 2 | Match System / Real World | 3 | Domain words are right. Slips: the masthead says "в Варна" (Home/Index.cshtml:20); the phone hold badge "8:38" reads as a clock time; "Морска зала Варна, Варна" |
| 3 | User Control and Freedom | 3 | Good: Премахни per seat, "Опитай отново със същите места", a confirm before cancelling. Gaps: the expired-hold notice cannot be dismissed; removing a cart line gives no feedback; the admin VIP row toggle posts with no confirm |
| 4 | Consistency and Standards | 3 | Admin filter buttons are named Търси / Филтрирай / Покажи beside selects that already autosubmit. The cart concession needs "Приложи" while every other select autosubmits. Cart and checkout show two countdowns |
| 5 | Error Prevention | 3 | Good: taken seats are aria-disabled, the 10-ticket cap is stated, the DB refuses a double sale. Gaps: admin Жанр is free text, so typos become public filter options; the VIP toggle reprices with no confirm |
| 6 | Recognition Rather Than Recall | 3 | Good: the legend, the priced VIP band, full seat labels. Gaps: checkout drops the zone and the concession (Checkout.cshtml:26); the buyer's own held seats show as "резервирано" |
| 7 | Flexibility and Efficiency | 2 | The hall keyboard model and the autosubmit filters are real accelerators. Admin has no sorting and no bulk actions, and admin sign-in lands on the public Афиш |
| 8 | Aesthetic and Minimalist Design | 3 | The poster wall is strong. Noise: the title is printed twice on the details page; the hold badge appears twice; a `.chips` cascade bug strands the city select on its own row (site.css:549-550); a stray scrollbar sits on the admin tab bar |
| 9 | Error Recovery | 3 | Good: Bulgarian messages, `aria-describedby`, focus moves to the first error, and hold expiry preselects the lapsed seats. Gaps: invalid fields get no danger border; the expired code SUMMER25 says "невалиден или изчерпан" (OrderService.cs:184) |
| 10 | Help and Documentation | 2 | Inline promises are good (the hold, the card check at the door, the 24 h cancellation rule, the simulated payment). Missing: any hint that arrows move between seats; password rules before the error appears; what VIP means |
| **Total** | | **27/40** | **Acceptable** (one point under Good) |

### Design Specificity Verdict

**LLM assessment:** The site is authored for this product, not interchangeable:
- three poster voices: the centred theatre stack with a double rule, the film poster whose screen arc echoes the hall, and the concert gig bill with an ink stage bar
- Sofia Sans with Bulgarian letterforms, and one spot ink per art form
- the hall drawn as the room (ЕКРАН arc or СЦЕНА block), the hold badge as a ticket stub, and the confirmation as a покана
- domain vocabulary throughout

The Operate forms (login, register, checkout, admin) are stock Bootstrap in the house type, which is acceptable for Operate. The real problem is that the implementation breaks the system's own named rules in visible places (see the P2 type issue). The identity is real; where it fails, the code contradicts the design system.

**Deterministic scan:** 16 URL scans (8 public pages at 1280×800 and 390×844). 14 were clean. The 2 findings are both `clipped-overflow-container`, on the phone event-details band for `/Events/Details/1` (film) and `/Events/Details/4` (concert). A control run with `--no-config` gave the same result, so the clean scans are not caused by design-system suppression.
- **Where both assessments agree:** band clipping. The rule fired on a 1px `.visually-hidden` span, which is technically a false positive. But the clipping it points at is real and bigger than either assessment saw alone. Measured at 390px:
  - 7 of 9 bands overflow, by 27–175px.
  - Two titles are cut: "Тайната на старата къща" by 63px and "Концерт на Васил Найденов" by 18px.
  - Theatre event 9 is clipped by 46px but was not flagged, because theatre bands have no hidden span (a false negative).
- **False positive:** `repeating-stripes-gradient` on the seat map. It is the held-seat hatch in the legend (site.css:510), which DESIGN.md asks for (state shown by pattern, not by hue alone).
- **What the detector cannot see:** the false alert (it is behaviour), the invisible dark-mode menu icon, the 11px poster labels, the ЕКРАН contrast, the `.chips` cascade bug and the invisible admin stage label. All of these came from the review.
- The detector runs signed out, so it could not URL-scan the cart, checkout, profile or admin pages. The seat map was covered by the in-page overlay instead.

**Visual overlays:** Injection succeeded on 6 page loads. Boxes were drawn on `/Events/Details/1` at 390px (the band) and on the seat map (the legend hatch). The [Human] tab was left on the Афиш with detect.js loaded; it shows no boxes because the Афиш is clean.

### Overall Impression
The redesign landed. The Афиш reads like a poster wall from a Bulgarian print shop, and the hall plan and the hold are specific to the product, fully usable by keyboard, and honest by design. The score is held down by cheap, visible defects that an evaluator hits in the first two minutes:
- a false conflict alert on every seat plan
- phones clipping both signature components (the hall plan and the event band)
- an invisible menu icon in dark mode
- a grammar slip on the masthead

The biggest opportunity is one pass on honest status and fitting phone layouts. Most P1 fixes are 1–10 lines, and the review estimates that they alone would move the score into Good.

### What's Working
1. **The poster wall.** Three different compositions, not one template recoloured. Titles are real HTML fitted to the poster width, and the whole poster is one link with a 3px ink focus ring. The detector found nothing on the Афиш at either width, with or without design context.
2. **The hall plan's keyboard model.**
   - One tab stop with a roving tabindex: arrows, Home/End, Enter/Space.
   - `aria-pressed` on selected seats; `aria-disabled` (not `disabled`) on taken ones, so they stay reachable and announced.
   - Polite announcements such as "Добавено: ред 2, място 4. Общо 23,00 €."
   - Seats update in place every 5 seconds without moving focus.
   - Verified by keyboard on `/Booking/Seats/4`.
3. **The hold as a promise.**
   - A countdown seeded by the server appears on every page, the 404 page included.
   - It turns urgent at 2:00 and speaks only at thresholds.
   - At 0:00 the cart names the lapsed seats, and "Опитай отново със същите места" restores them.
   - Verified live through an actual expiry.

### Priority Issues

**[P1] False seat-conflict alert on every seat-plan visit**
- **What:** When the URL has no `?seats=`, `preselect()` turns the empty value into `['']` and then `[0]`. `Number.isInteger(0)` passes, so the `role="alert"` notice says "Тези места не са свободни и не бяха избрани: място 0." (seatmap.js:213-224, _Hall.cshtml:52).
- **Why it matters:** The highest-stakes screen opens with a false warning. Screen readers announce it before the hall, and evaluators will read it as a bug. It breaks the principle "Report live state honestly".
- **Fix:** `.split(',').filter(Boolean).map(Number).filter(n => Number.isInteger(n) && n > 0)`, plus one check that an empty query preselects nothing and shows no alert.
- **Suggested command:** $impeccable harden

**[P1] Phones clip both signature components**
- **What, hall plan:**
  - The screen-arc SVG (`width:100%`, viewBox 400×28, site.css:476) sets the width of `.hall-inner{width:max-content}` (site.css:473). Even the 8-seat Камерна needs 408px in a 358px frame, so it loses its right-hand row numbers.
  - Зала 1 opens showing seats 1–9 of 14, with ЕКРАН and "VIP · 14,00 €" off-centre and no swipe cue.
  - Notices render after the hall, under the fixed summary bar. The bar is 121px tall, but only `padding-bottom: 6rem` (96px) is reserved (site.css:466).
- **What, event band:** `.poster--band{aspect-ratio:16/10}` plus `.poster{overflow:hidden}` (site.css:578, 583) causes the clipping measured above. It breaks the Fit Rule ("never truncated").
- **Why it matters:** Casey checks the event and picks seats on a phone. The date and the centre seats are exactly what gets cut, and the product promises that a 375px phone works.
- **Fix, hall plan:**
  - `.hall-front{width:0;min-width:100%}` so the arc never sets the hall's width.
  - After the first build, centre the frame: `frame.scrollLeft = (frame.scrollWidth - frame.clientWidth) / 2`.
  - Add `mask-image` edge fades when the frame can scroll.
  - Move `[data-role=notice]` and `[data-role=status]` above the hall.
  - Size the bottom padding from the bar's real height.
- **Fix, band:** use `min-height` with an automatic height instead of `aspect-ratio`.
- **Suggested command:** $impeccable adapt

**[P1] The dark-mode phone menu button is an empty box**
- **What:** Bootstrap 5.3.3 already ships a light toggler icon under `[data-bs-theme=dark]`. Line 432 of site.css adds `filter: invert(1)`, which turns the icon dark on the `#121211` background. The theme follows the OS, so every phone in dark mode gets the empty box.
- **Why it matters:** That button is the only route to Профил (tickets at the door), Вход/Регистрация, Изход and the theme toggle.
- **Fix:** delete line 432 of site.css. Optionally add a visible "Меню" label.
- **Suggested command:** $impeccable polish

**[P2] The type system breaks its own named rules**
- **What:**
  - **Theatre posters never print "Театър".** The kicker slot shows the venue (_Poster.cshtml:41), so colour is the only type cue. DESIGN.md's theatre composition (venue first) contradicts its own "type word on every poster" rule, and the code followed the composition.
  - **Poster labels are 11px.** The kicker, date and venue lines use `max(0.6875rem, 4.2cqi)` (site.css:590), which is 11.1px on the 1280px wall. The floor is 13px.
  - **The ЕКРАН label uses type ink as text** (site.css:477). Film ink on the dark background is about 2.6:1, which fails AA and the Field Rule.
  - **The concert stage bar disappears in dark mode.** It is fixed at `#171614` (site.css:626) and merges into the `#121211` page, so the poster loses its bottom edge.
  - **The admin venue plan's stage label is invisible.** `.venue-plan` sets `--type` but not `--on-type` (site.css:838), so the СЦЕНА label is ink on ink.
  - **Hall labels are under the floor:** seat numbers are 12px and row labels 12.8px (site.css:482).
- **Why it matters:** The posters are the Persuade surface and the core of the brand. Colour-only cues and 11px dates fail Sam and Casey first, and evaluators see a black bar with no text in admin.
- **Fix:**
  - Theatre kicker "Театър · {зала}", and amend DESIGN.md's theatre composition to match.
  - Set poster labels to at least `0.8125rem`.
  - Set ЕКРАН in `--ink`.
  - Add a 1px rule to the stage bar in dark mode.
  - Add `--on-type: var(--sheet)` to `.venue-plan`.
  - Set seat numbers to 13px.
- **Suggested command:** $impeccable typeset

**[P2] The payment confirmation is too quiet**
- **What:**
  - The confirmation leads with a 13px muted "Платено · поръчка №12 · 28,00 €", and the real h1 is visually hidden (Confirmation.cshtml:7-8).
  - Checkout lines read only "Ред 1 · място 4" plus the price, with no zone or concession (Checkout.cshtml:26).
  - A past order still says "Очакваме ви на прожекцията".
  - The ticket page has no h1 and no venue address.
- **Why it matters:** Payment is the most anxious moment, and its confirmation is the last impression of the flow (peak-end). Right now it ends on small grey capitals.
- **Fix:**
  - A visible headline in the success colour: "Платено. Билетите са ваши."
  - Checkout lines such as "Ред 1 · място 4 · VIP · Студент −20 %".
  - For past showtimes, "Прожекцията беше на …".
  - An h1 and the address on the ticket page.
- **Suggested command:** $impeccable delight (for the checkout lines: $impeccable clarify)

### Persona Red Flags

**Casey (phone, one hand, at the door)**
- In dark mode the menu is an empty box, which hides Профил.
- The hold badge "7:29" with a clock glyph reads as the time of day (`.hold-sentence` is hidden below md, site.css:725-727).
- Зала 1 opens on seats 1–9, and seat conflicts land under the bottom bar.
- The band poster hides the date and the venue.
- The profile shows one card per ticket: 9 identical "Дюн: Част втора" cards.
- The ticket page has no address.

**Sam (keyboard and screen reader)**
- The "място 0" alert is announced first on every seat plan.
- Nothing says that arrows move between seats; the single tab stop skips the remaining 47–139 seats.
- Theatre posters never say "Театър".
- After a promo-code error, focus sits on the page body and the error, at the bottom, is not announced.
- The three "Приложи" buttons in the cart don't say which seat they apply to ("Премахни" does).
- The ticket page has no h1.

**Riley (stress tester)**
- A seat plan without `?seats` shows the false alert.
- The expired-hold notice cannot be dismissed.
- A showtime that already started (`/Booking/Seats/1`) shows a plan that looks free, with the "sales closed" message below the fold.
- Admin lists today's 12:00 showtime as upcoming at 14:25.
- The expired code SUMMER25 gets "невалиден или изчерпан".
- Expiry "13/20" gets a format error instead of an invalid-month message.
- A search for "zzzz" suggests "Опитайте друг град или дата.".

**Administrator (laptop)**
- Sign-in lands on the public Афиш, not the Табло.
- A stray vertical scrollbar sits under the tab bar on every admin page: `overflow-x:auto` forces vertical scrolling too, and the links' `margin-bottom:-1px` overflows by 1px (site.css:784, 792).
- Venue plan: the stage label is invisible, the row buttons read "VIP" on standard rows (the action looks like the state), and the VIP rows misalign.
- Жанр is free text.
- Reports have no total row, money sits left-aligned under the bars, and the 29-row occupancy table has no sorting or filter.

**Exam evaluator (walking the demo)**
- The first screen says "в Варна".
- The first seat plan warns about "място 0".
- Admin shows the scrollbar artifact and a black bar with no text.
- A phone demo in dark mode has no menu icon.

### Minor Observations
- **Masthead grammar:** "в Варна" should be "във Варна" (Home/Index.cshtml:20). It is the first line an evaluator reads. Either list the cities in the footer's order (София · Пловдив · Варна) or use "във" before в/ф.
- **Filter layout bug:** `.chips{width:100%}` (site.css:550) comes after the md rule `width:auto` (site.css:549) and wins. On desktop the city select sits alone on a row, and there are 10 controls before the first poster.
- **No `.input-validation-error` style:** invalid fields get no danger border, which DESIGN.md requires. Errors rendered by the server also lack `aria-invalid`; client-side validation sets it.
- **Nav state:** Количка is marked current on `/Booking/Seats` (_Layout.cshtml:41 matches any Booking action).
- **Urgent colour:** the urgent red `#B42318` is close to theatre vermilion `#C3361C`, and the urgent copy never becomes an action ("Платете до 1:30").
- **Alerts:** `.alert-warning` keeps the ink border and has no lead word (site.css:347-355), so seat-plan and expiry notices look neutral, against DESIGN.md's alert spec.
- **Event details:** the title is printed twice (poster and H1). The sparse lg hero puts "Избери места" at the fold (`/Events/Details/8`).
- **Uneven wall:** "★ 3,0" appears under only 2 of 9 posters, so the poster rows are uneven.
- **Dash style:** seed venue names use a spaced hyphen ("Зала 1 - Арена Сердика"); PRODUCT.md uses an en dash.
- **Nav and profile:** the nav shows the email, not the name. Profile "Няма билети." has no call to action, and the history is not grouped by order.
- **Admin details:** "Редакция на събитие" doesn't name the event; there is no preview of the generated poster in the form; list thumbnails repeat the Вид column; `_Bar` uses `role="progressbar"` where meter semantics would fit.
- **Confirm dialogs:** ticket cancel and review delete use the browser's native `confirm()`, outside the house style. The ticket page's type cue is colour-only (its top border).

### Questions to Consider
- What if the hall opened centred on the best seats, with the screen or stage pinned in view and the summary bar as the only phone chrome?
- Why is "Платено" so quiet? What if it were the loudest line on the page, printed in the event's ink like the покана it claims to be?
- Should the poster be the details page's H1, instead of repeating its title beside it?
- Is "your own held seats look taken" now the biggest source of confusion in booking, even though it is formally out of scope?
- Could urgency use shape or copy (the stub tearing, "Платете до 1:30") instead of a red that collides with theatre vermilion?
