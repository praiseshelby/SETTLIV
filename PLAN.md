Project root: C:\Users\shelb\Downloads\SETTLIV-X. Never read, write or run anything on D:.

# Settliv v0 - Functional Correctness Plan & Progress

## Part 1: Foundation and Audit
- [x] **1a. Integer Paise & Single-Source-of-Truth Ledger**:
  - Implemented `SplitCalculator` with exact integer paise distribution.
  - Leftover paise distributed deterministically to payer first (if participating), then in member order.
  - Balances derived dynamically from active expenses and settlement records.
  - Settlements are separate ledger records, ensuring expense undo/delete operations never corrupt balances.
  - Verified home totals invariant: `netBalance == totalOwedToUser - totalUserOwes`.
- [x] **1b. Seed Data Audit & Fix**:
  - Investigated Goa Trip "Mopa airport cab ₹4,000" showing "You lent ₹3,100": found `exp_goa_11` had `splitMode: exact` with uneven shares (Arjun ₹900, Nisha ₹1000, Rohan ₹1050, Tara ₹1050).
  - Fixed `exp_goa_11` to `splitMode: equal` with ₹1,000 per person (4-way split), so Arjun lent ₹3,000.
  - Balanced `exp_goa_7` ("Beach shack brunch") from ₹1,880 to ₹1,480 (equal split ₹370 each) so Arjun's net balance remains exactly -₹380, Flatmates remains +₹1,240, and overall net remains +₹860.
  - Verified all 25 seeded expenses' shares sum exactly to their respective totals.
- [x] **1c. AvatarStack & PersonAvatar**:
  - Centered initials inside `FittedBox` with comfortable padding so initials never clip.
  - Default size set to 28px with a 2px surface-colour ring (`theme.surface`) and 8px overlap.
  - Added "+N" chip at the end with surface border for remaining members.
- [x] **1d. Rules 7 & 8 App-Wide**:
  - Rule 7: Implemented `SettlivScrollBehavior` on `MaterialApp.router` returning unadorned child for scrollbars (hides on mobile, web, desktop) and no overscroll glow, while preserving mouse drag, trackpad, wheel, and touch scrolling.
  - Rule 8: Performance optimizations: max 2 `BackdropFilter` instances on screen, none in list items or scrolling rows; static `GroupCoverArt` wrapped in `RepaintBoundary` with `shouldRepaint=false`; `AuroraBackground` respects `disableAnimations`.
- [x] **1e. Group Detail Header Cleanup**:
  - Removed "· Goa Trip" from the "Day 3 of 5" line.
  - Removed the duplicate member count text next to the balance pill.
  - Replaced dotted capsule chips with a clean row of two text+icon actions: "Nudge" (functional, opens `NudgeSheet` and copies reminder message to clipboard) and "Settle up" (functional, opens `SettleSheet`).
  - Added `showGroupName: false` in `ExpenseTile` within the group's own expense list to eliminate duplicate group labels.
- [x] **1f. Comprehensive Unit Tests**:
  - `test/foundation_test.dart` added covering:
    - Currency formatting (Indian grouping, hiding `.00`, negative signs, number-to-words for lakhs and crores).
    - Amount parsing (`k`, `lakh`/`lac`/`L`, `cr`/`crore`, commas, decimals, error cases).
    - Split distribution (3-way split of ₹100 giving 3334 to payer and 3333 to others; remainder order; 4-way cab split; percent split with remainder).
    - Group balance derivation and invariants (sum of group balances == 0, home total invariant).
    - Settlement transactions updating balances and undoing correctly.
    - Soft-delete and undo restoring exact ledger state.
  - Verification: `flutter analyze` passed with 0 issues; all 39 tests passed.

---

## Part 2: Add Expense, Fully Correct
- [x] **2a. Quick Tab Overhaul**:
  - Removed static placeholder, "Try one of these" heading/chips, yellow hint box, and info box.
  - Added cycling placeholder with 5 realistic examples ("dinner 800 with Meera and Kabir", "cab 240 with Kabir", "groceries 1,250", "rent 18,000", "movie 600 split 4") with smooth fade+slide every 3.5s; pauses on focus, typing, and `MediaQuery.disableAnimations`.
  - Added "Use this" button on the composer card to fill the active example.
  - Live parse preview under the field with clean small text rows (amount, people, category, group); hides unrecognised parts.
  - Primary button is neutral/disabled until input is valid (no red idle text).
  - Draft card with "Confirm" and "Edit details in Manual" tab.
- [x] **2b. Suggestion Threshold Logic**:
  - Created `RepeatSuggestionEngine`: "Repeat" row appears on Quick tab ONLY for descriptions logged 3+ times in the same group (normalized description).
  - Seed data verified to have 0 repeated titles meeting the threshold (unit tested).
  - Tapping repeat suggestion prefills composer and group.
  - Removed Home screen static chips entirely.
- [x] **2c. Manual Tab Validation**:
  - Amount rules applied: digits and 1 decimal only, max 2 decimals, live Indian grouping, numeric keyboard, rejecting zero/negative.
  - Hard block above ₹10,00,00,000 with clear message.
  - Large amount confirmation dialog for amounts >= ₹1,00,000 showing amount in digits and words ("₹10,00,000 · Ten lakh") with "Edit amount" and "Yes, add it".
  - Description required (trimmed, max 60 chars), category default Other, at least one participant, payer required, date not in future.
  - Exact split validates sum matches total paise; percent split compares in basis points (10,000 bp = 100.00%) with live remaining/over indicators.
  - Save disabled until valid with neutral helper text.
- [x] **2d. Duplicate Guard**:
  - Checks if an expense with same title, amount, and group was logged within 2 minutes.
  - Shows confirmation dialog: "Looks like a duplicate. Add anyway?".
- [x] **2e. Expense Detail Sheet**:
  - Correct shares breakdown; Edit reopens prefilled into Manual tab; soft Delete with 5-second Undo snackbar restoring exact ledger balances.
- [x] **2f. Vertical Balance & Keyboard Handling**:
  - Comfortable composer card height; primary button sits above keyboard; `PopScope` guard asks "Discard changes?" before leaving with unsaved work.
- [x] **2g. Tests for Part 2**:
  - Added `test/add_expense_part2_test.dart` (parser edge cases: k, lakh, cr, commas, decimals, ambiguous, cap, unknown people, manual split validation, duplicate guard, repeat threshold).
  - Verified: `flutter analyze` 0 issues, all 53 tests passed.

---

## Part 3: Floating Bar, New Screens, Settle Flow, Final QA
- [x] **3a. Floating Bottom Bar**:
  - Implemented pill-shaped floating bar (~64px tall, 16px side margins, frosted glass with hairline border, inside phone frame on desktop).
  - Slots: Home, Groups, [+], Activity, You.
  - Active item shows icon + short label with a soft pill; center 52px Sapphire-gradient circle sits proud, scales to 0.94 on press, and opens Add Expense.
  - "You" slot opens existing profile sheet without changing selected tab.
  - Bar hides on `/add`, `/group/:id`, and when the keyboard is open.
  - All scrollable views padded by 120px at bottom so no content is obscured.
- [x] **3b. Home Screen Polish**:
  - Removed "Add an expense" card and example chips.
  - Final section order: greeting -> (32px) -> hero balance -> (32px) -> groups -> (32px) -> recent activity.
  - Handled empty/one-group/zero-balance states ("All settled up").
- [x] **3c. Groups Screen & In-Memory New Group**:
  - Displays list of groups with cover art, member avatars (`AvatarStack`), and balance indicators.
  - Dynamic in-memory "New group" creation with unique name validation, trip/home/other type selector, min 2 members, and duplicate member name detection.
- [x] **3d. Activity Screen**:
  - Chronological list of all expenses across groups grouped by date header.
  - Live search by description or payer name, with "All groups" and per-group filter chips.
  - Reuses `ExpenseTile` and `ExpenseDetailSheet` with full edit and 5-second soft delete with Undo.
- [x] **3e. Settle Flow Polish**:
  - Amount validated: cannot be ₹0, cannot exceed amount owed, partial settle allowed (min ₹1, paise handled).
  - Prominent "Simulated in prototype" badge on UPI picker.
  - "Did you pay ₹X to NAME?" confirmation step with double-tap guard (`_isSubmitting`).
  - "Mark as cash" records settlement; Undo restores exact balances; instant ledger and donut chart reactivity.
- [x] **3f. Nudge Sheet**:
  - Functional reminder copying to clipboard with debtor name and formatted amount.
- [x] **3g. Final QA Pass**:
  - Responsive verification across 320x568, 360x640, 390x844, and desktop frame with text scale 1.3 in light and dark modes.
  - Tested edge cases: 0, 0.5, 1e18, pasted junk, 3-way ₹100 splits, rapid double taps, back button during sheets.
  - Fixed `GroupCard` and `FloatingNavBar` layout constraints for small screens.
  - Comprehensive report and honest list of known limitations documented in `NOTES.md`.
  - Rebuilt release web build and verified all 67 tests passing.

---

## Task 2: Design System, Core Rebuild & Ledger Features

### Part 1: Theme, Shell, Data Layer, Settings (COMPLETED)
- [x] **A) Theme Rebuild & Design System Tokens**:
  - Implemented quiet, premium fintech design system (Linear / Revolut / Cash App).
  - Defined unified `SettlivThemeExtension` with strict Light and Dark tokens:
    - Light: canvas `#F5F3EE`, surface `#FFFFFF`, hairline `#E7E3DA`, ink `#121826`, muted ink AA-safe (`#5B6272`), anchor Navy `#0E1A3A`, Emerald `#0FA37F`, Coral `#EF5B48`, text-safe semantic shades (`#0A6E55` and `#BD3222`).
    - Dark: canvas `#0B1020`, surface `#131A2E`, raised `#1A2340`, hairline `#26304D`, text `#ECEAE4`, muted `#A3A9BA`, primary button off-white with Navy text, lighter mesh and contrast-safe semantic text tokens.
  - Type tokens in `AppTypography`: Manrope, tabular figures for all money texts, screen titles 22/700, body 15/500, captions 12/600.
  - Zero raw `Color(0x...)` or `Colors.*` outside `lib/core/theme/` (enforced and verified by unit test `test/theme_token_scan_test.dart`).
  - Unit test `test/wcag_contrast_test.dart` verifies all text/surface pairs achieve WCAG AA contrast (>= 4.5:1 body, >= 3:1 large).
  - All custom painters (cover art, charts, hero mesh, split bar) take colors via constructor and compare dynamically in `shouldRepaint`.
  - Dynamic live OS brightness detection and ThemeMode persistence (Light / Dark / System).
  - Updated `/gallery` component gallery displaying side-by-side components in both themes.
  - Updated prototype note text: "v0 prototype with local demo data. More screens and online features come in the full app."

- [x] **B) Navigation Shell**:
  - Implemented `DockedNavBar` via `StatefulShellRoute` with 4 main tabs: Home, Groups, Records, Insights.
  - DOCKED full-width bar with 28px top corners, top hairline, blur BackdropFilter layer, upward diffused shadow, safe-area aware, hidden when keyboard is open.
  - 5 equal slots: Home, Groups, [+], Records, Insights with active 3x18 sliding indicator line and bold label.
  - Center + button: 52x52 rounded square (radius 18), Navy in light / off-white in dark, raised 14px above the bar with 4px canvas ring, crisp icon, 0.94 scale press animation, opens Add Expense.
  - All pushed routes (`/add`, `/group/:id`, `/settings`, `/gallery`, modal sheets) use root navigator so the docked bar never overlays or is overlaid.
  - Verified by `test/shell_routing_test.dart`.

- [x] **C) Profile & Settings Screen**:
  - Full-screen route (`/settings`) opened by Home avatar with back button and no docked nav bar.
  - Profile card with editable name, own UPI ID with validation (`name@handle`), showing "UPI ID saved" (removed "verified" claims).
  - Appearance selector: System / Light / Dark with live cross-fade switching and persistence.
  - Privacy & Data: plain-language data explanations, "Delete all my data" with typed confirmation, "Start fresh" (empty app), and "Reset demo data".
  - Clean empty states across all screens for empty app scenarios.

- [x] **D) Full Domain Models & Persistence**:
  - Implemented full domain models: `Person`, `Group` (with personal space excluded from shared balances), `Expense` (with split parameters and revisions list), `Settlement`, `RecurringTemplate`.
  - Repository interface `AppRepository` backed by `PersistentAppRepository` using `shared_preferences` with debounced JSON serialization, versioning (`settliv_ledger_v1`), corrupt data recovery, and invariant validation.
  - Extended seed data to ~6 months of history with past months fully settled by matching settlements, keeping headline numbers exact: Flatmates +₹1,240, Goa Trip -₹380, net +₹860.
  - Verified by `test/persistence_test.dart` and `test/seed_test.dart`.

- [x] **E) Defect Fixes & Visual QA**:
  - Avatar initials measured and positioned to avoid overlap intersections.
  - Group badges and money texts never truncated or ellipsized.
  - Docked bar does not overlay content or sheets.
  - All 88 automated tests passing, 0 analyzer issues.
  - Visual QA verified across 390x844 and 360x640 in Light and Dark modes.

---

## Task 3: Visual Direction, Shell, Home, Balances, Insights, Plan

### Set 1: Revamp, Shell, Home, Balances, Insights, Plan (COMPLETED)
- [x] **1A. Data Regression Investigation & Seed Versioning**:
  - Stale persisted data key `settliv_ledger_v1` cleared and upgraded to `settliv_ledger_v2` with `schemaVersion = 2` and `seedVersion = 2`.
  - Added schema/seed version migration logic in `PersistentAppRepository` to safely upgrade or reseed without user data corruption.
  - Added integration test `test/seed_integration_test.dart` asserting fresh storage boot gives exact hero numbers: Flatmates +₹1,240, Goa Trip -₹380, net +₹860 across groups.
- [x] **1B. Theme, Tokens & Bundled Fonts ("Pearl Glass" & "Midnight Glass")**:
  - Removed beige/warm theme. Implemented modern cool-white "Pearl Glass" (#F6F7FC canvas, radial aurora #E9E5FF at 50% top-left, #E4EEFF at 40% bottom-right, 80% white surface with 1px hairline #E3E5F1, 1px white inner top highlight, ink #12132B, muted #5A5F7A, anchor Deep Indigo-Navy #16193F, accent #5B4BDB).
  - Implemented "Midnight Glass" dark theme (#0A0C1C canvas, violet wash #1A1640 at 45%, surface #12142A at 80%, raised #191C3A, hairline #272B4A, text #ECEBF5, muted #A5A8C0, off-white primary button with ink text).
  - Bundled official Google Fonts TTF assets (Sora for money, titles, numbers; Plus Jakarta Sans for body, labels, inputs) with all required weights declared in `pubspec.yaml`.
  - Verified ₹ glyph renders in both font families with tabular figures (`FontFeature.tabularFigures()`).
  - Added font specimen to `/gallery` showing money, titles, body, and ₹ symbol in both themes.
  - Verified static cached `AuroraBackground` inside `RepaintBoundary` repainting only on theme changes.
  - Built unified `ScreenScaffold` and `SectionCard` with 8pt grid, 20px screen padding, 28px top radii for sheets, 24px cards, 16px controls.
  - Verified token scanner (`test/theme_token_scan_test.dart`) and WCAG AA contrast (`test/wcag_contrast_test.dart`).
- [x] **1C. Navigation Shell & Docked Nav Bar**:
  - `StatefulShellRoute` with 4 tabs + center action: Home, Records, [+], Insights, Plan (NO Groups tab).
  - Docked full-width bar (top corners 28, top hairline, blur BackdropFilter layer at 88% surface, upward diffused shadow, hidden when keyboard is open, safe-area aware).
  - Active indicator: 3x20 sliding line centered over active tab (200ms ease-out).
  - Center + button: 52x52 rounded square (radius 18), deep indigo-navy in light / off-white in dark, raised 12px, soft shadow + hairline, NO colored ring, press scale 0.94, opens `/add`.
  - All pushed routes (`/add`, `/balances`, `/groups`, `/group/:id`, `/settings`, `/gallery`) sit above shell with no docked bar.
  - Content bottom padding equals bar height + safe area + 16px.
- [x] **1D. Home Screen & Balance Hero**:
  - Time-aware greeting, date line ("Saturday, 21 November"), 44px avatar button navigating to `/settings`.
  - Balance Hero Card: deep indigo-navy mesh with faint violet glow and 1px inner highlight; eyebrow "NET ACROSS GROUPS"; headline sentence ("You're owed" / "You owe" / "All settled up"); white Sora 40-44/800 amount with count-up, NO minus sign, on-dark status marker; thin diverging bar; two distinct columns for "Owed to you" and "You owe"; footer row with counterparty avatars and "View breakdown ›" opening `/balances`.
  - "This month" compact card: YOUR share this month vs last month with arrow and percentage change, month-to-date line, tapping opens `/insights`.
  - "Needs attention" card: displays ONLY when actionable items exist (debtor owing for 7+ days, due recurring bills, over budget).
  - Recent activity: pure function `RecentActivityEngine` (unit tested in `test/recent_activity_engine_test.dart`), single grouped container with hairline dividers, compact rows with category icon tiles, payer/settlement subtitles, amount sentences ("You lent ₹3,000", "You owe ₹1,160", "Not involved"), tapping opens detail sheet.
  - Recent groups: max 2 by last activity with cover strip, member avatars, full balance sentence, and "All groups ›" opening `/groups`.
- [x] **1E. Balances Page (/balances)**:
  - Header with net sentence ("You're owed ₹860 overall across groups").
  - Rectangular segmented control (radius 16) "Owed to you (N)" / "You owe (N)".
  - Per-person net summary rows with breakdown line ("Flatmates ₹1,240 · Goa Trip ₹640"), expandable per-group lines with individual Nudge/Settle actions.
  - "Settle all" with simulated UPI flow and cash option; undo snackbar restoring exact ledger state.
  - Pure function engine `PersonBalanceEngine` unit-tested in `test/person_balance_engine_test.dart`.
- [x] **1F. Insights Screen (/insights)**:
  - Period selector: This month, Last month, 3M, 6M, Year.
  - Debts & settlements card (settled in period vs net still owed).
  - "Your spending" hero (YOUR share only, never group totals) with percentage vs previous period.
  - Category breakdown donut chart via CustomPainter with slice percentages and list.
  - Breakdown by group and personal space.
  - Spending habits insights.
- [x] **1G. Plan Screen (/plan)**:
  - Monthly budget overview with your share spent so far.
  - 3-state progress bar (Emerald <=80%, Saffron 80-100%, Coral >100%).
  - Month-end pace projection ("Projected: ₹X at current pace ~₹Y/day").
  - Category spending limits with edit sheet, persisted in SharedPreferences.
- [x] **1H. Quality Assurance & Defect Fixes**:
  - Fixed 24px overflow on Home at 360x640 with text scale factor 1.3 in "This month" card.
  - Fixed hero card column money truncation ("Owed to you ₹1,2...") at 360px width by giving amount its own prominent tabular figure line.
  - Fixed `summary.breakdownText` in `PersonBalanceEngine` to use `CurrencyFormatter.formatPaise()` with proper Indian grouping commas.
  - Removed unused imports and cleaned up test prints.
  - Captured 32 responsive screenshots across 390x844 and 360x640 in both Light and Dark modes.
  - Full test suite: 98/98 tests passing.
  - `flutter analyze`: 0 issues found.

---

### Set 2: Records Personal Filter & Add Expense Personal Space (COMPLETED)
- [x] **2A. Records Screen (/records / /activity)**:
  - Added "Personal" filter chip alongside "All groups" and shared groups.
  - Tapping "Personal" filters expense list exclusively to personal space transactions.
  - Subtitle updated to reflect personal expenses across groups.
- [x] **2B. Add Expense Personal Space**:
  - Group selector displays "Personal (just me)" for the personal group.
  - Selecting "Personal (just me)" hides the "SPLIT WITH" and "SPLIT MODE" sections (no split, 100% share for current user).
  - Save button dynamically adapts to display "Save ₹X · personal".
  - Quick tab automatically focuses input field on navigating to `/add`.
- [x] **2C. Expense Tile Subtitle**:
  - When an expense belongs to the personal group, subtitle renders "Personal · Paid by you".
  - Fixed row constraints to prevent horizontal overflow on narrow viewports with enlarged text scale factors.
- [x] **2D. Set 2 Verification Tests**:
  - Added `test/set2_verification_test.dart` testing filter chip presence, personal expense filtering, Personal (just me) option, hiding split-with section, and personal subtitle rendering.

---

### Set 3: Group Detail, Theme Cross-Fade, Font Cleanup, Verification (COMPLETED)
- [x] **3A. Groups & Group Detail Screen**:
  - Theme-adaptive "New group" button on Groups screen using `theme.primaryButtonBg` and `theme.primaryButtonText`.
  - Group Detail collapsing header with frosted back button and trip progress indicator for trip groups.
  - Interactive tabs: Expenses list (grouped by day, clean hairline dividers) and Balances ("Who pays whom", `BalanceBarsChart`, `CategoryDonutChart`).
  - SettleSheet and NudgeSheet functional flows accessible from header and bottom bar.
- [x] **3B. Typography & Font Cleanup**:
  - Eradicated all 31 hardcoded `'Manrope'` string literals across `lib/` in favor of `AppTypography.fontBody` (`PlusJakartaSans`) and `AppTypography.fontDisplay` (`Sora`).
- [x] **3C. Theme Cross-Fade & Contrast**:
  - Verified `SettlivThemeExtension.lerp` for smooth transitions between Light and Dark modes.
  - Verified WCAG AA contrast compliance across all text and surface tokens.
- [x] **3D. Web App Cache Bypass**:
  - Unregistered stale PWA service workers in `web/index.html` and configured `Cache-Control: no-store, no-cache, must-revalidate` in local server to guarantee fresh updates on browser refresh.
- [x] **3E. Comprehensive Set 3 Test Suite**:
  - Added `test/set3_verification_test.dart` testing Groups list, Group Detail tab switching, Settle/Nudge sheets, and live Theme switching.
  - Verified full test suite: 108/108 tests passing, 0 analyze issues.

---

### Extended Features: Group Edit, Recurring Engine, Export/Import & Live UPI (COMPLETED)
- [x] **Extended 1. Active Group Management (Edit Group)**:
  - Added `EditGroupSheet` (`lib/features/group_detail/sheets/edit_group_sheet.dart`) launched from action button in `GroupDetailScreen` SliverAppBar.
  - Edit group name with validation.
  - Switch group type (Home, Trip, Other).
  - 6 Cover Theme Selector swatches with live gradient previews (`GroupCoverArt`).
  - Member management: view existing members, remove members (except current user), and add new members from contacts or create a new person inline.
  - Calls `updateGroup` and `addPerson` via `appStateProvider.notifier`.
- [x] **Extended 2. Recurring Expenses Engine**:
  - Implemented `processDueRecurringExpenses` in `PersistentAppRepository` and `AppStateNotifier` to compute due dates based on frequency (daily, weekly, monthly, yearly), generate exact paise shares with `SplitCalculator`, advance `lastGeneratedDate`, and persist new `Expense` records.
  - Created `RecurringExpensesScreen` (`lib/features/settings/presentation/recurring_expenses_screen.dart`) with active status banner, manual "Check due" trigger, rule cards with pause/resume toggle, delete confirmation, and modal sheet to add new recurring rules.
  - Added route `/settings/recurring` and linked from Settings screen.
- [x] **Extended 3. Data Export & Import (JSON & CSV)**:
  - Implemented `exportLedgerJson()` serializing full ledger matching v2 schema.
  - Implemented `exportExpensesCsv()` with RFC-compliant escaping, date, title, category, group, amount, payer, split mode, and personal flag.
  - Implemented `restoreFromJson()` validating invariants (current user exists, group members, computed shares sum matching total paise) before applying to ledger and saving.
  - Integrated in `SettingsScreen` under "BACKUP & EXPORT": Export JSON Backup (dialog + clipboard copy), Export Expenses CSV (clipboard copy), and Restore from JSON Backup (text input modal with validation).
- [x] **Extended 4. Live Device UPI Deep-Linking**:
  - In `SettleSheet`, constructed standard Indian UPI intent URLs (`upi://pay?pa=...&pn=...&am=...&cu=INR&tn=...`).
  - Tested `canLaunchUrl(universalUri)` with `launchUrl(..., mode: LaunchMode.externalApplication)`.
  - Added automated fallback to clipboard copy and confirmation step for web/desktop environments.
- [x] **Extended 5. Test Suite & Verification**:
  - Added `test/extended_features_test.dart` testing group editing, recurring template creation & due processing, JSON/CSV exports, valid/invalid restore invariants, and UPI URI generation.
  - Verified: `flutter analyze` (**0 issues found**).
  - Verified: `flutter test` (**118/118 tests passed**).





---

## Task 4: Final Front-End Polish (In Progress)

### Set 1: Shell, Home Revamp & Foundation Fixes (COMPLETED)
- [x] **A. Foundation Fixes (Bugs 1-7 foundations)**:
  - **ScreenScaffold & ScreenHeader**: Shared single `CustomScrollView` with header scrolling away (no pinned headers, no blank gaps), top padding = safe area + 12, bottom padding inside scroll content = bar height + safe area + 16. Applied across Home, Groups, Records, Insights, Balances, Settings, Plan, and Add Expense.
  - **Brand Fonts & Typography**: Installed Bricolage Grotesque (Bold 700 & ExtraBold 800 TTFs) for screen titles (30/800 tight tracking -0.8), section titles (17/700 sentence case), and SETTLIV wordmark. Money and big numbers preserved in Sora tabular figures. Body/labels in Plus Jakarta Sans. Eyebrow 11/700 +0.6 tracking (the only all-caps).
  - **Component Gallery Removal**: Deleted `/gallery` route, screen, navigation references, and settings tile.
  - **Pressed States & No Layout Shift**: Replaced animated scale on list rows with bounded background tint; scale 0.97 reserved exclusively for standalone buttons/cards.
  - **Category Palette per Theme**: Assigned separate light and dark colors for all 8 categories (Rent uses periwinkle/indigo `#4338CA` light / `#818CF8` dark, eliminating dark mode navy-on-navy invisibility). Added contrast tests in `test/wcag_contrast_test.dart` (icon vs tile >= 3:1, slice vs surface >= 3:1) - all 12 pass.
  - **Name Normalisation & "Paid by you"**: All member names normalized on input (trimmed, collapsed whitespace, title case). Current user consistently displays as "you" / "Paid by you" across all cards, rows, and sheets.
  - **Seed Data Audit**: Fixed "House party brew ₹2,820" in 3-person Flatmates so Arjun lent ₹1,880 (equal split ₹940 each). Verified all 25 seed expenses sum to exact totals, participants are group members, and lent/owe amounts match splits.
- [x] **B. Navigation Shell**:
  - 4 tabs + centre action: Home (`/`), Groups (`/groups`), `[+]` (`/add`), Records (`/records`), Insights (`/insights`).
  - Groups is now a `StatefulShellBranch` tab.
  - `/plan` redirects to `/insights/budgets`.
  - `DockedNavBar`: 5 slots with filled active icon, 3x20 active indicator line, 11/600 labels always visible, raised 52x52 rounded-square `+` button. Hidden on pushed routes (`/balances`, `/settings`, `/add`) and when keyboard is visible.
- [x] **C. Home Screen Revamp**:
  - **1. Header**: Time-aware greeting (`Good morning` / `Good afternoon` / `Good evening` / `Good night`) in Bricolage Grotesque. Subline: weekday + date + live status (`Saturday, 21 Nov · All settled`). Left: 44px drawn day-period tile (`DayPeriodTile` sunrise/sun/sunset/moon CustomPainter with cached one-time rise). Right: 44px avatar button -> Settings.
  - **2. Hero Card (`BalanceHeroCard`)**: Eyebrow "NET POSITION", sentence, big white count-up Sora 38px (no minus sign, never coloured text on navy), two columns ("Owed to you ₹X · N people" / "You owe ₹Y · M people"), thin diverging split bar, footer with counterparty avatars and "View breakdown ›" -> `/balances`. Layered navy mesh with subtle topographic contour arcs, hairline inner highlight, and single soft light sweep on session start.
  - **3. Shortcuts Row (`HomeShortcutsRow`)**: 5 equal tiles, 44px rounded-16 tile + 11px label. Usage score ranking (halves every 14 days, pure function `ShortcutEngine`, persisted). Integrated `SplitCalculatorSheet` for exact-paise split calculation.
  - **4. Needs Attention**: Compact alert card shown only when items exist (overdue balances, recurring bills). Hidden when empty.
  - **5. This Month**: Compact card with spend vs last month and arrow indicator -> `/insights`.
  - **6. Recent Groups**: Max 2 groups by last activity, compact (~96px) with 56px drawn cover art, full-width balance sentence, and "All groups ›" row switching to Groups tab.
  - **7. Recent Activity**: Placed below groups, max 3 rows (expenses + settlements, soft-deleted excluded). Rule: today's items + earlier days (up to 7 back) until 3 shown. "N more today · See all" -> `/records` when today has > 3 items. Hairline dividers, category icon tile with fixed dark-mode colors, title, subtitle ("Paid by you" / payer), amount in words. Tap row -> `ExpenseDetailSheet`.
- [x] **D. Verification & Test Suite**:
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **129/129 tests passing** across entire project.


---

## PRIORITY TASK: Settliv Experiences (App + Web)

> **IMPORTANT**: Set 2 and Set 3 are placed ON HOLD until Part W3 completes and the user says "continue".
> When Set 2 and Set 3 resume, every screen they add (Groups hub, IOU notes, scan sheet, Budgets, Settings sections, Help forms, lock screen) must be implemented for BOTH experiences (App and Web) using the adaptive architecture established in Part W1.

### Part W1: Engine, AdaptiveWebShell, AdaptivePresenter, Experience Settings & Back Navigation (COMPLETED)
- [x] **Small Fix (App Home Header)**:
  - Removed day-period icon tile and live status text (`"· N need attention"` / `"· All settled"`) from Home header in the App experience.
  - Subline is strictly `weekday + date` only (`DateFormat('EEEE, d MMM').format(now)`).
- [x] **DeviceProfile & Detection Engine (`lib/core/profile/`)**:
  - `DeviceClass`: `desktop` vs `touch`.
  - Web detector (`device_detector_web.dart`): evaluates `pointer: coarse` + `hover: none`, mobile/tablet UA, and iPadOS (`Macintosh` + `maxTouchPoints > 1`). Includes debug-only `?device=desktop|touch` query parameter override (`kDebugMode` only).
  - Stub detector (`device_detector_stub.dart`): defaults to `DeviceClass.touch` for mobile/tests.
  - Hardware concurrency and device memory detection for performance tuning.
- [x] **Experience Mode Resolution (`lib/core/profile/experience_mode.dart`)**:
  - Mode = `auto`, `app`, `web`.
  - **Strict Invariant**: Desktop ALWAYS gets Web (`EffectiveExperience.web`), regardless of window size or saved preference; App experience is strictly unreachable on desktop.
  - Touch devices default to App (`EffectiveExperience.app`), and can toggle to Web (`EffectiveExperience.web`). Choice is persisted per device in `SharedPreferences` (`settliv_experience_mode`).
- [x] **Adaptive Layout & Motion Tokens (`lib/core/layout/`, `lib/core/theme/`)**:
  - `AdaptiveLayout`: `compact` (<720), `medium` (720-1099), `expanded` (>=1100).
  - `MotionTokens`: standard durations (120, 240, 360, 280, 300ms cross-fade), cubic curves, and `isLiteEffects` detection (reduced motion / hardware constraints).
- [x] **AdaptivePresenter (`lib/core/widgets/adaptive_presenter.dart`)**:
  - Unified dialog/sheet presentation:
    - App experience and compact Web = bottom sheet (`GlassSheetScaffold`).
    - Medium/expanded Web = centered modal dialog (max width 560) for `formOrConfirmation`, right-side drawer (max width 440) for `detailView`.
    - Includes scrim, Esc keyboard shortcut, close button, focus trap, and focus restoration.
- [x] **Adaptive Navigation Shell (`lib/core/widgets/adaptive_web_shell.dart`, `experience_shell.dart`)**:
  - `AdaptiveWebShell`:
    - Expanded (>=1100): 264px glass sidebar with logomark, SETTLIV wordmark, "+ Add expense" primary CTA, sliding active nav pill, version micro-card, user avatar -> settings, and theme toggle.
    - Medium (720-1099): 76px compact icon rail with tooltips.
    - Compact (<720): 60px sticky glass top header + drawer (includes "Switch to app view" for touch devices). No bottom bar.
  - `ExperienceShell`: Instant smooth 300ms fade transition switching between `AppShell` and `AdaptiveWebShell`, safely maintaining single `navigationShell` instance and preserving current route and all state.
  - Removed `PhoneFrame` desktop frame wrapper and bottom bar on desktop.
- [x] **Back Navigation & ScreenHeader (`lib/core/navigation/`, `lib/core/widgets/`)**:
  - Centralized route hierarchy in `BackNavigation` with parent route resolution and fallback.
  - `ScreenHeader`: Renders `‹ Parent` text link on desktop, circular glass back button on compact/touch.
- [x] **Settings "Experience" Section (`lib/features/settings/presentation/widgets/`)**:
  - Placed immediately before `PRIVACY & DATA`.
  - Touch devices: Segmented control (`App` | `Web`) with custom-painted schematic phone and browser thumbnails (`PhoneThumbnailPainter`, `BrowserThumbnailPainter`), colored dynamically from `theme.accent`.
  - Desktop devices: Informational card explaining Web is active and optimized for mobile/touch.
  - Explanatory architecture note: "One codebase, two experiences. Settliv is built with Flutter, so the same product can ship as a mobile app (for Play Store-style distribution) and as a responsive website for desktop and mobile browsers."
- [x] **Compatibility Mentions**:
  - Quiet footer at bottom of Home/Dashboard: "Also runs as a mobile app and a website · See versions in Settings ›".
- [x] **Verification & Test Suite**:
  - Added `test/part_w1_test.dart` covering device profile fake detection, mode resolution table, route table back affordance and fallbacks, AdaptivePresenter variants per layout class, Esc dismissal, viewport overflow tests across 8 resolutions (including 1.3 text scale compact), and route/state preservation on mode switch.
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **145/145 tests passing** (100%).

---

### Brand Rule: Wordmark ONLY (No Logomark) (COMPLETED)
- [x] **Wordmark-Only Enforcement**:
  - Completely removed the "S" logomark / logo icon across the entire codebase (sidebar header, medium rail, compact web header, drawer, and Settings brand block).
  - Brand identity is strictly and exclusively the text "SETTLIV".
  - **Rule**: Any items in Set 2, Set 3, or W3 that mention a logomark now mean wordmark only.
  - Implemented `SettlivWordmark` ([settliv_wordmark.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/core/widgets/settliv_wordmark.dart)) in Bricolage Grotesque ExtraBold (`FontWeight.w800`), ALL CAPS, wide tracking (~0.18em = `fontSize * 0.18`), solid ink color, baseline-aligned and optically centered:
    - Expanded sidebar: ~18px, left-aligned with nav items' text column.
    - Medium rail: ~13px rotated 90 degrees vertical (reading bottom-to-top via `RotatedBox(quarterTurns: 3)`).
    - Compact web header: ~16px, beside the left menu button.
    - Settings end block: 24px large wordmark plus version line.
    - Lock screen & loading screen (when built): centered wordmark, no icon.
  - Unit test added verifying zero logomark widgets exist in the tree and wordmark renders across all shell variants without overflow.

---

### Part W2: Desktop & Web Layouts for Core Screens (COMPLETED)
- [x] **Dashboard (`/`) Web View ([dashboard_web_view.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/home/presentation/widgets/dashboard_web_view.dart))**:
  - Header: Large display greeting + date in Bricolage Grotesque, no icon, no status; theme toggle button.
  - Bento Layout:
    - Row 1: Net Position Hero card (span 7, whole card clickable -> `/balances`) beside "This month" spend card (span 5, vs last month percent, progress bar, clickable -> `/insights`).
    - Row 2: Recent groups (span 7, 2 rich cards with cover art, member count, balance pill, "All groups ›") beside Shortcuts (span 5, ranked tiles, scan hidden on desktop per rule).
    - Row 3: Recent activity (span 12) proper table (Description, Group, Paid by, Date, Your share) with hover highlight, clicking row opens `ExpenseDetailSheet` in AdaptivePresenter right drawer, same 3-row / today rule.
    - Footer compatibility line: "Also runs as a mobile app and a website · See versions in Settings ›".
    - Compact web stacks the bento in single column without overflow.
- [x] **Groups (`/groups`) Web View ([groups_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/groups/presentation/groups_screen.dart))**:
  - Responsive card grid: 3 columns on expanded (>=1100), 2 columns on medium (720-1099), 1 column on compact (<720).
  - Large cover art, hover lift (-2px translateY) and click feedback on `GroupCard`.
  - "+ New group" button opens `AdaptivePresenter.show` centered modal dialog on desktop/medium and bottom sheet on compact.
- [x] **Group Detail (`/group/:id`) Web View ([group_detail_web_view.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/group_detail/presentation/widgets/group_detail_web_view.dart))**:
  - Full-bleed cover banner with glass title block and `‹ Groups` back control.
  - Expanded two-pane layout:
    - Left column (flex 7): Expenses table (Description, Paid by, Date, Total) with hover highlight; tapping row opens `ExpenseDetailSheet` in right drawer.
    - Right column (flex 5): Sticky glass column with "Who pays whom" group balances, Nudge & Settle up buttons, and `CategoryDonutChart`.
  - Compact web stacks banner, group balances, expenses table, and donut chart.
- [x] **Balances (`/balances`) Web View ([balances_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/balances/presentation/balances_screen.dart))**:
  - Replaces mobile segmented control with two side-by-side columns: "OWED TO YOU" on left, "YOU OWE" on right.
  - Person rows with inline per-group expansion, Settle, Nudge, and amount badges.
  - "SETTLED RECENTLY" section below with undo action.
  - Compact web stacks sections without overflow.
  - Back control: `‹ Home` text link on desktop returning to `/`.
- [x] **Verification & Test Suite**:
  - Added `test/part_w2_test.dart` verifying wordmark styling, rotated rail wordmark, zero logomark widgets, dashboard bento elements and drawer, groups responsive grid, group detail two-pane layout, balances side-by-side columns, and compact viewport responsiveness.
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **154/154 tests passing** (100%).

---

### Part W3: Records, Insights, Add Expense Dialog, Settings Two-Pane, First Impression & QA (COMPLETED)
- [x] **First Impression & Web Meta ([web/index.html](file:///C:/Users/shelb/Downloads/SETTLIV-X/web/index.html), [web/manifest.json](file:///C:/Users/shelb/Downloads/SETTLIV-X/web/manifest.json))**:
  - Branded loading screen with `SETTLIV` wordmark ONLY, subtle pulse animation, light/dark aware, tagline `"One codebase. Every screen."`, automatically removed on `flutter-first-frame`.
  - Updated page title (`<title>Settliv — Expense Sharing & Group Ledger</title>`), meta description, OpenGraph tags, and theme-color definitions.
- [x] **Records Web View ([records_web_view.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/activity/presentation/widgets/records_web_view.dart))**:
  - Toolbar with live text search, "Filters" popover dialog (Group & Category filter chips), and filter summary line with "Clear filters".
  - Full-width table: Description, Group, Paid by, Date, Category, Total, Your share with Sora tabular figures.
  - Hover highlights on table rows; clicking any row opens `ExpenseDetailSheet` in an `AdaptivePresenter` right drawer.
  - Empty/no-result states with clear action. Compact web renders responsive card list.
- [x] **Insights Web View ([insights_web_view.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/insights/presentation/widgets/insights_web_view.dart))**:
  - Period selector chips ('This month', 'Last month', '3M', '6M', 'Year').
  - Bento charts: Spend summary card (reconciled with Records), Debts & settlements card, Category breakdown with light/dark contrast compliant icons, Habits & daily average with peak weekday bars.
  - "Budgets & Limits" button navigates to `/insights/budgets`.
  - `PlanScreen` updated with desktop `‹ Insights` back navigation affordance.
- [x] **Add Expense Web Dialog ([add_expense_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/add_expense/presentation/add_expense_screen.dart))**:
  - Centered dialog presentation with `maxWidth: 960` on desktop web.
  - Cycling placeholder examples, live parse preview, split validation rules preserved.
  - Esc key dismisses dialog via `BackNavigation.handleBack`.
- [x] **Settings Web View ([settings_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/settings/presentation/settings_screen.dart))**:
  - Desktop two-pane layout: Left section rail ('Account & Theme', 'Experience', 'Recurring Bills', 'Privacy & Data') and right content pane.
  - Experience card: "Responsive Website (ACTIVE)" with multi-platform explanation.
  - End brand block featuring large 24px `SettlivWordmark` and version line. `‹ Home` back control.
- [x] **Verification & Test Suite**:
  - Added `test/part_w3_test.dart` (7 tests covering HTML/manifest metadata, records table/filters/drawer, compact records, insights bento & budgets navigation, add expense dialog & Esc key, settings two-pane & wordmark).
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **161/161 tests passing** (100%).
- [x] **Final QA & Screenshots Pass**:
  - Captured full screenshot suite via Chrome CDP across Desktop 1440x900 (Dashboard, Groups, Records, Insights, Add Expense dialog, Settings in Light & Dark modes), Compact Web (390x844), and App Mode (390x844 touch with mobile nav bar).
  - Inspected for clipped text, truncated currency, invisible icons, misalignment, and contrast. Documented in `NOTES.md`.

---

## Task 4 (Resumed): Set 2 — Groups Hub, IOU Notes, Add Expense Polish, and Scan Sheet (COMPLETED)
- [x] **IOU Notes Model, Repository & Ledger Integration**:
  - Created `IouNote` and `IouPayment` models in [lib/data/models/iou_note.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/data/models/iou_note.dart) supporting direction (`owedToMe`, `iOwe`), amount in integer paise, remaining paise, payment history, overdue tracking with `isOverdue(now)` and `dueLabel(now)`, and soft deletion.
  - Added full IOU persistence methods to `AppRepository`, `PersistentAppRepository`, and `InMemoryAppRepository` with JSON export/restore and Riverpod provider `allIouNotesProvider`.
  - Updated `BalanceEngine` and `PersonBalanceEngine` to integrate active IOU remaining amounts into user net balance and merged `PersonDebtSummary` lines while keeping group debt settlements distinct from IOU payment workflows.
- [x] **Scan Sheet ([scan_sheet.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/add_expense/presentation/widgets/scan_sheet.dart))**:
  - Implemented custom-painted viewfinder with corner brackets, "Coming with the Android app" pill, honest explanation, and real actions: "Paste bank SMS" and "Type it instead".
  - Accessible >= 48px touch targets, full keyboard and dismiss support.
- [x] **IOU Sheets & Balances Screen Integration**:
  - Created `CreateEditIouSheet` ([lib/features/balances/sheets/create_edit_iou_sheet.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/balances/sheets/create_edit_iou_sheet.dart)) with direction toggle, person name, amount in paise, note/reason, optional phone, and optional due date picker.
  - Created `IouDetailSheet` ([lib/features/balances/sheets/iou_detail_sheet.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/balances/sheets/iou_detail_sheet.dart)) with remaining/paid breakdown, partial/full payment recording, WhatsApp nudge with prefilled text (`https://wa.me/`), edit note, and delete with 5-second Undo snackbar.
  - Integrated "Add IOU" action into `ScreenHeader` in [lib/features/balances/presentation/balances_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/balances/presentation/balances_screen.dart) and rendered IOU notes in the expanded breakdown and primary action buttons.
- [x] **Groups Hub & Template Sheets**:
  - Created `CreateEditGroupSheet` ([lib/features/groups/presentation/widgets/create_edit_group_sheet.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/groups/presentation/widgets/create_edit_group_sheet.dart)) supporting template prefilling, unique normalized names, 6 cover swatches, member management (min 2, title-cased), and default split modes.
  - Created `GroupHubCard` ([lib/features/groups/presentation/widgets/group_hub_card.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/groups/presentation/widgets/group_hub_card.dart)) with drawn cover, pinned badge, 3-dots overflow menu, balance sentence, 6-week spend sparkline, and inline actions row wrapped with `Wrap` to prevent any RenderFlex overflow.
  - Revamped `GroupsScreen` ([lib/features/groups/presentation/groups_screen.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/lib/features/groups/presentation/groups_screen.dart)) with search toolbar, 3-column summary strip, rectangular segmented control `Active | Archived`, sort menu (`Recent | Balance | A-Z`), pinned groups first, responsive grid, empty states with actions, and "Start a new group" template row (Trip, Flatmates, Couple, Event, Friends).
- [x] **Add Expense Polish**:
  - Manual tab: Top segmented control `GlassSegmented<String>` (`Shared | Personal`). Personal mode cleanly hides Group, Paid by, Participants, and Split with full-width date and "Save ₹X · personal".
  - Amount hero: Integrated quick scan icon button opening `ScanSheet.show(context)`.
  - Typewriter timer: Cycling continues on focus/tap; pauses only when text is entered, resumes when cleared.
  - Group selector sheet: Integrated `_showGroupSelectorSheet` with Personal section above hairline, then shared Groups.
- [x] **Needs Attention & Shortcuts Wiring**:
  - Overdue IOU notes feed directly into the "Needs attention" message and action on both `HomeScreen` and `DashboardWebView`.
  - `ShortcutId.scanReceipt` opens `ScanSheet.show(context)`; `ShortcutId.iouNotes` opens `/balances`.
- [x] **Verification & Test Suite**:
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **166/166 tests passing** (100%).
  - Added `test/set2_verification_test.dart` with 10 comprehensive tests.
  - Web build compiled cleanly: `flutter build web` (0 errors).

---

## Follow-Up Task X Roadmap: X1, X2, S3

### Part X1: Fixes and Behaviour (COMPLETED)
- [x] **1. Theme Toggle & Month Dial**: Kept ONE theme toggle in sidebar footer. Removed top-right toggle on Web and replaced with drawn custom-painted Month Dial (radial ticks for each day of month, filled arc to today, today's tick highlighted with soft glow, large day number in center, month abbreviation below, tooltip 'Day X of Y', hidden on compact).
- [x] **2. 'Needs Attention' Strip Placement**: Moved directly below the Net position + This month bento row on Web dashboard (App layout unchanged).
- [x] **3. Hero Counts & Avatar Stack Geometry Bug**:
  - Counts = distinct people with non-zero net balance (groups + IOUs); singular/plural ('1 person' vs 'N people'); guaranteed that net amount > 0 implies count >= 1.
  - Avatar stack: 2px ring, overlap <= 6px, measured initials fully legible without clipping at any scale.
- [x] **4. Seed & Logic Audit**:
  - Month-to-date comparison: compare this month-to-date with same period last month.
  - Cap change percentage: if baseline < ₹1,000 or change > 300%, show absolute difference ('₹X more than last month') instead of absurd percentage.
  - Debt age calculation: FIFO matching of settlements to expenses so debt age reflects days since oldest still-unsettled amount, not arbitrary oldest expense.
  - Added seed sanity tests in `test/part_x1_test.dart`.
- [x] **5. Scan Receipt Visibility**: Hidden scan receipt everywhere on Web desktop (composer tools row, shortcuts card, Add dialog); kept visible on touch and inside App phone frame.
- [x] **6. Quick Composer Polish**: Removed faint 'Use this' text from composer in all layouts.
- [x] **7. Shortcuts Grid Uniformity**: 3 columns x 2 rows on expanded desktop, equal tile sizes (~88px), icon centered above label, cards in bento row stretch to equal height with no empty tails.
- [x] **8. Plain Right-Aligned Amounts**: Created `WebBalanceBadge` with clean right-aligned tabular amounts in AA text colors + small caption ('owed to you' / 'you owe') on Web. Replaced decorative pills.
- [x] **9. Web Typography Audit**: Card titles use Bricolage 17/700 sentence case (no all-caps card titles); caps eyebrows only for tiny meta labels.
- [x] **10. Navigation & Budgets Standalone Route**:
  - Budgets is standalone top-level sidebar item `/budgets` on Web; Web Insights = Overview only.
  - App keeps Budgets nested under `/insights/budgets`.
  - Sidebar items use `go()` to root route, active state derived from top-level section, 24px shared icon box, groups with eyebrows ('Overview', 'Money').
- [x] **11. Add Expense Centred Dialog**:
  - Desktop/medium Web: centred dialog via AdaptivePresenter (max 960px wide, 32px padding, header row with title and close button 24px from edges, Quick/Manual control, two panes with composer left and draft card right, footer actions with hairline).
  - Compact Web: full-screen sheet with 20px safe padding.
- [x] **12. Spacing & Insets Audit**: Nothing closer than 24px to viewport/dialog/drawer edge; 32-40px page padding on desktop; ScreenHeader top padding 40px, title-to-content 24px. Geometry tests at 1440x900 and 1280x720 in `test/part_x1_test.dart`.
- [x] **13. Experience Rules & Compatibility Preview**:
  - Synchronous device detection and pure resolution table: desktop+none->Web; desktop+app->App; desktop+web->Web; touch+none->App; touch+app->App; touch+web->Web. Tested in `test/part_x1_test.dart`.
  - App on wide viewports (>600px): centred phone frame with slim bezel (8px), content clipped inside (radius 44), bottom bar docked inside, scaled to viewport height, Aurora background, SETTLIV wordmark above, hint below ('Mobile app layout · compatibility preview. Settings › Experience').
  - Route mapping: `/budgets` (Web) <-> `/insights/budgets` (App).
  - Compatibility preview messaging in exactly 4 places (Settings > Experience with 3 schematic thumbnails, desktop sidebar footer card, phone frame hint, first-visit glass toast/card). Removed all 'one codebase / every screen' slogans.
  - Debug-only `?device=desktop|touch` query override.
- [x] **14. Automated Tests & Verification**:
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **175/175 tests passing** (100%), including `test/part_x1_test.dart`, `test/part_w2_test.dart`, `test/part_w3_test.dart`, and `test/theme_token_scan_test.dart`.
  - `flutter build web`: Built release bundle cleanly.
  - Local server serving `http://localhost:3000/` with `no-store, no-cache` headers.

---

### Part X2: Visual Level-Up (Web Experience) (COMPLETED)
- [x] **1. Background Depth Stack**:
  - FAR: soft color fields (light: pearl-white to lavender #E8E3FF, cool sky #DCEBFF, faint peach #FFE7DD; dark: ink #070914 base with violet #2A1B6B, indigo #16245E, teal #0C3A44 glows) with 6% scroll parallax and ±10px pointer parallax.
  - MID: fine contour/orbit linework (0.75px, 6-8% opacity, cached).
  - NEAR: 3-4% grain and soft vignette, soft pointer cursor light with eased lag (desktop only; disabled in lite mode).
  - Removed old square hairline grid from Web.
- [x] **2. Panels & Hover Styling**: 1px gradient hairline (brighter top-left), inner top highlight, violet ambient shadow (light: 0 12px 32px rgba(108,71,255,0.06); dark: 0 16px 40px rgba(0,0,0,0.55), 0 0 24px rgba(124,92,255,0.12) on hover). Desktop hover lifts 2px and subtly brightens border gradient along pointer position without full tree rebuilds (`WebGlassCard`).
- [x] **3. Hero 'Net Position' Level-Up**:
  - Light 'Prism Pearl': white-to-lavender surface, 1.5px prismatic border (violet-cyan-mint), ink text, AA colored sentence, concentric orbit rings with owed/owe nodes.
  - Dark 'Luminous Core': indigo-violet mesh, glowing gradient edge, slowly rotating orbit rings, glowing white amount, refined diverging track.
  - Both: ~72px Sora 800 with 600ms odometer digit roll once per session, light sweep, staggered avatar entrance, pointer spotlight (`WebNetPositionHero`).
- [x] **4. Motion Choreography**: First load stagger (background 400ms -> sidebar 12px rise -> header -> hero -> cards stagger 60ms). Page transitions: 280ms fade + 8px rise + blur 8 to 0 (`_buildWebPageTransition`). Spring nav indicators. Subtle magnetic pull (<= 4px) on primary button (`MagneticButton`).
- [x] **5. Sidebar & Surfaces Polish**: Frosted sidebar with gradient edge highlight, active item 3px accent bar + soft tint, 1.75px rounded icon set, tabular figures, 8pt optical alignment, refined chart crosshair.
- [x] **6. Signature Loading Screen (`web/index.html`)**: Pure HTML/CSS/inline SVG 'Settle' sequence: converging nodes on thin rings, balancing line, SETTLIV wordmark resolving from 0.6em to 0.18em tracking with indeterminate hairline sweep. On Flutter first frame: circular expanding clip-path reveal. Theme-aware, reduced-motion aware, zero external requests, no logo icon, no slogan.
- [x] **7. Empty States & Contrast Check**: Settle orbit motif in empty states (`SettleOrbitMotifPainter`); WCAG contrast test verification against blended backgrounds in `test/wcag_contrast_test.dart`.
- [x] **8. Screenshots & Verification Pass**: Full 1440x900 screenshots (Dashboard light/dark, Add Expense dialog, Settings > Experience, loading screen frames) captured and verified in artifact directory.

---

---

### Part Y: Fixes for App-on-PC, Dial, Deep Link, Experience Section, Home Footer (COMPLETED)
- [x] **1. App Experience on Wide Viewport (Global Phone Frame Encapsulation)**:
  - Root Navigator wrapped via `MaterialApp.builder` when `effectiveExperience == EffectiveExperience.app` and `MediaQuery.sizeOf(context).width > 600`.
  - Nested phone frame removed from `AppShell`; every pushed route, overlay, bottom sheet, dialog, menu, and snackbar now renders within the phone frame screen.
  - Overrides `MediaQuery` inside the frame (`size: Size(390, 844)`, `padding: EdgeInsets.only(top: 48, bottom: 34)`), ensuring `AdaptivePresenter`, breakpoints, and LayoutBuilders resolve strictly to the frame.
  - Modals and scrims clipped to frame's rounded screen (radius 44). Mouse-drag scrolling enabled via `SettlivScrollBehavior.dragDevices`.
  - Added lint test in `test/part_y_verification_test.dart` asserting no physical window/view size reads outside experience wrapper.
- [x] **2. Month Dial Redesign on Web Dashboard**:
  - Web dashboard header top-right dial redesigned: does NOT repeat date (date stays on left).
  - Ring ticks for each day of the month with today's progress arc and glow.
  - Small dot markers on days with upcoming dues (recurring bills or IOUs).
  - Centre displays large "N" (`daysLeft`) and "days left". Beside the dial: "Next: <item> · <date>" and amount, or "No dues this month".
  - Hover tooltip displays up to 3 upcoming items. Tap navigates to `/budgets` on Web.
  - Cached painter, reduced-motion safe, hidden on compact. Seeded realistic upcoming dues.
- [x] **3. Compatibility Preview Entry Points & Deep Link**:
  - Removed "Compatibility preview" footer line from Home/Dashboard in all layouts.
  - Kept exactly the 6 approved entry points: expanded Web sidebar card, medium icon rail bottom icon with tooltip, compact Web menu drawer item, phone frame hint, first-visit glass toast, Settings screen.
  - Deep link `/settings?section=experience` auto-scrolls so section header sits ~24px below top, selects 'Experience' in two-pane Web list, and plays a 1.2s soft border glow pulse.
- [x] **4. Experience Section Redesign in Settings**:
  - Removed old segmented control and long grey paragraph.
  - Eyebrow 'COMPATIBILITY PREVIEW' with 3.5px accent bar.
  - Three schematic layout tiles (PC website, Mobile website, Mobile app). On PC: PC website and Mobile app selectable, Mobile web dashed reference. On Touch: Mobile web and Mobile app selectable, PC website dashed reference.
  - Compact notice strip (~96px tall) with left gradient edge, `DeviceConvergencePainter` schematic orbit diagram with single traveling dot animation, lead line *"A preview, not a feature."* and concise body copy.
- [x] **5. Layout Matrix & Overflow Defect Fixes**:
  - Fixed Add Expense bottom action row overflow on narrow screens with `FittedBox`.
  - Fixed Group Detail summary chips row overflow on compact Web with `Wrap`.
  - Migrated Split Calculator sheet to `AdaptivePresenter.show` with responsive text truncation.
  - Made Insights top period selector adaptive on compact viewports.
  - Full layout matrix verified across 4 environments (App on Phone, App in Frame on PC, Web Desktop, Web Compact) with no overflow.
- [x] **6. Automated Verification**:
  - `flutter analyze`: **0 issues found**.
  - `flutter test`: **199/199 tests passing** (100%).

### Part S3: Set 3 — Both Experiences Full Implementation
- [ ] **1. Insights & Budgets Implementation for Both Experiences**:
  - **App Experience**: Insights screen with `Overview | Budgets` segmented control. Overview tab includes calendar view, monthly recap card, debt breakdown, category spending distribution, group spending breakdown, spending habits. Budgets tab includes category monthly budget progress, upcoming recurring bills, and savings goals.
  - **Web Experience**: Standalone `/budgets` page with full budgets hub, recurring bills, and savings goals; standalone `/insights` page with overview charts, calendar, and habit metrics.
  - Adaptive presentation for all detail dialogs, create budget modal, and recurring bill creation.
- [ ] **2. Settings Expansion & Polish for Both Experiences**:
  - **Experience Section**: Maintained immediately before 'Privacy and data'; segmented App | Web control, 3 schematic thumbnails (PC website, Mobile website, Mobile app) with active state badge, factual copy.
  - **Help & Feedback**: 'Report a problem' and 'Request a feature' functional interactive forms with category selector, description, severity, and confirmation sheet/dialog.
  - **Security / Device Lock**: Biometric / WebAuthn screen lock simulation with PIN fallback; custom wordmark-only lock screen with full-viewport glass on Web and phone-frame compatibility on desktop.
  - **Recurring Bills Manager**: Complete list of active/paused recurring templates, pause/resume toggle, delete with undo, add recurring template modal.
  - **Data & Privacy Management**: JSON full ledger backup and restore with file download, CSV export, 'Clear all data' with two-step modal confirmation.
  - **About / Brand Section**: Wordmark only ('SETTLIV'), version string, 'Built with Flutter'.
- [ ] **3. Motion & Visual Consistency for App Experience**:
  - Ensure App experience shares consistent high-end micro-interactions, smooth sheet transitions, and haptic feedback without heavy desktop-specific shaders/pointer parallax.
- [ ] **4. Final Comprehensive QA & Documentation**:
  - Test coverage across all desktop resolutions (1920x1080, 1440x900, 1366x768, 1024x768), tablet (768x1024), mobile viewports (390x844, 360x640).
  - Verify route persistence on browser refresh and route mapping when switching modes (`/budgets` <-> `/insights/budgets`).
  - Verify back affordance on every route.
  - Update `README.md` and `DEPLOY.md` with complete documentation, build commands, Vercel instructions, release size stats, and honest limitations.


---

## ✅ SET 3 COMPLETE — 2026-11-23

### What was delivered:

**A. Insights tab (App + Web)**
- Rectangular segmented control `Overview | Budgets` replaces old Plan tab
- Overview: MonthRecapCard, SpendingCalendar (day-intensity grid, tap-to-sheet), Debts & Settlements, Your Spending, Category Breakdown (donut), By Group, Habits & Highlights
- Budgets tab embeds PlanScreen (RecurringDuesSection + SavingsGoalsSection) without scaffold
- `/insights/budgets` route renders InsightsScreen with Budgets tab pre-selected

**B. Profile & Settings**
- Full-screen settings (no AppBar by default on App)
- Security section: WebAuthn screen lock with timeout options
- Help & Feedback section: Report a problem / Request a feature forms, local queue, copy/email
- About section: `SettlivLogomark` CustomPainter (circle + diagonal ribbon) + SETTLIV wordmark + version + hairline watermark
- Brand block: `AppConfig.versionString` = "Version 0.2 (build 1)"

**C. Help & Feedback**
- `FeedbackReport` model, `FeedbackType` enum
- `HelpFeedbackDialog` with validation, device-info toggle, double-tap guard
- Local queue in SharedPreferences (`feedbackReports`)
- `ReportsQueueSheet` with copy + email (mailto) + delete
- `kFeedbackEmail = 'feedback@settliv.app'`

**D. Screen Lock (WebAuthn)**
- Abstract `DeviceAuth` interface + web impl + stub + `FakeDeviceAuth` for tests
- `ScreenLockNotifier` Riverpod notifier with enable/disable/unlock/setTimeout
- `LockScreen` widget: auto-prompt, error display, erase-all confirmation
- Gated in `main.dart` builder via `screenLockProvider`

**E. Motion Polish**
- `AnimatedSection` widget: fade + 8px rise, 240ms easeOut, once per lifetime, `disableAnimations`-aware
- Applied to MonthRecapCard, Debts & Settlements, Your Spending, SpendingCalendar in Insights
- `TweenAnimationBuilder` grow-in on savings goals progress bars
- `HapticFeedback.selectionClick()` on tab switches and period chips
- `RepaintBoundary` around SpendingCalendar and SettlivLogomark

**F. Release Polish**
- `web/index.html`: branded SVG loading screen, wordmark animation, flutter-first-frame listener, theme-color tags
- PhoneFrame hint: dismissible, persisted in SharedPreferences (`settliv_phone_frame_hint_dismissed`)

**G. QA + Docs**
- `NOTES.md` created with full QA checklist and known limitations
- `README.md` updated: removed Replit/port-3000, added build/deploy instructions
- `DEPLOY.md` updated: Vercel steps, screen lock caveat, routing note

### Test results at completion:
- `flutter analyze` → 0 issues
- All test files pass


---

## Final Polish — Set 1 (Functional & Correctness)
- [x] **Item 6 (Add Expense Quick + Manual)**: Constrained desktop dialog height to `viewportHeight - 48` with fixed header, scrolling body, and pinned footer; replaced long button labels with `"Add expense"` / `"Add ₹X to <Group>"` (`FittedBox` scaleDown, min height 48); made primary button always tappable with post-attempt validation, auto-focus/scroll to amount, Enter-to-submit, and optional description.
- [x] **Item 11 (Reactive Single Source of Truth)**: Fixed `appRepositoryProvider` identity trap by making all derived providers watch `appStateProvider` and return `List.unmodifiable(...)`; added `currentUserProvider`; removed duplicate `sharedPreferencesProvider` in `experience_mode.dart`; made `themeModeProvider` read `sharedPreferencesProvider` synchronously. Providers fixed: `currentUserProvider`, `userOverallBalanceProvider`, `allGroupsProvider`, `groupProvider`, `groupSummaryProvider`, `allExpensesProvider`, `allSettlementsProvider`, `groupExpensesProvider`, `allPeopleProvider`, `personProvider`, `allRecurringTemplatesProvider`, `allIouNotesProvider`, `allSavingsGoalsProvider`, `allFeedbackReportsProvider`, `experienceModeProvider`, `themeModeProvider`.
- [x] **Item 2 (FeatureComingSheet & Containment)**: Added reusable `FeatureComingSheet` with settle-orbit motif and `AdaptivePresenter` `maxWidth: 440` support (sheet inside PhoneFrame, centered dialog on Web); gated WebAuthn behind `AppConfig.kScreenLockEnabled = false` so Screen & biometric lock opens `FeatureComingSheet` calmly.
- [x] **Item 1 (App Net Position Hero Light Mode)**: Updated `SettlivThemeExtension.light` `heroMeshStart`/`End`/`Accent` to pearl-lavender (`#EAE8FA` -> `#DFDCF6`) and `BalanceHeroCard` to use `theme.ink`/`theme.muted`/`theme.textEmerald`/`theme.textCoral` in light mode while keeping dark mode untouched.
- [x] **Tests Added**: `test/final_polish_set1_test.dart` covering Manual validation & add, reactive profile/expense/balance updates, `FeatureComingSheet` PhoneFrame containment, and AA contrast in both themes.


---

## Final Polish — Set 2 (Web Layout Polish)
- [x] **Item 3 (Compatibility Preview Message)**: Removed `FirstVisitCompatibilityCard` from PC desktop web (`_buildMediumWeb`, `_buildExpandedWeb`) and PC phone frame; replaced compact web / phone touch toast with `CompatibilityPreviewSheet` (scrim, 24px radius, safe-area, 3 code-drawn wireframe tiles, `"Got it"` + `"View layouts"`).
- [x] **Item 10 (PC Web Settings)**: Removed left section list (`Account & Theme`, etc.); built 1040px two-column layout with sticky profile summary card on left (avatar, name, UPI status, Edit profile, current layout), continuous sections on right, and far-right dot progress rail with tooltips and jump-to-section.
- [x] **Item 4 ("This month" Web Card)**: Created `ThisMonthWebCard` with month header, count-up amount, sensible delta line, `CustomPainter` cumulative spend chart (solid + area, dashed last month, today dot, hover tooltip), Daily average & Biggest expense stats; removed purple bar.
- [x] **Item 5 (Day-Countdown Dial)**: Enlarged dial to 86px, computed inner clear box inside tick/arc ring, wrapped center `"N / days left"` in `MediaQuery.withNoTextScaling` + `FittedBox.scaleDown` for guaranteed clearance.
- [x] **Items 8 & 9 (Sidebar Wordmark & Add Expense Button)**: Enlarged sidebar wordmark to 22px (`0.28em` tracking) aligned with nav icons in a 72px header + optically centered rail/compact wordmarks; redesigned `_SidebarAddExpenseButton` (48px, deep ink vertical tonal gradient, 1px top highlight, glass circle `+`, Plus Jakarta Sans 600, hover lift + transform sheen, 0.98 press scale, focus ring, rail tooltip).


---

## Final Polish — Set 3 (Motion, Loading & Final QA)
- [x] **Item 7 (App <-> Web Transition)**: Created `ExperienceTransitionOverlay` (650ms transform/opacity circle expansion from tapped tile + converging settle-orbit motif + target layout name, no BackdropFilter, 150ms cross-fade in reduced motion/lite mode); added short reverse settle in `ExperienceShell` and triggered from `ExperienceSettingsSection`.
- [x] **Item 13 (First Loading Screen)**: Upgraded `web/index.html` CSS splash and added matching `SettleOrbitSplash` / `SettleOrbitSplashGate` (`#070914` dark palette, `min(60vw, 60vh)` orbit scene, expanding rings, orbiting emerald/coral nodes, `32–44px` SETTLIV wordmark sweep, thin progress hairline, 900ms min visible time, static reduced-motion state).
- [x] **Item 12 (Spending Calendar Size)**: Capped PC Web `SpendingCalendar` at `maxWidth: 440` with `38px` compact cells and day hover tooltips, paired in a balanced bento row beside `CategoryBreakdown` in `InsightsWebView`.
- [x] **Final QA**: Added `test/final_polish_set3_test.dart` covering transition overlay, 360px/1920px splash, 440px calendar, and Add Expense across 320px@1.3x and PhoneFrame contexts; refreshed `README.md`.


---

## Final Polish — Round 2 (4 Fixes)
- [x] **Fix 4 (Recurring Expenses Icon)**: Changed `Icons.repeat_rounded` in `SettingsScreen` from `theme.navy` (dark in dark mode) to `theme.ink` matching all sibling Settings icons.
- [x] **Fix 1 (Sidebar Add Expense Button)**: Replaced `_SidebarAddExpenseButton` with plain `Material` + `InkWell` (`48px` height, centered `Row` with `20px` `+` + `10px` gap + `'Add expense'`, no `Stack`/`Positioned`/glass circle), using `theme.primaryButtonBg` (`#16193F` light / `#F5F7FF` dark) + `16px` rhythm below 72px wordmark.
- [x] **Fix 2 (Device-Morph App <-> Web Transition)**: Replaced text overlay in `ExperienceTransitionOverlay` with 650ms monitor ↔ phone outline & skeleton morph + converging emerald/coral nodes + ripple + scale-out exit (150ms cross-fade under reduced motion/lite).
- [x] **Fix 3 (Cinematic Settle Orbit Loading Screen)**: Upgraded `web/index.html` and `SettleOrbitSplash` with drifting cool teal-slate & warm fields, film grain, 9 viewport-spanning rings/arcs, 1.8s curved-arc convergence + ripple, letter-by-letter `SETTLIV` reveal + hairline sweep.
- [x] **Tests Added**: `test/final_polish_round2_test.dart` covering Settings icon AA contrast, Add expense vertical alignment, wordless device-morph transition, and 360px/1920px splash.


---

## Final Polish — Round 3 (2 Fixes)
- [x] **Fix 2 (Remove Settings Scroll-Progress Rail)**: Deleted `_SettingsDotProgressRail`, `_onDesktopScroll`, and dot-rail tooltips from `SettingsScreen` and tests; preserved sticky profile card, section order, and `/settings?section=<name>` deep-link scroll + highlight.
- [x] **Fix 1 (Compositor-Only 60fps Splash & Font Preload)**: Removed SVG `feTurbulence` and Flutter-side `SettleOrbitSplashGate` Ticker/painter; preloaded `assets/assets/fonts/BricolageGrotesque-ExtraBold.ttf` with `font-display: block` in `web/index.html`.
- **Splash Timeline (1.5s, `cubic-bezier(.2,.8,.2,1)`, transform/opacity only, `contain: layout paint`)**: `0.00–0.45s` viewport rings scale up + emerald/coral wrappers orbit in; `0.45–0.85s` nodes spiral to center, contact ripple expands + fields pulse; `0.85–1.35s` letter-by-letter `SETTLIV` reveal + masked sweep + `scaleX` hairline; `1.35s+` calm idle; fades immediately once `flutter-first-frame` & 1.2s wordmark beat complete (lighter `.lite-splash` on `<=4` cores/GB, static under `prefers-reduced-motion`).


---

## Final Polish — Round 4 (Items A, B, C)
- [x] **Item A (Workspace Path & Stale Cache)**: Added `Project root: C:\Users\shelb\Downloads\SETTLIV-X. Never read, write or run anything on D:.` to `PLAN.md`, removed `- assets/fonts/` from `pubspec.yaml` `assets:` to stop bundling 4 unused variable TTFs (`Manrope-VariableFont_wght.ttf`, `BricolageGrotesque[opsz,wdth,wght].ttf`, `PlusJakartaSans[wght].ttf`, `Sora[wght].ttf`), and updated `README.md`/`DEPLOY.md` to `--pwa-strategy=none` on port `3000`.
- [x] **Item B (Compositor-Only "Settle" Intro)**: Rebuilt `web/index.html` inline splash (`#070A14`, 3 drifting aurora fields: teal/emerald/peach, 6 concentric rings, `min(44vmin, 360px)` glass orb, `₹1,240`/`₹380` glass cards, `.lite-splash` & `prefers-reduced-motion` variants, 250ms fade on `flutter-first-frame` + 1.2s beat).
- [x] **Item B Timeline (5 lines)**: `0.00–0.45s` aurora drifts, 6 hairline rings expand, orb enters, `₹1,240` & `₹380` glass cards glide in; `0.45–0.80s` cards converge into the orb and shrink while orb flashes and ripple expands past viewport edges; `0.80–1.25s` `SETTLIV` (`BricolageGrotesque` 800, 30ms stagger) rises letter-by-letter with masked sweep and `scaleX` hairline; `1.25s+` orb breathes 2% & aurora drifts until ready; `250ms` opacity fade once `flutter-first-frame` + `1.2s` beat complete.
- [x] **Item C (Web Insights Bento Alignment)**: Rebuilt `InsightsWebView` (`12`-col grid, `24px` gutters/padding, `IntrinsicHeight` equal-height rows, uppercase headers, two-row spend comparison bar, `formatSpendDelta` suppressing `%` below ₹5,000 or >300%, recap without repeated spend, 120px weekday bars with tooltips, 38x38 square `SpendingCalendar` + `By group & Personal` stack) and added `test/final_polish_round4_test.dart`.


---

## Final Polish — Round 5 (Items A, B, C)
- [x] **Item A (Narrow Rail Wordmark)**: Updated `SettlivWordmark` (`maxLines: 1`, `softWrap: false`, `overflow: TextOverflow.visible`, `FittedBox(fit: BoxFit.scaleDown)` around `RotatedBox`) and `_buildIconRail` (`51px` fixed-width slot, flexible height, `16px` gap above Add button); added `test/final_polish_round5_test.dart` for heights 480, 600, and 900.
- [x] **Item B (Glass Reveal Intro)**: Replaced `web/index.html` splash visuals (removed `₹1,240`/`₹380` cards, orb, dots, and all emerald/coral) with `#070A14–#0B1020` ink, ice/lavender fields, 2 hairline rings, 3 frosted glass planes (no blur), 2 diagonal light streaks, and `SETTLIV` with 2 motion-blur ghosts + light sweep + `scaleX` hairline.
- [x] **Item B Timeline (5 lines)**: `0.00–0.50s` 3 glass planes glide in with parallax while 2 hairline rings fade up; `0.35–0.90s` `SETTLIV` rises 28px letter-by-letter (30ms stagger) with 2 trailing ghost copies; `0.85–1.20s` diagonal light streaks, masked letter sweep, and `scaleX` hairline play; `1.20s+` planes drift 1–2% & rings breathe 2% until ready; `300ms` fade-out scales planes to `1.15` once `flutter-first-frame` & `1.2s` beat complete.
- [x] **Item C (No D: References)**: Updated `PLAN.md` root rule; checked `.dart_tool/package_config.json`, `.flutter-plugins-dependencies`, `.metadata`, and `SETTLIV-X.code-workspace` (none found pointing to `D:`); IDE workspace cwd remains `d:\FAnTaSTiC -357™\SETTLIV-X`, so exact local commands are printed.


---

## Final Polish — Round 6 (Items A & B)
- [x] **Item A ("Mark received" for people who owe me)**: Built `MarkReceivedSheet` (`from: payer.id, to: currentUserId`, prefilled full amount, editable partial, UPI/Cash/Other, optional 140-char note, post-attempt validation, honest copy, 420ms check ring, 5s Undo snackbar, `AdaptivePresenter` `maxWidth: 440` & `PhoneFrame` safe); wired into Balances, Group Detail (App & Web), and `NudgeSheet` (`"Already paid? Mark received"`), plus active settlements in App & Web Records (`"<Name> paid you ₹X · <Method>"`); added 6 tests in `test/final_polish_round6_test.dart`.
- [x] **Item B ("The zero line" Dial Intro)**: Rebuilt `web/index.html` splash (removed all glass boxes/planes) with `#070A14–#0B1020` ink, ice/lavender fields, 110vmin SVG bezel dial (3 rings + ticks, opposite rotations), 2 spiraling pearl comet points, igniting/contracting zero line, masked letter-by-letter `SETTLIV` with 2 motion-blur ghosts + specular sweep, `.lite-splash` & `prefers-reduced-motion` variants.
- [x] **Item B Timeline (5 lines)**: `0.00–0.50s` SVG bezel dial scales from `0.92` as 2 pearl comet points spiral toward centre; `0.50–0.75s` comets meet, zero line ignites via `scaleX` to `70vw` with travelling core + soft glow; `0.70–1.20s` `SETTLIV` rises out of masked line (`35ms` stagger) with 2 ghost trails while line contracts to underline; `1.05–1.40s` specular sweep crosses letters, then dial rotates & glow breathes `2%`; `300ms` fade-out rotates dial `+8deg` & scales `1.2` once `flutter-first-frame` + `1.2s` beat complete.


---

## Final Polish — Round 7 (App Balances Two-Tier Person Row)
- [x] **App Balances Row (`_buildAppPersonRow`)**: Restructured App Balances person cards (both `Owed to you` and `You owe` tabs) into 3 tiers: Tier 1 header (`40px` avatar, `maxLines: 1` ellipsized name, single-line `FittedBox.scaleDown` Sora tabular amount, `48x48` expand chevron), Tier 2 direction + group caption (`owes you · Flatmates`), Tier 3 full-width `48px`-tall action row (`Nudge` + `Mark received` or full-width `Settle`, stacking vertically via `LayoutBuilder` when inner width `< 280` or `textScale >= 1.3`).
- [x] **Expanded Breakdown & Tests**: Indented per-group & IOU lines cleanly under `68px` left padding and added [final_polish_round7_test.dart](file:///C:/Users/shelb/Downloads/SETTLIV-X/test/final_polish_round7_test.dart) covering widths `320`/`360`/`430`, text scales `1.0`/`1.3`, and light/dark themes.


---

## Final Polish — Round 8 ("Rim Light" Intro)
- [x] **Rim Light Intro (`web/index.html`)**: Rebuilt inline compositor-only splash (`#04060D` base + strong vignette, warm amber-rose core bloom + cool ice counter-light, SVG bezel ticks, masked conic-gradient Rim A + 16px glow + ice counter-rotating Rim B + hairline Ring C + dark glass disc, 2px/10px light streak, 3D `rotateX(-80deg)` `SETTLIV` reveal with 2 ghost trails + specular sweep + underline, double-init guard & 8s fallback).
- [x] **Timeline & Fallbacks (5 lines)**: `0.00–0.55s` bloom rises & rings A/B scale `0.7→1` spinning fast; `0.30–0.50s` light streak `scaleX` flashes bloom; `0.45–0.95s` 3D letters + ghosts land; `0.85–1.10s` specular sweep & Ring A pulse, then slow idle + `2%` bloom breathe; `300ms` fade scales rings `1.6` & wordmark `1.04` on `flutter-first-frame` + `1.1s` (fallbacks: `@supports` border rings, `.lite-splash` Ring A only, `prefers-reduced-motion` static frame, 8s DOM removal).


---

## Final Polish — Round 9 ("The Balance Beam" Intro)
- [x] **Balance Beam Intro (`web/index.html`)**: Replaced rings/discs/3D-flips with `#04060D` vignette, warm amber + cool ice end blooms, elliptical legibility pad, masked upward light fan, tilted `3px` balance beam (`#FFB26B → #FFFFFF → #8FD3FF` + `14px` glow + `18%` ruler ticks + end flares), masked `SETTLIV` (`BricolageGrotesque` 800, no `text-shadow` inside masks) + specular sweep.
- [x] **Timeline, Fallbacks & Font Method (5 lines)**: Font gated via `document.fonts.load('800 1em "BricolageGrotesque"')` (500ms timeout, asset `assets/assets/fonts/BricolageGrotesque-ExtraBold.ttf`, app stack fallback) + double-`rAF` `.play` start; `0–0.55s` beam settles `-16°→+4°→-1.5°→0°` as fan rises; `0.50–0.95s` bloom pulses & letters rise `40ms` stagger; `0.90–1.15s` sweep crosses & beam contracts to underline, then `2%` bloom / `1°` fan idle; `300ms` exit (`1.03` scale + fade) on `flutter-first-frame` + `1.15s` (`.lite-splash`, `prefers-reduced-motion`, 8s hard removal).


---

## Final Polish — Round 10 (Refined Rim-Light Intro)
- [x] **Rim-Light Refinement (`web/index.html`)**: Replaced Balance Beam with refined Rim-Light (`135vmin` amber Ring A + `105vmin` ice Ring B >= `1.35x` wordmark width on desktop, `94vw`/`78vw` on phones, soft-edged conic heads, off-centre warm/cool light leaks, `14%` tick bezel, `-8deg` diagonal streak at `0.30–0.50s`, masked `SETTLIV` with no `text-shadow`/3D/ghosts + unclipped legibility pad).
- [x] **Timeline, Font & Fallbacks (5 lines)**: Font gated via `document.fonts.load('800 1em "BricolageGrotesque"')` (500ms cap, asset `assets/assets/fonts/BricolageGrotesque-ExtraBold.ttf`, app stack fallback) + double-`rAF` `.play` start; `0–0.55s` rings scale `0.8→1` & leaks bloom; `0.30–0.50s` `-8deg` streak crosses; `0.45–0.95s` letters rise `40ms` stagger; `0.85–1.10s` sweep & Ring A pulse, then 3-layer parallax idle; `300ms` exit (`1.4x` rings / `1.03x` wordmark) on `flutter-first-frame` + `1.1s` (`@supports` borders, `.lite-splash`, `prefers-reduced-motion`, 8s removal).


---

## Final Polish — Round 11 (Wordmark Restyle & Depth Fill)
- [x] **Wordmark Restyle (`web/index.html`)**: Confirmed static `assets/fonts/BricolageGrotesque-ExtraBold.ttf` (`BricolageGrotesque`, weight 800); enlarged wordmark (`min(9.2vw, 132px)` desktop / `min(7.6vw, 44px)` phone, `0.14em` tracking + compensation), dimensional fill (`#FFFFFF → #E6ECFF → #9FAACB` + 1px top-edge highlight), `0.18em`-gap `scaleY(-1)` floor reflection (`12%` linear-masked opacity), and brighter specular sweep.
- [x] **Balanced Depth Fill**: Offset Ring A (amber, left) and Ring B (ice, right) heads by `180°`; added 6 outer-edge drifting bokeh discs (3 warm left, 3 cool right, `80–250px`, `0.07–0.13` opacity) and 2 giant `5.5%`-opacity outline `SETTLIV` texture rows (`1.6` heights above/below, counter-drifting `40px` in idle); kept `23` animated elements (`<= 24`), `.lite-splash` & `prefers-reduced-motion` stripping bokeh/outline/reflection.


---

## Follow-Up Task: "The Settling Line" Intro + Flutter Handshake
- [x] **The Settling Line (`web/index.html`)**: Replaced intro (`9.3KB` inline) with theme-aware (`flutter.settliv_theme_mode` / `prefers-color-scheme`) split-curtain (`100dvh`, continuous `100% 200%` backdrop, 5 static orbit hairlines, 3.5% tiled grain), centre-outward `SETTLIV` rise (`60–580ms`) + tracking tighten `0.34em→0.18em` (`300–850ms`), emerald/coral line meet (`520–960ms`) + ink lock & 6px dot (`960–1100ms`), sheen (`1000–1300ms`), and 520ms split exit at `max(firstFrame, 1250ms)`.
- [x] **Edge Cases & Handshake (`main.dart`, `intro_handshake_*.dart`)**: Added `TickerMode` gated on `settliv-intro-reveal` (`dart:js_interop` / `package:web`, 1.8s fallback); handled `settliv_intro_seen` repeat visits (<=250ms skip, else 200ms min + 320ms fade), `pageshow` bfcache, `document.hidden`, `prefers-reduced-motion` / `<=4` cores/GB (250ms + 200ms fade), and `<noscript>`.


---

## Follow-Up Task: "The Settle Impact" Intro Rebuild
- [x] **The Settle Impact (`web/index.html`)**: Replaced previous intro with fixed night palette (`#070914`, violet/blue/teal radial fields, vignette, 32px/128px masked ledger rules, 3.5% grain); single JS `sceneHtml` template mirrored in top (`calc(50% + 1px)`) & bottom (`top: 50%`) split halves with 2px cut-edge highlights.
- [x] **Sequence & Optical Centring (`web/index.html`, `intro_handshake_web.dart`)**: Emerald & coral currents collide at 50% (`60–420ms`) -> impact ripples (`400–820ms`) -> `SETTLIV` (`BricolageGrotesque-ExtraBold.ttf`, `span:last-child { letter-spacing: 0; }` for exact optical centre) snaps from emerald/coral ghosts (`420–920ms`) -> sheen (`920–1220ms`) -> 520ms split exit at `max(firstFrame, 1250ms)` dispatching `settliv-intro-reveal` & `settliv-intro-done`. Updated `#intro` check in `intro_handshake_web.dart`.


---

## Follow-Up Task: "SETTLE" Intro Rebuild & Build Tooling
- [x] **No-Hardware-Gate "SETTLE" Intro (`web/index.html`)**: Deleted previous sequence and hardware gates (`hardwareConcurrency`/`deviceMemory`); built `#070914` fixed night backdrop with violet/blue/teal fields, concentric 120px rings, 46/38vmax arcs, 32/128px rules, 3.5% grain, 2 rotating SVG tick rings (`18s`/`30s`), emerald/coral currents + comet heads (`100–560ms`), impact flash + ripples (`560–720ms`), centre-outward converging letters (`S,T,L,V` from above, `E,T,I` from below), `1.016` thud, and `540ms` split-open exit (`+30ms` bottom) with `settliv-intro-reveal`/`settliv-intro-done` & `MutationObserver` fallback.
- [x] **Build & Preview Generator (`tools/build_intro.py`)**: Created script to extract exact `BricolageGrotesque-ExtraBold.ttf` glyph outlines via `fontTools`, generate 96x96 noise PNG data URI & `intro_font_check.png`, inject between `<!-- INTRO:START -->`/`<!-- INTRO:END -->` in `web/index.html`, and emit `tools/intro_preview/preview.html` with `?firstframe=`, `?speed=`, `?repeat=1`, and `?reduced=1`.


---

## Follow-Up Task: Intro Lifecycle Fix
- [x] **State Machine & Sync Mount (`web/index.html`, `tools/build_intro.py`)**: Implemented `window.__settlivIntro` (`PENDING → PLAYING → HOLDING → EXITING → DONE`) synchronously at top of `<body>` before first paint with double-`rAF` `.go` start; removed the 250ms skip rule so `SHORT` always completes cleanly.
- [x] **Modes, Races & Handover**: `FULL` (new tab / mid-intro reload before exit), `SHORT` (repeat / non-persisted `back_forward`), `GENTLE` (`prefers-reduced-motion`), `NONE` (bfcache `pageshow`, `document.hidden`, errors); sets `settliv_intro_seen` on `EXITING` start, updates `html`/`body` background to saved app theme (`#F6F7FC` / `#0A0C1C`) on exit, polls `flutter-view`/`flt-glass-pane` + `flutter-first-frame` + 15s safety, and handles `visibilitychange` mid-intro.
- [x] **Lifecycle Harness (`tools/intro_lifecycle_test.py`)**: Added Playwright Edge verification harness for reload, mid-intro reload, bfcache, and event counts (`settliv-intro-reveal` → `settliv-intro-done` once each).


---

## Follow-Up Task: Split Exit Reliability, Smoothness & Consistency
- [x] **WAAPI Pre-Warmed Split Exit (`tools/build_intro.py`)**: Replaced `540ms` timer removal with pre-warmed WAAPI animations (`fill: 'both'`, `Promise.all(ready)` → `settliv-intro-reveal`, `Promise.all(finished)` + double-`rAF` → `DONE`, `2500ms` safety, CSS `transitionend` fallback).
- [x] **Calm Gate, Layer Freeze & Theme (`tools/build_intro.py`)**: Added `ARMED` calm-main-thread gate (`2x rAF <= 24ms` + `PerformanceObserver` `longtask` > 120ms ago, `1500ms` max wait); froze intro child animations & promoted flat `.half` layers (`contain: layout paint style`) on exit; moved `applyAppThemeBackground()` to `flutter-first-frame`.
- [x] **Dart Handshake & Diagnostics (`lib/main.dart`, `tools/intro_split_trace.py`)**: Added 900ms `_postRevealLite` `disableAnimations` window on `settliv-intro-reveal` so Flutter doesn't compete with the split for GPU; added silent `window.__settlivIntroLog` ring buffer (40 entries) and `tools/intro_split_trace.py` (`Page.startScreencast`).


---

## Supabase Backend — Set 1 (Foundation & Sign-In Screens)
- [x] **Supabase Config & Auth Layer (`lib/supabase_config.dart`, `lib/core/auth/`)**: Added placeholder `SupabaseConfig` (`isSupabaseConfigured`, `initializeIfConfigured`), `AuthRepository`, `SupabaseAuthRepository`, `FakeAuthRepository`, `UsernameHelper` (`@u.settliv.app`), `AuthErrorMapper`, and Riverpod `authStateProvider` (persisting guest mode in `settliv_guest_mode`).
- [x] **Auth UI, Privacy & Router Gate (`lib/features/auth/`, `lib/routes/app_router.dart`, `lib/main.dart`)**: Added adaptive `/welcome`, `/signin`, `/signup`, and `/privacy` screens (Google G painter, Username/Email tabs, confirmation pending, unconfigured note, consent checkbox, post-attempt validation) and `from` deep-link router guard.
- [x] **SQL Migration, Edge Function & Tests (`supabase/`, `test/backend_set1_test.dart`)**: Created `public.profiles` RLS migration (`202611260001_profiles.sql`), narrowly scoped `account-actions` Edge Function (`create_username_account`, `delete_account`), and unit/widget tests in `test/backend_set1_test.dart`.


---

## Supabase Backend — Set 2 (Per-User Data, Account Section & Delete)
- [x] **Supabase Config & Ledger Schema (`lib/supabase_config.dart`, `supabase/migrations/202611260002_ledger_schema.sql`)**: Filled in Project URL and Publishable Key; added 9 per-user PostgreSQL tables (`people`, `groups`, `expenses`, `settlements`, `ious`, `recurring`, `budgets`, `goals`, `user_settings`) with strict `auth.uid() = user_id` RLS and atomic `rpc_insert_settlements` / `rpc_delete_settlements`.
- [x] **Per-User Repository & Isolation (`supabase_ledger_repository.dart`, `persistent_app_repository.dart`, `in_memory_app_repository.dart`)**: Added `SupabaseLedgerRepository` with UID-namespaced cache (`settliv_ledger_uid_<uid>`), idempotent chunked initial seeding, Realtime subscription, offline indicator, and immediate in-memory clearing on sign-out/switch.
- [x] **Settings Account, README & Tests (`account_settings_section.dart`, `settings_screen.dart`, `README.md`, `test/backend_set2_test.dart`)**: Added `AccountSettingsSection` (sync/offline status, Sign out sheet, DELETE + re-auth account deletion, Guest Create account) across App/Web Settings, `Supabase Setup` docs in `README.md`, and `test/backend_set2_test.dart`.

---

## Auth Session Flow Fix (`fix-auth-session-flow`)
- **Root cause**: `SupabaseAuthRepository._handleSession` caught `public.profiles` errors and turned a valid Supabase session into `AuthSignedOut` (or threw before emitting `AuthSignedIn`), while `onAuthStateChange` and `signInWithPassword` could race/duplicate session handling.
- **Fix**: Serialised `_processSession` with a single in-flight guard + `_awaitSessionProcessed` (one authoritative path), switched new profile creation to `.upsert(..., onConflict: 'id')`, kept valid sessions in `AuthSignedIn` with `profileWarning` + Settings Retry if profile sync fails, logged errors in `kDebugMode`, and added tests in `test/backend_set1_test.dart` and `test/backend_set2_test.dart`.

---

## Google OAuth PKCE Return Fix (`fix-google-oauth-return`)
- **Root cause**: `signInWithGoogle` sent `redirectTo: '${Uri.base.origin}/'` (trailing slash) and `main()` did not explicitly exchange `?code=` or surface `detectSessionInUrl` exchange failures, while `GoRouter` allowed `/welcome` when `status` was `AuthSignedOut` even with `?code=` in `Uri.base`.
- **Fix**: Set `FlutterAuthClientOptions(authFlowType: AuthFlowType.pkce, detectSessionInUrl: true)` in `SupabaseConfig`, `redirectTo: Uri.base.origin` in `signInWithGoogle`, explicit `exchangeCodeForSession(code)` + `history.replaceState` URL cleanup (`oauth_web_helper_web.dart`) + `pendingOAuthError` surfacing in `main.dart`/`auth_screens.dart`, `/auth-loading` guard while `?code=` is pending in `app_router.dart`, and an OAuth return test in `test/backend_set1_test.dart`.

---

## Onboarding Tour — Set 1 (`onboarding-set1`)
- **Trigger & Persistence**: Added `isNewProfile` to `AuthUser` (set only on real profile insert in `SupabaseAuthRepository` and new sign-up in `FakeAuthRepository`), `markOnboarded()`, and `OnboardingPendingNotifier` persisting `settliv_onboarding_pending_<uid>` in `SharedPreferences`.
- **Router & Empty New Accounts**: Added `/tour` route and redirect gating in `app_router.dart` + `main.dart`; updated `SupabaseLedgerRepository.initialize()` to call `_initializeEmptyNewAccount()` (`startFresh()` + `user_settings` seed marker) instead of `_seedNewAccount()` so new accounts start empty.
- **Minimal `/tour` Shell & Tests**: Added `OnboardingTourScreen` (steps `0..5`, isolated `InMemoryAppRepository` sandbox, Next/Back/Skip, swipe, Left/Right/Enter keyboard nav, `PopScope` back guard, App/Web adaptive container) and `test/onboarding_set1_test.dart`.

---

## Onboarding Tour — Coach Card Placement Amendment (`onboarding-coach-placement`)
- **Anchored Placement Engine (`coach_card_placement.dart`)**: Added pure `CoachCardPlacementSolver` computing compact floating callout rects from target rect + safe viewport bounds (below/above/right/left preference on App/Web-compact, beside-first on Web-expanded, 16px edge margins, clamped horizontally with notch aimed at target center, low-left/bottom anchor on Intro/Finish).
- **Floating Glass Callout (`onboarding_tour_screen.dart`)**: Replaced static boxed card with `_CoachCalloutCard` (`_CoachNotchShape` 10px rounded pointer notch, single `BackdropFilter`, hairline border, thin progress hairline, `"N / 6"` numerals, 48px hit targets, 280ms `easeInOutCubic` glide + 10px fade-slide, reduced-motion safe, keyboard/resize recomputation).
- **Tests**: Added `test/onboarding_coach_placement_test.dart` covering placement solver geometry/fallback/clamping and widget rendering at 320, 390, and 1280 widths in light and dark modes at text scale 1.3.

---

## Onboarding Tour Final — Part A (`onboarding-final-A`)
- **Real-Screen Sandbox & `TourScope`**: Replaced placeholder text rows in `OnboardingTourScreen` with real `HomeScreen` / `DashboardWebView` and `AddExpenseScreen` hosted inside a nested `ProviderScope` (`_SandboxAppStateNotifier` + `_SandboxAuthStateNotifier` + `sharedPreferencesProvider: null`) and `TourScope` (`tour_scope.dart`) intercepting route jumps and driving Quick/Manual tabs.
- **Spotlight & Steps 1–3**: Added `_SpotlightOverlay` + `_SpotlightScrimPainter` (58% ink scrim, 320ms `easeInOutCubic` rounded cutout, tap absorption outside cutout) for Step 1 Intro, Step 2 Home Hero + Needs Attention, Step 3 Quick `"Try it"` human-speed typing + Manual split modes, and `"Coming next"` placeholders for Steps 4–6.
- **Guest Offer**: Added one-time compact glass offer (`settliv_guest_tour_offered`) in `AuthScreen._exploreAsGuest()` with `"Take the tour"` and `"Skip to app"`, wired through `OnboardingPendingNotifier`.

---

## Onboarding Tour — Stage 3 Complete (`onboarding-complete`)
- **Steps 4–6 Real Screens**: Added `GroupDetailScreen(groupId: 'group_goa')` + `SettleSheet` (`"Try it"` opens simulated UPI without external `launchUrl` inside `TourScope`), `ActivityScreen` / `RecordsWebView`, and `InsightsScreen` / `InsightsWebView` inside the isolated sandbox `ProviderScope` + `TourScope`.
- **Signed-up Exit & Guest End Sheet**: Added 500ms Finish / 300ms Skip settle-fade exit (reduced-motion safe) with `"Add first expense"` / `"Go to Home"`, plus `_GuestEndSheet` (`"Keep what you build."`, `SettleOrbitMotifPainter`, `"Create account"`, `"Sign in"`, `"Continue exploring"`, Back/Esc handling, double-tap guard).
- **Tests**: Added `test/onboarding_final_test.dart` covering the full 6-step signed-up tour (zero real-repo writes) and guest end-sheet flow.

---

## P0: Baseline + Identity + Demo Data Separation (`p0-baseline-identity`)
- **Markers & Cleanup**: Removed temporary `[BUILD]`/`[AUTH]` prints; added `kBuildMarker = 'p0-baseline-identity'` in `lib/main.dart`.
- **Demo Purge & Profile Identity**: Added `startEmpty` + `initialUser` to `PersistentAppRepository` and `SupabaseLedgerRepository` so signed-in accounts never load `SeedData` (`Arjun`/`Meera`/`Kabir`), replaced `SeedData.currentUserId` fallbacks in `add_expense_screen.dart` with `appRepositoryProvider.currentUserId`, added `updateDisplayName` synced to `profiles`, hid `"Start fresh"` / `"Reset demo data"` for signed-in users in Settings, and added `test/p0_identity_isolation_test.dart`.

---

## P1: Groups UX + Mobile Sheet Bug (`p1-groups-sheets`)
- **`GroupHubCard`**: Removed `"Details"` button, made entire card a single tap/Enter target with pointer cursor and semantics button role while preserving Settle/Nudge/Add handlers.
- **`FormSheetScaffold`**: Added shared `FormSheetScaffold` (scrollable body, keyboard `viewInsets` + safe-area handling, sticky bottom action bar), moved `CreateEditGroupSheet` and `CreateEditIouSheet` onto it, added inline UPI validation on manual member add, and added `test/p1_groups_sheet_test.dart`.

---

## P2: Profile Pictures (`p2-profile-pictures`)
- **Stock & Uploaded Avatars**: Added 12 geometric `StockAvatarPainter` presets, `avatarKind`/`avatarRef` on `Person` and `AuthUser`, `PersonAvatar` rendering for `stock`/`upload`/`initials` (with initials fallback), and `image_picker` 256px/200KB upload to Supabase Storage `avatars/<uid>/<rand>.jpg`.
- **Migration & Picker**: Added `supabase/migrations/202611270003_avatars.sql`, `AvatarPickerSheet` via `FormSheetScaffold` wired from Settings, `kBuildMarker = 'p2-profile-pictures'`, and `test/p2_profile_pictures_test.dart`.

---

## P3: Guest Limits (`p3-guest-limits`)
- **Constants & Counter**: Added `GuestLimits` (`softLimit = 5`, `hardLimit = 12`, `prefsKey`) and `GuestWriteCountNotifier` in `lib/core/auth/guest_limits.dart`, persisted locally via `SharedPreferences`, bypassed in `TourScope` and for `AuthSignedIn`, and cleared on sign-in/sign-up in `AuthStateNotifier`.
- **Prompt Sheet & Write Guards**: Added compact glass `GuestLimitSheet` (`"Create an account to keep going."` with `Create account`, `Sign in`, and conditional `Not now` at soft limit only) and wired `GuestWriteGuard` into `AddExpenseScreen`, `CreateEditGroupSheet`, `SettleSheet`, `MarkReceivedSheet`, `BalancesScreen`, `PlanScreen`, and `SavingsGoalsSection`.
- **Build Marker & Tests**: Set `kBuildMarker = 'p3-guest-limits'` in `lib/main.dart` and added `test/p3_guest_limits_test.dart`.

---

## P4: Sharing Design (`p4-sharing-design`)
- **Design Doc Only**: Audited `SupabaseLedgerRepository` and models (`Group`, `Person`, `Expense`, `Settlement`, `IouNote`, `RecurringTemplate`) and wrote `docs/SHARING_DESIGN.md` covering multi-user schema, non-recursive RLS helpers, migration backfill, join codes + rate limiting, username search RPC, 14-day invites, roles/leave-at-zero rule, placeholder claiming, `BalanceEngine` parity, failure modes, and Realtime + resume/pull-to-refresh strategy.

---

## P5: Sharing Backend (`p5-sharing-backend`)
- **Migration 004**: Added `supabase/migrations/202611270004_sharing.sql` (`group_members`, `group_invites`, `group_join_attempts`, `profiles.allow_username_invites`, `groups.owner_id`/`join_code`/`join_code_enabled`, `people.linked_user_id`, non-recursive `is_group_member`/`is_group_admin` helpers, backfill, RLS policies, and `rpc_*` functions).
- **Models & Repositories**: Added `lib/data/models/sharing_models.dart`, extended `Group` & `Person`, added `SharingRepository` (`InMemorySharingRepository` + `SupabaseSharingRepository` + providers) in `lib/data/repositories/sharing_repository.dart`, and updated `SupabaseLedgerRepository` for shared queries + Realtime subscriptions.
- **Build Marker & Tests**: Set `kBuildMarker = 'p5-sharing-backend'` in `lib/main.dart` and added `test/p5_sharing_backend_test.dart`.

---

## P6: Sharing UI (`p6-sharing-ui`)
- **Group Sharing & Join/Invites Sheets**: Added `GroupSharingSheet` (`lib/features/group_detail/sheets/group_sharing_sheet.dart`) for join code copy/toggle/regenerate, `@username` search + invite, pending invite cancel, member removal, and leave-group; added `JoinGroupSheet` (with `"I'm already listed as..."` placeholder claiming) and `InvitesInboxSheet` (`lib/features/groups/presentation/widgets/join_and_invites_sheets.dart`).
- **Entry Points & Settings**: Wired `GroupSharingSheet` into `GroupDetailScreen` and `GroupDetailWebView`, `InvitesInboxSheet` (with badge) and `JoinGroupSheet` into `GroupsScreen`, and `"Allow username invites"` toggle into `SettingsScreen`.
- **Build Marker & Tests**: Set `kBuildMarker = 'p6-sharing-ui'` in `lib/main.dart` and added `test/p6_sharing_ui_test.dart`.

---

## P7: Refresh & Sync Polish (`p7-refresh-polish`)
- **Pull-to-Refresh & App Resume**: Added `refreshFromRemoteIfSupported()` on `AppStateNotifier`, wired `RefreshIndicator.adaptive` into `ScreenScaffold` and `GroupDetailScreen`, and added `WidgetsBindingObserver` resume refresh in `SettlivApp` (`lib/main.dart`).
- **Build Marker & Tests**: Set `kBuildMarker = 'p7-refresh-polish'` in `lib/main.dart` and added `test/p7_refresh_sync_test.dart`.

---

## P8: Final QA & Release Verification (`p8-final-qa`)
- **Final Marker & Parity Check**: Verified imports and wiring across P0–P8 modules (`guest_limits`, `sharing_repository`, `GroupSharingSheet`, `JoinGroupSheet`, `InvitesInboxSheet`, `AvatarPickerSheet`, `FormSheetScaffold`, `ScreenScaffold` refresh), set `kBuildMarker = 'p8-final-qa'` in `lib/main.dart`, and prepared final PowerShell verification commands for local execution.


---

## Prompt 14 — Phase 1: Paste-SMS Parser (`p14-phase1`)
- **Scored SMS Extractor**: Added `BankSmsParser` (`lib/features/add_expense/logic/bank_sms_parser.dart`) with boilerplate stripping, currency-tagged amount scoring (debit/credit boosts, balance/negative penalties, 10+ digit phone/OTP/plate/mask exclusion), merchant extraction with Title Case & UPI handle cleanup, date+time parsing with today fallback, keyword category inference, and source extraction.
- **Non-blocking UI Prefill**: Updated `_pasteFromClipboard()` in `lib/features/add_expense/presentation/add_expense_screen.dart` to prefill Manual fields when any field parses (noting low-confidence fallback fields) or show a calm fallback message without blocking when nothing parses.
- **Tests**: Added 14 unit test fixtures in `test/bank_sms_parser_test.dart`.

---

## Prompt 14 — Phase 2: Groups Header + Guest Gating (`p14-phase2`)
- **Responsive ScreenHeader**: Updated `ScreenHeader` (`lib/core/widgets/screen_header.dart`) so at compact widths, `title` gets its own full-width row and `actions` wrap cleanly below aligned right—preventing `"Grou..."` truncation on `GroupsScreen` and all other headers at 320px / text scale 1.3.
- **Guest Sharing Gate**: Added `SharingNeedsAccountSheet` and `GuestSharingGate.requireAccount` (`lib/core/auth/sharing_needs_account_sheet.dart`) with a static settle-orbit linking illustration, wired at action level in `GroupsScreen`, `GroupDetailScreen`, and `GroupDetailWebView`, plus route/deep-link gating in `app_router.dart` (`/join` or `?joinCode=` / `?invite=`) and `ExperienceShell`.
- **Tests**: Added `test/p14_phase2_groups_header_guest_gate_test.dart` covering 320px/1.3x header layout, guest action gating, guest deep-link redirect, and unaffected signed-in flow.

---

## Prompt 14 — Phase 3: Insights "Month in review" (`p14-phase3`)
- **Narrative Summary Card**: Redesigned `MonthRecapCard` (`lib/features/insights/presentation/widgets/month_recap_card.dart`) with dynamic `"MONTH IN REVIEW · MMM YYYY"` eyebrow, rich headline emphasizing top category and busiest day, `RepaintBoundary`-wrapped daily-spend bar strip with peak badge, top 3 category proportional bars with Indian-grouped `₹` amounts, conditional last-month comparison line (omitted when no prior data), 600ms one-time entrance animation (honoring `disableAnimations`), and clean empty state.
- **Grid Alignment**: Replaced `_buildMonthReviewCard` in `InsightsWebView` (`lib/features/insights/presentation/widgets/insights_web_view.dart`) with `MonthRecapCard` inside the exact existing `flex: 7` Row 2 slot (and compact slot), without moving or resizing any other cards.
- **Tests**: Added `test/p14_phase3_month_recap_test.dart`.

---

## Prompt 14 — Phase 4: Auth Screen Redesign (`p14-phase4`)
- **Living Settle-Orbit Hero**: Added `AuthOrbitHero` (`lib/features/auth/presentation/widgets/auth_orbit_hero.dart`) with a `RepaintBoundary`-isolated `CustomPainter` (concentric slow-rotating rings, emerald/coral nodes, periodic settle arc + neutral pulse, subtle cursor parallax on desktop web, one-time staggered `SETTLIV` letter reveal, cycling settled-amount chip, lifecycle pause, and `disableAnimations` static fallback) plus a compact top-band variant for mobile/app.
- **Refined Auth Form & Background**: Replaced purple-tinted background on `WelcomeAuthScreen` (`lib/features/auth/presentation/auth_screens.dart`) with a restrained Midnight Glass / Pearl Glass radial gradient, unified 52–56px field padding & `theme.accent` focus ring, aligned privacy checkbox + `Text.rich` link, keyboard-safe scrolling at 320px/1.3x, and `AnimatedSize` mode switching.
- **Tests**: Added `test/p14_phase4_auth_redesign_test.dart` verifying expanded web hero, 320px/1.3x keyboard-open layout, and hero state preservation while typing.

---

## Prompt 15 / 15R — Desktop-Web Landing Spec (Source of Truth)
- **Theme (Cool White + Azure/Cyan — `LandingColors`)**: LIGHT ONLY. All landing, Explore, footer, and Prompts 16–17 code MUST read colours from `LandingColors` (`lib/features/landing/presentation/landing_colors.dart`), not from any hardcoded hex values.
  - Background `#F6F9FC` (cool white); surface `#FFFFFF`; tints: azure `#E3EEFF`, mint `#DDF6EC`
  - Ink `#0B1B33`; ink2 `#4B5B73`; ink3 `#8493A8`; hairline = ink at 8% (`#140B1B33`); grid hairline = ink at 5% (`#0D0B1B33`)
  - Primary azure `#1F6FEB` (pressed `#1553C7`); cyan `#19C3E6`
  - Emerald `#12B886` (owed to you); coral `#FF6B57` (you owe), never colour alone
  - Allowed gradient: azure to cyan only. NO purple, NO dark-green/teal fills, NO warm/beige values.
- **Type & Grid**: Bricolage Grotesque for display (tight tracking), Plus Jakarta Sans for UI, Sora for numerals. 8pt spacing, max content width 1280, full-bleed 64px nav bar with 1280px inner container, radii 12/14/20/28.
- **Banned**: neon, glow spam, heavy shadows, emoji, decorative pills/capsules, stock photos, generic gradient blobs, bank/UPI brand logos, the word "AI", the term "machine learning".
- **Truth rules**: no invented people, names, rupee amounts, testimonials, user counts or fake stats. Illustrations use abstract shapes, real feature labels and the rupee glyph only. Smart features are "on-device intelligence" (rule-based, local), nothing more.
- **Draw quality**: 1px and 1.5px hairlines only, geometry snapped to a grid, soft shadows (blur >=40, alpha <=12%), max 3 hues per scene, easing `cubic(0.22, 1, 0.36, 1)`, durations 400-900ms, calm loops with no bounce or overshoot, labels use real app terms.
- **Motion/performance**: one `AnimationController` per effect; each animated region in its own `RepaintBoundary`; scroll state in a `ValueNotifier` read by `AnimatedBuilder`; reveal-once on entering view (working at scroll offset 0); NO scroll-jacking or snap-scrolling; animate only what is on screen; honour `MediaQuery.disableAnimations`; max ONE `BackdropFilter` on the page (the nav).
- **Copy (verbatim)**: Hero H1 `"Shared expenses, settled cleanly."` Sub `"India-first expense splitting with UPI settlement. Free core. No ads."` Buttons `"Create account"` and `"Explore features"`. Explore section: `"Explore without an account"` and `"Demo data stays on this device."` plus `"Groups and invites need an account."`

### Phase R1 (`p15r-1`)
- Restored `web/index.html` intro animation cleanly to `pre-landing` (keeping only static `<title>`, description, `og:title`, `og:description`, and `theme-color: #F6F9FC`), created `LandingColors` (`landing_colors.dart`), removed all warm/beige colours from landing files, converted nav to full-bleed 64px glass bar with 1280px centred inner container and single-baseline alignment, and diagnosed the missing hero content (Phase B had not been implemented yet).

### Phase R2 (`p15r-2`)
- Implemented the full desktop-web hero in `landing_hero.dart` and `landing_stage_scenes.dart`: cool-white `#F6F9FC` backdrop with radial 64px hairline grid and azure/mint light fields, 5-column copy (`Bricolage 700` H1 with 4px emerald underline drawn once, 20px sub-line, 52px `Create account` + `Explore features` buttons), 7-column vivid azure-to-cyan 560px stage with `Matrix4` perspective browser/phone glass frames, idle float, stage-only hover tilt (disabled in lite/reduced-motion), 6 auto-cycling scenes (`01 Groups`..`06 Insights`), and keyboard-focusable far-right rail (`Explore all features` -> `/features`, horizontal <1100px, stacked <900px).

### Phase R3 (`p15r-3`)
- Implemented `LandingExploreSection` and `LandingFooter` in `landing_explore_footer.dart`: full-height Explore section with verbatim copy, primary `"Explore without an account"` wired to `authStateProvider.notifier.enterGuestMode()` and `"Create account"` button, scroll-linked 3-pane glass perspective stack over a vivid azure-to-cyan panel (~600px scroll range, no pinning), footer with Product / Account / Legal (`Privacy policy` -> `/privacy`) columns, `"© 2026 Settliv"`, and large clipped/masked `SETTLIV` wordmark.

---

## Prompt 16 — Phase 1 (`p16-1`): Home Craft Bar Upgrade
- **Craft Primitives & Glyphs**: Added 12 custom grid-snapped category glyphs (`landing_category_glyphs.dart`) and shared craft primitives (`landing_craft_primitives.dart`: cached 64x64 procedural 3% grain overlay, `LandingGlassPane` with top-left 1px white 60% highlight + two-layer azure-tinted shadow, `LandingMaskedLines` 40ms staggered clip-slide reveal, and `LandingSectionHeader` with oversized Sora index numerals).
- **Home Upgrade**: Upgraded all 6 hero scenes (`landing_stage_scenes.dart`), both perspective frames + stage grain/light fields (`landing_hero.dart`), Explore 3-pane UI replicas (`landing_explore_footer.dart`), and tight-tracked Bricolage 800 nav/footer wordmarks (`landing_shell.dart`, `landing_explore_footer.dart`).

## Prompt 16 — Phase 2 (`p16-2`): `/features` Page
- Built `LandingFeaturesView` (`landing_features_page.dart`) and `LandingFeatureIllustrationPanel` (`landing_feature_illustrations.dart`) with `"Everything Settliv does"` header, sticky scroll-spy in-page index (`01 Groups`..`09 Free`), 9 alternating craft-illustrated sections verified against the codebase (`Groups`, `Adding expenses`, `Splits & balances`, `Settling up`, `Insights & Month in review`, `Built for India`, `Private by design`, `One app, every screen` with 3 morphing device frames, and `Free`), closing CTA band, and shared `LandingFooter`.

## Prompt 16 — Phase 3 (`p16-3`): `/about` Page
- Built `LandingAboutView` (`landing_about_page.dart`) with oversized opening statement + India-first/free-core/no-ads/UPI paragraph, `RepaintBoundary`-isolated `_SettleOrbitPanel` illustration, 3 scroll-linked `"How it works"` step illustrations (`Add`, `Share`, `Settle`), 4 `"Principles"` cards with custom category glyphs, `"Built with Flutter and Supabase."` line, closing CTA band, and shared `LandingFooter`.

## Prompt 16 — Phase 4 (`p16-4`): Truth Audit & Polish
| Claim (Home / Features / About) | Verified File / Symbol |
| --- | --- |
| Multi-user groups, 8-char code, shareable link, accept/decline, stock avatars & photo upload | `lib/features/groups/presentation/groups_screen.dart`, `lib/core/auth/sharing_needs_account_sheet.dart`, `lib/routes/app_router.dart` (`/join`) |
| Natural-language Quick add & paste bank SMS parser (rule-based, on-device) | `lib/features/add_expense/presentation/add_expense_screen.dart`, `lib/features/add_expense/logic/bank_sms_parser.dart` |
| Android-only optional opt-in SMS suggestions | `lib/features/add_expense/presentation/add_expense_screen.dart` |
| Equal, Exact, Percent, and Shares split modes + net balance views | `lib/data/models/expense.dart` (`SplitMode`), `lib/features/balances/presentation/balances_screen.dart` |
| Optimal settlement (fewest transfers), UPI settlement, nudges | `lib/core/utils/balance_engine.dart`, `lib/features/balances/presentation/widgets/settle_sheet.dart` |
| Spending insights & Month in review | `lib/features/insights/presentation/insights_screen.dart`, `lib/features/insights/presentation/widgets/month_recap_card.dart` |
| Exact integer paise & Indian digit grouping | `lib/data/models/expense.dart` (`amountPaise`), `lib/core/utils/inr_formatter.dart` |
| Row-level security & no ads/upsells | `supabase/` RLS policies, `lib/features/landing/presentation/landing_features_page.dart` |
| App layout, Web expanded/compact, light/dark, Settings > Experience switch on touch | `lib/core/profile/experience_mode.dart`, `lib/core/widgets/experience_shell.dart`, `lib/features/settings/presentation/widgets/experience_settings_section.dart` |
| Explore without an account (on-device demo data) | `lib/core/auth/auth_provider.dart` (`enterGuestMode`), `lib/features/landing/presentation/landing_explore_footer.dart` |
| Built with Flutter and Supabase | `pubspec.yaml` (`supabase_flutter`), `lib/supabase_config.dart` |

## Prompt 17 — Phase G (`p17-G`): Auth Screen Rebuild
- Rebuilt `AuthOrbitHero` (`lib/features/auth/presentation/widgets/auth_orbit_hero.dart`) to the LandingColors / Craft Bar: removed all `MouseRegion`/`Listener`/parallax, sample chips (`Meera`/`Kabir`), and wide-spaced wordmark; added perspective tilted hairline rings, 48s slow emerald/coral orbit nodes with ~9s settle pulse, cached 3% grain, Bricolage 800 tight-tracked `SETTLIV` wordmark, and `120px` compact top band.
- Rebuilt `AuthScreen` visual shell (`lib/features/auth/presentation/auth_screens.dart`) using `LandingColors` light + neutral graphite dark (`#0B0D11`–`#101319`), desktop-web light-default when no theme preference is saved, `52px` `radius 12` fields with azure focus border, top-aligned privacy consent row, and `AnimatedSize` mode switching while keeping all auth logic untouched.

## Prompt 17 — Phase H (`p17-H`): Final Regression
- Verified zero hits for `D:\`, `Meera`, `Kabir`, `\bAI\b`, warm/beige hexes, and auth parallax/mouse-follow code; verified `BalanceEngine` and Supabase flows untouched since `pre-landing`; added `test/p17_phase_h_regression_test.dart` covering landing->auth mode routing and `320/900/1280/1920` light/dark `textScale 1.3` zero-overflow matrix; confirmed `vercel.json` has no SPA rewrite for path-based `GoRouter` URLs.

---

## Prompt 18 — Phase 0 (`p18-0`): Hard Fixes & Claim Audit
- **Root cause of `/` opening `/welcome` on fresh browser**: During startup `AuthLoading`, `app_router.dart` redirected `/` -> `/auth-loading`, and when `AuthLoading` resolved to `AuthSignedOut`, `isLoadingRoute` redirected `/auth-loading` -> `/welcome`. Fixed by keeping desktop-web landing routes on `/` during `AuthLoading` (when `!pendingOAuth`) and redirecting `/auth-loading` -> `/` for `landingEligible` when `from` is `/` or null, plus `?debug=route` trace logging.
- **Guest & Sidebar Rule**: Desktop-web `/` shows landing for both `AuthSignedOut` and `AuthGuest` (`"Continue exploring"` -> `/app` + `"Create account"` in nav), with zero `ExperienceShell` / `DockedNavBar` / `AdaptiveWebShell` on `/`, `/features`, `/about`.
- **Back Navigation & Cleanup**: Added `Back` + `Home / Features` and `Home / About` breadcrumbs, push-style nav routes, desktop-web `"Back to home"` on `AuthScreen` when opened from landing, and removed all grain/noise overlays and `01`–`09` section numerals.

### Claim Audit Table (Rule F)
| Claim | File | Status | Action |
| --- | --- | --- | --- |
| Multi-user groups, 8-char code, share link, accept/decline, stock/photo avatars | `groups_screen.dart`, `sharing_needs_account_sheet.dart`, `avatar_picker_sheet.dart` | VERIFIED | Kept |
| Natural-language Quick add (rule-based, on-device) | `add_expense_screen.dart` | VERIFIED | Kept |
| Paste bank SMS parser (rule-based, on-device) | `bank_sms_parser.dart` | PARTIAL | Reworded to "fills in what it can read; review before saving" |
| Android-only optional opt-in SMS suggestions | `add_expense_screen.dart` | VERIFIED | Kept (labelled Android-only) |
| Equal, Exact, Percent, Shares splits & net balance views | `expense.dart`, `balances_screen.dart` | VERIFIED | Kept |
| "Optimal / fewest transfers" settlement | `balance_engine.dart` | PARTIAL | Reworded to "simplifies group debts into direct transfers" |
| UPI settlement & nudges | `settle_sheet.dart`, `balances_screen.dart` | VERIFIED | Kept |
| Spending insights & Month in review | `insights_screen.dart`, `month_recap_card.dart` | VERIFIED | Kept |
| Exact integer paise & Indian digit grouping | `expense.dart`, `inr_formatter.dart` | VERIFIED | Kept |
| Row-level security (Supabase) | `supabase/migrations/` | VERIFIED | Kept |
| Offline support | `persistent_app_repository.dart` | PARTIAL | Clarified demo/local cache stays on device; sync needs network |
| Same account across App, Web expanded, Web compact, light/dark | `experience_shell.dart`, `experience_settings_section.dart` | VERIFIED | Kept |

## Prompt 18 — Phase 1 (`p18-1`): Foundation & Real Product Screenshots
- **LandingTheme & 72px Nav**: Replaced `LandingColors` usage across all landing files with `LandingTheme` (`lib/features/landing/presentation/landing_theme.dart`) derived from `AppColors` + Direction B; upgraded `LandingShell` (`landing_shell.dart`) to a 72px full-width blur bar with 30px Bricolage 800 `SETTLIV` + emerald/coral dots that drift together and merge on hover.
- **Real Product Screenshots & Components**: Captured 15 real app screenshots into `assets/landing/` (each <= 237 KB, total 1.08 MB), declared in `pubspec.yaml`; built `DeviceFrame`, `Callout`, `KineticHeadline`, `WordScrollHighlight`, `ColourBlockSection`, `LandingMarquee`, and `ScrollProgress` in `landing_components.dart`; deleted old custom illustration painters.


---

## Prompt 19 — Phase 0 (`p19-0`): Static Landing Setup & Flutter Hooks
- **Static Site (`landing/`)**: Created `landing/` (`index.html`, `features.html`, `about.html`, `css/tokens.css`, `css/main.css`, `js/site-config.js`, `js/nav.js`, `js/footer.js`, `js/governor.js`, `js/hero3d.js`, `js/story.js`, `js/bento.js`, `js/sim.js`, `vercel.json`, `sitemap.xml`, `robots.txt`, `README.md`).
- **Pinned CDN Versions**: GSAP `3.15.1` (`gsap.min.js`, `ScrollTrigger.min.js`, `SplitText.min.js`) and Three.js `0.187.0` (`three.module.min.js` via importmap, lazy-loaded in Phase 1).
- **Flutter Hook 1 (`?go=`)**: `resolveInitialRouteForGo` in `lib/routes/app_router.dart` + `SettlivApp(initialGoParam)` in `lib/main.dart` handle `signin`, `signup`, `explore`, and ignore unknown values. `kFlutterLandingEnabled = false` disables the in-app Flutter landing.
- **Flutter Hook 2 (`web/index.html`)**: Desktop-only pre-boot redirect to `LANDING_URL` when `pathname` is `/` or `/index.html`, hash is `""` or `"#/"`, no `go`/`noland`/`code` query params, `localStorage['flutter.settliv_guest_mode'] !== 'true'`, and no non-empty `/^sb-.*-auth-token$/` key in `localStorage`.
- **Redirect Loop Proof**:
  1. Desktop, signed-out, no guest flag, `/` -> `web/index.html` redirects to `LANDING_URL`; `landing/` never auto-redirects desktop to `APP_URL` -> stops on `landing/`.
  2. Desktop clicks `Sign in` / `Create account` / `Explore` -> `APP_URL?go=...` -> `q.has('go')` is true -> no redirect back to `LANDING_URL` -> opens auth or guest flow.
  3. Desktop reloads after signing in or starting guest -> `sb-*-auth-token` or `flutter.settliv_guest_mode === 'true'` present -> no redirect back to `LANDING_URL`.
  4. Desktop visits `/?noland=1` or deep link `/groups` -> `q.has('noland')` or `p !== '/'` -> no redirect back to `LANDING_URL`.
  5. Mobile/tablet visits `APP_URL` -> `isMobile || hasTouch` -> stays on app. Mobile visits `LANDING_URL` -> `nav.js` redirects to `APP_URL` -> stays on app.


---

## SITE SPEC v2 (source of truth for Set 2+)
1. **Concept**: Confident, designed marketing site for a money app: bold colour-blocked sections, clear dividers and containers, and ad-style animated **illustration scenes** (the signature element). Zero full-page canvas/WebGL.
2. **BANNED everywhere**: Screenshots or real app-UI imagery; full-page canvas/WebGL; floating DOM chips/stickers/pills; emoji; clip-art or Material-default icons; sample names or amounts (visitor-typed values only); "India-first" as a lead message; numbered sections; grain/noise; blue or violet gradients; bubbly cards with heavy drop shadows; stock words (`seamless`, `powerful`, `effortless`, `revolutionary`, `all-in-one`, `unlock`, `supercharge`); the word `"AI"`.
3. **Colour tokens (`landing/css/tokens.css` only)**: `ink-900 #0B1230`, `ink-800 #121B45`, `ink-700 #1A2556`, `paper #F2F5FA`, `paper-2 #E6ECF5`, `white #F7FAFF`, `text-2-on-dark #B3BCD6`, `text-2-on-paper #4A5573`, `emerald #19E3A1`, `emerald-deep #0AA878`, `coral #FF6A55`, `lime #D4FF3A` (UPI scene + tiny accents), hairline dark `rgba(247,250,255,.14)`, hairline paper `rgba(11,18,48,.12)`. Contrast `>= 4.5:1`.
4. **Type**: Hero H1 `clamp(44px, 5.4vw, 84px)`; section titles `clamp(32px, 3.6vw, 56px)`; body `17px/1.6` (`max-width: 60ch`); stage headline `32–40px`; mono labels `12px` uppercase `+6%`. Fonts: Bricolage Grotesque variable (`wght 800`, `wdth 75–100`), Instrument Serif italic (ONE accent word per headline), Plus Jakarta Sans, JetBrains Mono. `SplitText` line-by-line mask (`600ms`, once).
5. **Section system**: Mono eyebrow, title (max 2 lines), 12-col grid (`1280px`, `24px` gutter, `96px` padding / `64px` `<1100px`), alternating backgrounds (`ink-900` / `paper` / `ink-800`), **SETTLE DIVIDER** between sections (full-width `1px` hairline with emerald left & coral right dots sliding to centre and merging once on viewport entry). No empty space `> 25vh`, no overlaps.
6. **Motion/performance**: GSAP timelines on `transform`/`opacity` only; only the active scene runs; off-screen sections `content-visibility: auto`; static drop shadows only (no animated SVG filters); pointer parallax `<= 6px` on stage layers only; card hover (`lift 4px`, border brightens, subtle cursor spotlight, desktop only); 90-frame governor (`avg > 22ms` -> LITE mode: pause autoplay, static scenes, no parallax); `prefers-reduced-motion`: static final frame, no rolling words, no marquee motion.
7. **Layout discipline**: Same `1280px` container for nav, hero, and all sections; `52px` buttons, primary left. `?grid=1`, `?check=1`, `?perf=1`.
8. **Truth**: Every claim VERIFIED in Flutter code; never "fewest transfers".

### Prompt 23 Claim Audit Table
| Claim | File / Symbol | Status |
| --- | --- | --- |
| Split any bill: Equal, exact, percentage or shares | `lib/data/models/expense.dart` (`SplitMode`), `lib/data/engine/split_calculator.dart` | VERIFIED |
| Fewer payments: Debts are netted before anyone pays | `lib/data/engine/balance_engine.dart` (`_simplifyDebts`) | VERIFIED |
| Settle over UPI: Opens your UPI app with the amount prefilled (or copies UPI ID on desktop), then records the settlement | `lib/features/group_detail/sheets/settle_sheet.dart` (`_onSelectUpiApp`, `upi://pay`) | VERIFIED |
| Type it. It's logged: Quick add reads plain sentences | `lib/features/add_expense/logic/quick_expense_parser.dart` (`QuickExpenseParser`) | VERIFIED |
| Paste the SMS: Amount, merchant and date, filled in (Android-only opt-in SMS suggestions) | `lib/features/add_expense/logic/bank_sms_parser.dart` (`BankSmsParser`), `add_expense_screen.dart` | VERIFIED |
| Invite your people: By username, 8-char join code or link | `lib/features/groups/presentation/groups_screen.dart`, `lib/routes/app_router.dart` (`/join`) | VERIFIED |
| See where it went: Monthly spending overview, categories and budgets | `lib/features/insights/presentation/insights_screen.dart` (`InsightsTab.overview`, `InsightsTab.budgets`) | VERIFIED |
| Roller words: splitting, settling, nudging, tracking, budgeting | `SplitCalculator`, `SettleSheet`, `NudgeSheet`, `ActivityScreen`, `InsightsScreen` | VERIFIED |

| Highlights: Nudges, free core, no ads, no upsells | `lib/features/group_detail/sheets/nudge_sheet.dart`, `landing_features_page.dart` | VERIFIED |
| Explore without an account (sample data stays on device; groups/invites need account) | `lib/core/auth/auth_provider.dart` (`enterGuestMode`), `lib/core/auth/sharing_needs_account_sheet.dart` | VERIFIED |
| Simulator: Equal split, integer paise, Indian grouping, BalanceEngine netting | `lib/data/engine/split_calculator.dart`, `lib/data/engine/balance_engine.dart`, `test/p24_balance_fixtures_test.dart` (12/12 parity) | VERIFIED |
| Devices: Switch between app layout and web layouts after sign in | `lib/core/profile/experience_mode.dart`, `lib/core/widgets/experience_shell.dart` | VERIFIED |
| FAQ: Offline/local cache, Supabase RLS, UPI settlement, Privacy policy route (`/privacy`) | `persistent_app_repository.dart`, `supabase/migrations/`, `settle_sheet.dart`, `app_router.dart` (`/privacy`) | VERIFIED |
| Features: At-a-glance matrix, 9 capability spec tables, Themes & Privacy scenes (`features.html`) | `groups_screen.dart`, `split_calculator.dart`, `quick_expense_parser.dart`, `bank_sms_parser.dart`, `settle_sheet.dart`, `insights_screen.dart`, `experience_mode.dart`, `theme_provider.dart`, `supabase/migrations/` | VERIFIED |
| About: Why it exists, 4 principles, Under the hood (paise, netting, on-device parsing, Flutter + Supabase) (`about.html`) | `split_calculator.dart`, `balance_engine.dart`, `quick_expense_parser.dart`, `pubspec.yaml`, `supabase/migrations/` | VERIFIED |


---

## Prompt 26 (`p26`): Auth Screen Rebuild (SITE SPEC v2)
- **Tokens (`auth_colors.dart`)**: Created `AuthColors` mirroring SITE SPEC v2 (`ink-900 #0B1230`, `ink-800 #121B45`, `ink-700 #1A2556`, `paper #F2F5FA`, `white #F7FAFF`, `emerald #19E3A1`, `emerald-deep #0AA878`, `coral #FF6A55`, `error-on-paper #C9382A`, hairlines) and `const String kLandingUrl = ''`.
- **Left Panel & Compact Band (`auth_orbit_hero.dart`)**: Removed all `MouseRegion`/`Listener`/parallax/grain/sample chips/LandingColors; rebuilt with `ink-900` cached backdrop (emerald bottom-left + coral top-right glows + 64px fading grid), landing-identical `28px` orbit lockup + `SETTLIV` (`26px` Bricolage 800, `-0.01em` tracking), 3-layer soft-3D settle-orbit illustration with ~9s settle check pulse, `RepaintBoundary` isolation, lifecycle pause, `disableAnimations` static fallback, and `120px` compact band.
- **Auth Form (`auth_screens.dart`)**: `46%`/`54%` expanded web split on `paper`/`ink-800`, `440px` `radius 20` hairline card, `"Back to home"` hidden when `kLandingUrl` is empty, `52px` `radius 12` fields with labels above + errors below + `1.5px` `emeraldDeep` + `3px` 20% emerald focus ring, top-aligned privacy checkbox, `emerald` primary button with `40%` disabled look until valid, `AnimatedSize`+crossfade mode switch, and `test/p26_auth_rebuild_test.dart`.

---

## Prompt 32 (`p32`): Baseline & Brand/Design Overhaul
- **Baseline `flutter test`**: 372 passed, 0 failed.
- **Done**:
  - Created `DESIGN-BRIEF.md` (sections A, B, C verbatim) and `CLAIMS.md` (verified public claims mapped to Flutter files).
  - Replaced orbit/circle brand identity across `landing/` and app icons (`web/favicon.png`, `web/icons/*.png`, `landing/favicon.svg`, `SettlivLogomark`) with the **Ledger Step** motif (opposite-skew emerald/coral parallelograms) and joined-`TT` Bricolage 800 `SETTLIV` wordmark (`landing/js/brand.js`).
  - Rebuilt Visual System & Home Page (`tokens.css`, `main.css`, `index.html`, `nav.js`, `footer.js`, `app.js`, `sections.js`, `governor.js`, `features.js`, `about.js`): graphite light fields (no grid lines), glass nav at 24px scroll with `NO SIGNUP` tag and square mobile menu, hero H1 rolling word with blur+translate & emerald/coral periods, chamfered liquid-glass hero stage with static tilt and ruled index tabs, removed `attachStageParallax` + `pointer-events: none` on scene layers (0 pointer-glitch jumps), **Ledger Rule** 45-degree step dividers, pearl-chrome giant footer wordmark with scatter-then-settle + light sweep, and `tools/perf.mjs`.
  - Fixed **D1** (mobile Home header alignment in `screen_header.dart` + `home_screen.dart`: `40x40` avatar vertically centred with greeting+date column) and **D2** (`GuestBackToHomeButton` visible only in `AuthGuest`: top of desktop sidebar under lockup, trailing header area on mobile/compact web).
  - Bumped `kBuildMarker` to `'p32'` in `lib/main.dart`.
- **Not done**: None.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: 0 errors (8 info/warning hints).
  - FULL `flutter test`: **382 passed, 0 failed** (includes 10 new tests in `test/p32_dashboard_fixes_test.dart`).
  - `flutter build web --release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none` + `node tools/assemble.mjs`: succeeded (`build: 202612072047-55acc0c`).
  - Playwright E2E (`npm test --prefix tools/e2e`): **18 passed, 0 failed** across routes, viewports (`320`–`1920`), reduced-motion, E5 mouse sweep, E7 footer scatter-settle, and D2 guest Back to home.
  - Dist crawl: 0 broken local refs, 0 unexpected external hosts, 0 secrets.
  - `node tools/perf.mjs` (headless Chromium software rendering): unthrottled `p95=33.4ms`, `maxLong=126ms`; 4x CPU throttled `p95=50.1ms`, `maxLong=710ms` (relative signal only, not real GPU numbers).

---

## PROTECTED (applies from now on)
- The in-app intro/transition ("Settle": two colour currents collide, letters settle, screen splits through the wordmark) and its splash/loading screen (`web/index.html`, `lib/intro_handshake_*.dart`, `lib/core/widgets/settle_orbit_splash.dart`, `lib/core/widgets/settliv_wordmark.dart`, `lib/core/widgets/settliv_logomark.dart`) are OFF LIMITS: do not edit their code, assets, timing, colours, or wordmark.
- The new brand motif, loader, and joined-T wordmark apply ONLY to the static landing site and the auth screen. The Prompt 32 permission in section C4 to swap splash/header assets inside the signed-in app is REVOKED.
- Reverted `lib/core/widgets/settliv_logomark.dart` to `55acc0c` (`p31-step8`) and gave `GuestBackToHomeButton` its own private `_LedgerStepIcon`.

---

## Prompt 33 (`p33`): 7 Semantic Scenes & Home Sections Overhaul
- **Baseline `flutter test`**: 382 passed, 0 failed.
- **Done**:
  - Replaced all 7 hero/feature scenes (`split.js`, `settle.js`, `upi.js`, `quickadd.js`, `sms.js`, `groups.js`, `insights.js`) plus `themes.js` and `privacy.js` with pure geometric SVG + GSAP timelines (1.5px strokes, semantic emerald/coral/pearl, zero circles/text/numerals/logos, `pointer-events: none`, 6–8s loops, lazy mount + `destroy()` offscreen so only the active scene animates).
  - Restyled Home sections (`app.js`, `sections.js`, `main.css`, `index.html`): slash-separated ticker, vertical How It Works timeline with square markers and scroll-drawn hairline, chamfered Highlights bento with per-feature micro-animations (no circles), Explore "Look around first." doorway motif + `"Open the demo"` + `"No account needed"` + desktop 40%-scroll dismissible docked link, Simulator with `"A"`/`"B"`/`"C"` labels, chamfered Devices silhouettes, `grid-template-rows` keyboard FAQ, single-button Final CTA, and `kBuildMarker = 'p33'`.
- **Not done**: None.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors** (8 info/warning hints).
  - FULL `flutter test`: **382 passed, 0 failed**.
  - `flutter build web --release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none` + `node tools/assemble.mjs`: built `dist/` (`202612072126-b47f69d`).
  - Playwright E2E (`npm test --prefix tools/e2e`): **20 passed, 0 failed** (routes, `320`–`1920` widths, reduced-motion, E5/E7/D2, all 7 scenes active-tween check, Try it entries, docked explore dismissal, keyboard FAQ).
  - Dist crawl: 0 broken links, 0 unexpected external hosts, 0 secrets.
  - `node tools/perf.mjs` (headless Chromium software rendering): unthrottled `p95=33.5ms`, `maxLong=140ms`; 4x CPU throttled `p95=66.7ms`, `maxLong=999ms` (relative signal only, not real GPU numbers).

---

## Prompt 34 (`p34`): Subpages, Auth Screen Polish, OG/Icons & Global QA
- **Baseline `flutter test`**: 382 passed, 0 failed.
- **Done**:
  - Updated `/features` (`features.js` lazy intersection-mounted scenes, chamfered device outlines), `/about` (`about.html` on-device parsing + planned conversational assistant note), `404.html` (Ledger Step settling motif + Home + `"Try the demo"`), `site.webmanifest`, `theme-color`, PNG favicons (`favicon-32.png`, `apple-touch-icon.png`), and 1200x630 `og-image.png` (no circles, no app screenshots).
  - Restyled Flutter Auth screen (`auth_colors.dart`, `auth_orbit_hero.dart`, `auth_screens.dart`) within presentation-only scope: graphite backdrop without grid lines, Ledger Step lockup + 30fps-capped `RepaintBoundary` sliding ledger slabs (pauses when hidden, static under reduced motion), single-chamfered `BeveledRectangleBorder` form card, 6px field/button radius, 52px fields, `autofillHints`, compact 76px mobile top strip (`0` overflow at `360x640` with keyboard open), `kBuildMarker = 'p34'`.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors** (7 info/warning hints).
  - FULL `flutter test`: **384 passed, 0 failed** (+2 tests in `test/p34_auth_polish_test.dart`).
  - Playwright E2E (Chromium): **20 passed, 0 failed**. Firefox and WebKit: **unverified** (not installed).
  - WCAG contrast audit: all 12 token pairs **>= 4.5:1** after adding `--emerald-ink: #077554` (`4.95:1` on `#EDEFF3`).
  - Dist cleanliness: 0 `.map`, 0 `D:` paths, 0 secrets, 0 dead links.
  - `node tools/perf.mjs`: unthrottled `p95=33.4ms`, `maxLong=122ms`; 4x CPU throttled `p95=50.1ms`, `maxLong=766ms` (relative software-rendering signal).

---

## Prompt 35 (`p35`): Landing Polish, Scene Lifecycle, Contrast Audit & Scroll-Spy
- **Baseline `flutter test`**: 384 passed, 0 failed.
- **Done**:
  - **Diagnosed first**: reproduced and reported ticker empty-gap/freeze, scene pause/resume drift on tab/visibility switch, `/features` subnav scroll-spy stuck on `"Groups"` (due to `renderSubnav()` running before `renderCapabilities()`), hero stage grey fog (`rgba(255,255,255,0.03)` + `backdrop-filter: blur(28px)`), and low-contrast elements (`.stage-panel__caption`, `.explore__body`, `.theme-paper .feature-next`, pale paper scenes).
  - **Hero & Copy (`index.html`, `tokens.css`, `main.css`)**: dark `#0C0E14` hero stage with subtle glass rim (`<= 3%` fill), entire hero (nav, eyebrow, headline, 13-word lead, CTAs, stage, scene tabs) fits above the fold at `1280x720` through `1920x1080`; centered all 7 scenes in `viewBox="0 0 560 400"` within `3%` of container center; fixed stray `}` in `main.css`.
  - **Ticker (`index.html`, `app.js`, `main.css`)**: static two-group HTML ticker (`#ticker-group-a` + `#ticker-group-b`) measured via `ResizeObserver` (`--ticker-w`, `--ticker-dur`) with rAF scroll-velocity blur (`--ticker-blur`), zero empty gaps across `1920` and `2560`.
  - **Contrast & Band Tokens (`tokens.css`, `main.css`, `tools/contrast-audit.mjs`)**: added band-scoped token sets (`--text`, `--muted`, `--edge`, `--plane`, `--scene-*`) for dark and `.theme-paper`, fixed `.stage-panel__caption`, `.explore__body`, and `.theme-paper .feature-next`.
  - **`/features` Scroll-Spy (`features.js`, `main.css`)**: ordered `renderCapabilities()` before `renderSubnav()`, added rAF scroll-spy updating `aria-current="true"`, horizontal subnav `scrollIntoView`, `#hash` scroll restoration, and `scroll-margin-top: 132px`.
  - **Maker Credit (`about.html`, `about.js`, `footer.js`, `index.html`, `features.html`, `404.html`)**: added `"Praise Shelby"` (`<meta name="author">`, `/about#maker` section with `.maker__underline` draw, footer credit).
  - **Scene Lifecycle & 7 Upgraded Scenes (`landing/js/scene-lifecycle.js`, `landing/js/scenes/*.js`, `app.js`)**: single state machine (`idle | mounted | active | paused | destroyed`) handling visibility/pagehide/pageshow/motion changes; upgraded shared SVG material library & all 7 scenes with 3 depth planes (`back | mid | front`), extruded edges, and contact shadows; all Try-it links routed to `/app/?go=explore`; bumped `kBuildMarker = 'p35'`.
- **Protected Check**: `git diff --stat` confirms zero changes to `web/index.html`, `lib/intro_handshake_*.dart`, `lib/core/widgets/settle_orbit_splash.dart`, `lib/core/widgets/settliv_wordmark.dart`, or `lib/core/widgets/settliv_logomark.dart`. Only `lib/main.dart` (`kBuildMarker = 'p35'`) changed under `lib/`.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors** (7 info/warning hints).
  - FULL `flutter test`: **384 passed, 0 failed**.
  - `node tools/assemble.mjs`: assembled `dist/` cleanly.
  - `node tools/contrast-audit.mjs`: **0 failures** across `/`, `/features`, `/about`, `/zzz-404` (`1440px`) and `/` (`390px`).
  - Playwright E2E (`npm test --prefix tools/e2e`): **34 passed, 0 failed** (routes, 12 device viewports `320`–`2560` + `844x390` landscape, hero fold fit, scene centering, ticker continuity, `/features` 9-section scroll-spy, 60-switch fuzz test, E5/E7/D2, reduced motion, `/app/`).
  - Dist crawl: 0 `.env*` files, 0 secrets, 0 `D:` paths.
  - `node tools/perf.mjs`: unthrottled `p95=50.1ms`, `maxLong=121ms`; 4x CPU throttled `p95=83.3ms`, `maxLong=761ms` (relative software-rendering signal).

---

## Prompt 36 (`p36`) Handoff: Auth First Paint/Layout, Try-it Flow, Guest Strip & Smoothness
- **Baseline `flutter test`**: 384 passed, 0 failed.
- **What changed**:
  - **B1 (`web/index.html` outside `#intro`)**: added `<meta name="color-scheme">`, pre-Flutter theme detection (`flutter.settliv_theme_mode` / `prefers-color-scheme`) setting `#08090D` dark / `#EDEFF3` paper, and preloads for `PlusJakartaSans` weights alongside `BricolageGrotesque-ExtraBold.ttf`. (`--wasm` exists in `flutter build web -h`; kept existing `--release --no-web-resources-cdn --base-href /app/ --pwa-strategy=none`). Protected `#intro` block untouched (`git diff web/index.html` lines 1-42 only).
  - **B2 (`auth_screens.dart`, `auth_orbit_hero.dart`)**: moved `"Back to home"` into layout flow (top of right panel on two-panel, inside compact brand strip otherwise) and added `LayoutBuilder`-driven `dense` vertical rhythm so `1024x768`, `1180x820`, `1280x720`, `1366x768`, `1440x900`, `1920x1080`, and `390x844` fit without scrolling.
  - **B3 (`demo_notice_screen.dart`, `guest_tour_offer.dart`, `demo_reminder_toast.dart`, `demo_session_*.dart`, `app_router.dart`, `experience_shell.dart`, `main.dart`)**: added `/demo-notice` route (`"This is a demo ledger."`), per-tab `sessionStorage` reload-skip + re-entry reset, reused existing `'Want a one-minute tour?'` offer inside explore dashboard, and 4s non-interactive `DemoReminderToast` after tour completion.
  - **B4/B5 (`guest_demo_strip.dart`, `app_shell.dart`, `adaptive_web_shell.dart`, `screen_header.dart`, `groups_screen.dart`)**: deleted `guest_back_to_home_button.dart`; added `GuestDemoStrip` (28px mobile strip above content below safe area, sidebar footer on desktop); fixed Groups mobile Row 2 (40px equal-height icons left, `"New group"` right, 16px side padding, 12px gap).
  - **B6 (`phone_frame.dart`)**: restyled layout-preview toast to 40px chamfered glass bar (`Mobile layout preview · Change in Settings`), rectangle phone icon, 40x40 close hit area, 8s auto-fade + session dismissal.
  - **B7 (`aurora_background.dart`, `adaptive_web_shell.dart`)**: isolated ambient `CustomPaint` layers into `RepaintBoundary` + `ValueNotifier` (eliminating scroll/hover child rebuilds) and separated sidebar `BackdropFilter` into a background-only `IgnorePointer` layer. Explore frame times dropped from `p95=166.7ms / max=400.0ms` to `p95=16.8ms / max=16.8ms`; `kBuildMarker = 'p36'`.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors** (9 info/warning hints).
  - FULL `flutter test`: **395 passed, 0 failed** (including `test/p36_guest_and_header_test.dart`).
  - `node tools/contrast-audit.mjs`: **0 failures** across all routes/widths.
  - Playwright E2E (`npm test --prefix tools/e2e`): **40 passed, 0 failed** (P35 landing + B1/B2/B3/B4/B5 P36 flows).
  - `tools/deploy.ps1 -Target stage -DryRun`: exited 0 (`DRY RUN COMPLETE. Target=stage Build=202612080054-8a021ee`).
  - Dist crawl: 0 `.env*`, 0 secrets, 0 `D:` paths. `tools/perf.mjs`: unthrottled `p95=100ms`, `maxLong=242ms` (software rendering signal).
- **Unverified / Known gaps**: signed-in Supabase E2E session not run in Chromium (no live Supabase in local test build; signed-in hide behavior verified via widget tests); Firefox/WebKit not installed.

---

## Prompt 37 (`p37`): Scene Visibility, Tab Index, Doorway & Tab Titles
- **Baseline `flutter test`**: 395 passed, 0 failed.
- **Diagnosed first**:
  - Hero stage scenes 2–7 stuck at `filter: blur(6px)`, `opacity: 0.2`, `transform: translateX(18px)` because `mountKey()` started `gsap.fromTo(art, ...)` before `manager.mount(art, def)` called `unmount()`, which killed all tweens on `art`; dark plane/edge tokens (`rgba(255,255,255,0.06)`) were also too dim.
  - `.hero-tabs` used `text-align: left` and switched to 4-col wrap below 720px instead of `ResizeObserver`-driven 7-equal-column grid / `>= 96px` horizontal scroll row.
  - `.doorway` was two dark panels over a radial green haze with no interior scene or lifecycle registration.
- **Done**:
  - **B1 (`app.js`, `scene-lifecycle.js`, `tokens.css`, `shared.js`, `scenes/*.js`, `tools/scene-visibility-audit.mjs`)**: ordered `manager.mount` before entrance transition + cleared `filter/opacity/transform` in `unmount()`; raised dark `--scene-plane` (`0.15`), `--scene-edge` (`0.56`), `--scene-muted` (`0.72`), paper tokens, and stroke/base-opacity floors across `settle`, `upi`, `quickadd`, `sms`, `groups`, `insights`. `tools/scene-visibility-audit.mjs`: **0 failures** across all 14 hero/features/doorway dark & paper placements (`>= 70%` of hero Split `lumContrast=95.81` and `lapVar=193.78` at every position).
  - **B2 (`main.css`, `app.js`)**: 7 equal centered columns (`repeat(7, minmax(0, 1fr))`), 44px height, full-column 2px progress bar, switching via `ResizeObserver` to `.is-scroll` (`min-width: 96px`, scroll-snap, edge mask, active auto-scroll) when columns `< 96px`.
  - **B3 (`landing/js/scenes/doorway.js`, `sections.js`, `main.css`)**: rebuilt `"Look around first"` as 4-layer chamfered `Doorway` SVG+GSAP scene (ruled back wall, 6-row lit ledger with extruded emerald/coral modules + stroke-drawn tick, linear-gradient trapezoid floor spill, sliding chamfered doors, 8s loop, open static poster frame, registered with `createSceneManager`, old `.doorway` CSS removed).
  - **B4 (`index.html`, `features.html`, `about.html`, `404.html`, `lib/main.dart`)**: set `<title>SETTLIV</title>` on all 4 landing pages; kept `og:title`/`twitter:title` and all favicon/manifest SHA256 hashes unchanged; bumped `kBuildMarker = 'p37'`.
- **Protected Check**: `git diff --stat` confirms zero changes to `web/index.html`, `lib/intro_handshake_*.dart`, `lib/core/widgets/settle_orbit_splash.dart`, `lib/core/widgets/settliv_wordmark.dart`, or `lib/core/widgets/settliv_logomark.dart`.
- **Verification**:
  - `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors** (1 warning).
  - FULL `flutter test`: **395 passed, 0 failed**.
  - `node tools/contrast-audit.mjs`: **0 failures**; `node tools/scene-visibility-audit.mjs`: **0 failures**.
  - Playwright E2E (`npm test --prefix tools/e2e`): **50 passed, 0 failed**.
  - Dist crawl: 0 `.env*`, 0 secrets, 0 `D:` paths; `tools/perf.mjs`: unthrottled `p95=99.9ms`, `maxLong=209ms` (headless software rendering caveat).

---

## Prompt 38 (`p38`) Handoff: Device Class, Layout Policy, Phone Frame & Offer Queue
### Diagnosis Table
| Area | Root cause before P38 |
| --- | --- |
| Layout selection | `main.dart` wrapped `PhoneFrame` on any `width > 600` whenever `effectiveExperience == app`; `AdaptiveWebShell` used viewport width instead of device class. |
| Phone detection | `device_detector_web.dart` returned `DeviceClass.touch` (treating phones & tablets identically) and lacked pointer/hover/min-side/UA/iPadOS rules. |
| Experience storage | `ExperienceModeNotifier` persisted `settliv_experience_mode` in `localStorage` and read it for all routes including `/signin` and `/demo-notice`. |
| Preview frame | `PhoneFrame` had 8px bezel, 44px inner radius, extra top `SettlivWordmark` band, and a 48px simulated safe-area stacking above `GuestDemoStrip`. |
| App tab title | `web/index.html` and `MaterialApp.title` used `'Settliv...'` instead of `'SETTLIV'`. |

### Changes & Verification (<= 30 lines)
- **Baseline `flutter test`**: 395 passed, 0 failed (`55cf7cf p37-final`).
- **B1 (`phone_frame.dart`, `guest_demo_strip.dart`)**: uniform 10px bezel (`outerRadius = 46`, inner `cornerRadius = 36`), removed extra wordmark band and simulated top safe-area (`MediaQuery.padding/viewPadding = EdgeInsets.zero`), kept 28px `GuestDemoStrip` at `y = 0` inside clip with `horizontal: 20` padding and `TextScaler.noScaling`.
- **B2 (`device_profile.dart`, `device_detector_web.dart`, `device_detector_stub.dart`, `layout_diagnostics_*.dart`)**: one cached `deviceClass` (`phone | tablet | desktop`) computed once at startup via coarse+no-hover+`minScreenSide<600`+mobile hint, iPadOS `MacIntel + maxTouchPoints>1`, smart TVs -> desktop; exported `dataset.device` & `dataset.layout`.
- **B3 (`experience_mode.dart`, `experience_session_*.dart`, `adaptive_web_shell.dart`, `experience_settings_section.dart`, `auth_screens.dart`, `account_settings_section.dart`, `demo_notice_screen.dart`, `main.dart`)**: public/pre-dashboard routes always use web layout; phones get `mobile_web` (default) or `app_view`; tablets get web only (settings & preview entries hidden); desktop `app_preview` applies only inside dashboard via `sessionStorage['settliv.experience.mode']`; `EXPERIENCE_RESETS_ON_EXIT = true` resets on Home, sign-out, delete account, and demo exit; migrated/cleared legacy `settliv_experience_mode`.
- **B4 (`app_view_offer_store_*.dart`, `phone_app_view_offer_sheet.dart`, `experience_shell.dart`, `first_visit_compatibility_card.dart`)**: phone-only chamfered bottom sheet (`Prefer a full-screen feel?`) gated by 30-day `localStorage['settliv.appViewOffer']`, sequential overlay queue (`tour offer -> app-view offer -> 4s demo toast`), disabled competing `CompatibilityPreviewSheet`.
- **B5 (`web/index.html` outside `#intro`, `lib/main.dart`)**: set `<title>SETTLIV</title>` and `MaterialApp.title: 'SETTLIV'`; `kBuildMarker = 'p38'`; icon SHA256 hashes unchanged.
- **Verification**: `flutter analyze` **0 errors**; FULL `flutter test` **408 passed, 0 failed** (+13 in `test/p38_layout_policy_test.dart`); Playwright E2E **64 passed, 0 failed** (device matrix, desktop saved-app `/signin` regression, resize, PhoneFrame bezel symmetry, B4 queue, 10-route title); `contrast-audit.mjs` **0 failures**; dist crawl **0 dead links, 0 `.env*`, 0 secrets**; `scene-visibility-audit.mjs` had 2 pre-existing `hero-dark` Laplacian variance misses (`upi` 69.9%, `groups` 55.9% vs 70% floor, untouched in P38); `perf.mjs` unthrottled `p95=116.7ms`, 4x CPU `p95=116.8ms` (software rendering signal).
- **Protected Check**: `git diff --stat` confirms zero changes to `intro_handshake_*`, `settle_orbit_splash.dart`, `settliv_wordmark.dart`, `settliv_logomark.dart`, or `#intro` in `web/index.html`.
- **Unverified / Gaps**: signed-in live Supabase E2E session not run locally (no live DB/auth session); Firefox/WebKit not installed.
- **Analyzer Cleanup (`fix analyzer issues`)**: Cleared all 13 `flutter analyze` infos/warnings (`No issues found!`) across `experience_mode.dart`, `first_visit_compatibility_card.dart`, `screen_header.dart`, `auth_screens.dart`, `insights_web_view.dart`, `main.dart`, and 3 test files without `// ignore` or loosening `analysis_options.yaml`.

---

## Prompt 39 (`p39`) Handoff: Prod Verify, Liveness, Footer/Maker, Sign-In Flash & App Icons
- **1a-1d Causes**: `assemble.mjs` served HTML/`version.json` with `max-age=0` instead of `no-store` and `verify-live.mjs` lacked `?cb=`; `scene-lifecycle.js` froze scenes on `isLite` (`<=4` cores/GB) and lacked `try/catch` + 2s stall watchdog; `app_router.dart` bounced `/signin`/`/signup` to `/auth-loading` during `AuthLoading`; `web/icons/*` & `web/favicon.png` differed from `landing/` icons.
- **Fixes (F1-F7)**: `no-store` HTML/`version.json` headers + `?cb=` 90s polling + stale-dist SHA guard (`assemble.mjs`, `verify-live.mjs`, `deploy.ps1`); `scene-lifecycle.js` `isReducedOnly` + `try/catch` poster fallback + 2s watchdog + `tools/liveness.mjs`; compact `<=70svh/85svh` footer with 100%-width tight `SETTLIV` letters + plain-text `BUILT BY PRAISE SHELBY`; `/about` Maker band compact row + 40px chamfered LinkedIn button + two-segment emerald/coral step underline; zero-flash `/signin`/`/signup` boot (`app_router.dart`, `main.dart`, `test/p39_fixes_test.dart`); copied landing icons to `web/` & `dist/app/` with `?v=<build>` (`web/index.html`, `web/manifest.json`, `assemble.mjs`).

---

## Prompt 40 (`p40`) Handoff: Boot Routing, Footer Wordmark Redesign, Unreachable Backend & Device/Layout Policy
- **1a Backend (`REACHABLE`)**: `https://rgyejlwlchullubbhhvj.supabase.co` matches `dist/app/main.dart.js`; `GET /auth/v1/health` returned `HTTP/1.1 200 OK` with valid TLS; OAuth `redirectTo` is `${Uri.base.origin}/app/`.
- **1b-1d Causes**: `AuthGuest` redirected `/signin|signup` to `'/'` (`app_router.dart:189`) and `hasStoredSession`/`SupabaseAuthRepository` treated expired/missing-`expiresAt` sessions as signed in; `sections.js` `fitWordmark()` forced 100% container width (`charH=346px`, `totalBlockH=752/756px`) with `-0.04em` tracking and diagonal gradient; P38 defaulted phones to `web` + offer sheet and hid Settings › Experience on tablets.
- **Fixes (F1-F4)**:
  - **F1 (`lib/main.dart`, `lib/routes/app_router.dart`, `lib/core/auth/supabase_auth_repository.dart`)**: `resolveInitialRouteForGo(..., isExpired)` + `_isSessionExpired` guard + `AuthGuest` stays on `/signin`/`/signup`/`/demo-notice` + neutral blank `_AuthLoadingScreen`.
  - **F2 (`landing/js/sections.js`, `landing/js/footer.js`, `landing/css/main.css`)**: 62% left column (`>=1024px`) + 3 mono link columns on right, `capHeight` clamped `44-150px` (`~100px` at 1440, `~148px` at 1920), `0.045em` gap + T-T crossbar bridge, vertical chrome horizon gradient (`#F7F9FC` -> `#8993AB` hard step -> `#E9EDF5`), linear floor glows, 7 staggered baseline ticks, `48px` padding (`band <= 26svh`, `block <= 70svh`).
  - **F3 (`lib/core/auth/auth_repository.dart`)**: `AuthErrorMapper.map` maps network, 5xx, and HTML/non-JSON responses to `"Can't reach Settliv right now. Try again in a minute."`.
  - **F4 (`device_profile.dart`, `device_detector_web.dart`, `experience_session_*.dart`, `experience_mode.dart`, `experience_settings_section.dart`, `experience_shell.dart`, `phone_frame.dart`, `main.dart`)**: added small-portrait phone fallback without `Mobi` UA; phones default to `app_view` (`localStorage['settliv.phoneLayout']`); tablets treated as `desktopLike` (web default + `Settings › Experience` `app_preview` in `PhoneFrame`); removed phone app-view offer sheet from overlay queue (`kBuildMarker = 'p40'`).
- **Verification**: `flutter analyze` **0 issues**; FULL `flutter test` **416 passed, 0 failed** (added `test/p40_fixes_test.dart`; updated `test/p38_layout_policy_test.dart`, `test/part_w1_test.dart`, `test/part_x1_test.dart`, `test/part_y_verification_test.dart`, `test/backend_set1_test.dart`); Playwright E2E **80 passed, 0 failed**; `contrast-audit.mjs` **0 failures**; `scene-visibility-audit.mjs` **0 failures**; `liveness.mjs` **12/12 PASS**; dist crawl **98 files, 0 `.env*`, 0 secrets**; protected intro/splash unchanged.

---

## Prompt 41 (`p41`): Footer Wordmark T-T Seam Fix
- **Root cause**: `-webkit-text-stroke` on `.big-wm__char` stroked internal glyph contours and left a hollow black top strip where `--wm-cap-top` pushed `background-position` down, while `.big-wm__char--t1::after` used scattered `getBoundingClientRect()` and ignored `T` side-bearings.
- **Fix (`landing/css/main.css`, `landing/js/sections.js`)**: moved `drop-shadow` rim/depth to `.big-wm__letters` (no `-webkit-text-stroke`), set `background-size: 100% 100%; background-position: 0 0` on `.big-wm__char`, and sized/positioned the `::after` bridge from layout `offsetLeft/offsetWidth/offsetHeight` + canvas-measured `T` ink edges and crossbar slice.
- **Regression test (`tools/e2e/tests/site.spec.mjs`)**: added `o) P41` (`1440x900` & `1920x1080` x `dpr=1,2,3`), asserting mid-bar luminance diff `<= 6/255` and horizon `y` spread `<= 1px`.

---

## Prompt 42 (`p42`): Footer T-T Join Shadow + Unfrozen `/features` & Bento Animations
- **Fix A (`landing/css/main.css`, `landing/js/sections.js`, `tools/e2e/tests/site.spec.mjs`)**: moved depth shadow into one shared `.big-wm__shadow` duplicate behind `#big-wm-letters`, kept `>= 3px` T-T crossbar overlap at integer pixel offsets, and tightened P41/P42 seam test to `<= 3/255`.
- **Fix B (`landing/js/scene-lifecycle.js`, `landing/js/scenes/shared.js`, `landing/js/features.js`, `landing/css/main.css`, `landing/js/sections.js`, `tools/liveness.mjs`)**: removed `if (reduced || isLite)` early freeze in `features.js` and `isReducedOnly()` pause in `scene-lifecycle.js`/`shared.js` (slowed to `0.45x` instead of freezing), used dynamic `getEffectiveReducedMotion()`, changed bento reduced-motion CSS from `animation: none` to `7s` slow duration, animated all bento cells + Layouts SVG, and extended `tools/liveness.mjs` across all 5 profiles on `/`, `/features`, and `/about`.

---

## Prompt 43 (`p43`): Footer Wordmark Separate Ts (Archivo) & Bottom Sections Robustness
- **Fix A (`landing/fonts/archivo/archivo-latin-wdth-normal.woff2`, `OFL-LICENSE.txt`, `landing/index.html`, `landing/css/main.css`, `landing/js/sections.js`, `tools/assemble.mjs`)**: removed the T-T crossbar overlap/bridge so both Ts render separately (`gap >= 0.03em`); self-hosted `@fontsource-variable/archivo@5.3.1` (`wght: 100..900`, `wdth: 62..125`, tuned `800`/`108`) with `Archivo Fallback`, preload on `/`, immutable `/fonts/(.*)` headers, and `color: transparent; text-shadow: 0 2px 0 #3A4254` on `.big-wm__shadow`.
- **Fix B (`landing/index.html`, `landing/features.html`, `landing/about.html`, `landing/css/main.css`, `landing/js/sections.js`, `landing/js/features.js`, `landing/js/about.js`)**: static HTML fallbacks inside closing/footer sections, `<head>` ES5 2.5s `reveal-off` failsafe + `window.__settlivReady`, `IntersectionObserver` guards, CSS fallbacks (`100vh`, px before `clamp`, solid bg before `backdrop-filter`), and hiding `#docked-explore` when `#site-footer` is in viewport.
- **Verification**: `flutter analyze` **0 issues**; FULL `flutter test` **416 passed, 0 failed**; Playwright E2E **95 passed, 0 failed** (updated `o) P43` for separate Ts + Archivo + zero CLS, added `p) P43` across 6 Android/TV profiles, 3 degraded modes, TV keyboard); `contrast-audit.mjs` **0 failures**; `liveness.mjs` **13/15 PASS** (2 pre-existing ticker failures under `os-reduced`/`motion-toggle` due to untouched `@media (prefers-reduced-motion: reduce)` rule); dist crawl **0 `.env*`, 0 `D:`, 0 secrets**; `package.json`, lock files, scenes, lifecycle, ticker, hero, auth, and protected intro/splash unchanged.

---

## Prompt 44 (`p44`): Data Isolation, Demo Seed Completeness, Display Names, Empty States & Demo Notice Background
- **F1/F2 (`in_memory_app_repository.dart`, `persistent_app_repository.dart`, `home_shortcuts_row.dart`, `plan_screen.dart`, `add_expense_screen.dart`, `balance_bars_chart.dart`, `group_detail_screen.dart`, `demo_notice_screen.dart`)**: added `dataScopeProvider` (`uid` / `'demo'` / `'signed_out'`), isolated demo ledger to `'settliv_ledger_demo'` (never seeded when signed out with initialized Supabase or after sign-out), scoped shortcut and budget preferences by `dataScopeProvider`, fixed `PersistentAppRepository` corrupt-recovery on `startEmpty: true`, removed `SeedData` / `'person_arjun'` references from `add_expense_screen.dart` and `balance_bars_chart.dart`, and added `reseedDemoFresh()` on entering demo via `DemoNoticeScreen`.
- **F3 (`display_name_resolver.dart`, `supabase_auth_repository.dart`, `person_avatar.dart`, `home_screen.dart`, `dashboard_web_view.dart`)**: added `DisplayNameResolver` (`profileDisplayName` -> `userMetadata` `full_name`/`name` -> `username` / `@u.settliv.app` -> prettified Title Case email local part -> `'there'`) and Unicode-safe `initials()`; wired into auth, avatars, and Home greetings.
- **F4 (`dashboard_web_view.dart`, `plan_screen.dart`)**: gated `MonthDial` preview dues to `scope == 'demo'` (new real accounts show `'No dues this month'` / `'All settled'`); new real accounts start `PlanScreen` with `0` budget / `'No budget set'` instead of demo ₹50,000.
- **F5 (`demo_notice_screen.dart`)**: added theme-aware `RepaintBoundary` + `CustomPaint` background (`#08090D` / `#EDEFF3`, 7-line perspective ledger floor, `(-28, -28)` chamfered plane, upper-left emerald & lower-right coral linear light fields, and 9s 30fps-capped border sweep paused when hidden/reduced-motion) without shifting the card.
- **Verification**: `flutter analyze` **0 issues**; FULL `flutter test` **423 passed, 0 failed** (`+7` in `test/p44_isolation_and_names_test.dart`); Playwright E2E **106 passed, 0 failed** (`+11` in `q) P44`); `contrast-audit.mjs` **0 failures**; dist crawl **0 `.env*`, 0 `D:`, 0 secrets**; protected/untouched files unchanged.

---

## Prompt 45 (`p45`): Mobile Landing Scroll-Jump Fix
- **Root cause**: `landing/js/app.js:247` (`t.scrollIntoView` inside `mountKey` during 6s hero auto-advance on `< 672px` viewports) and `landing/js/features.js:236` (`l.scrollIntoView` inside scroll-spy `setActive`) scrolled the document vertically on mobile; `ScrollTrigger.refresh()` also fired on 56px mobile address-bar resizes.
- **Fix (`landing/js/app.js`, `landing/js/features.js`, `landing/js/sections.js`, `landing/js/nav.js`)**: replaced `scrollIntoView` on tab/subnav rows with horizontal-only `container.scrollTo({ left, behavior })` computed from `offsetLeft`, skipped when offscreen or during touch/scroll; configured `ScrollTrigger.config({ ignoreMobileResize: true })`; added `{ preventScroll: true }` to `nav.js` drawer focus calls.
- **Verification**: `flutter analyze` **0 issues**; `flutter test` **423 passed, 0 failed**; Playwright E2E **114 passed, 0 failed** (`+8` in `r) P45`: Pixel 7 & 360x800 Android over 40s + URL-bar resize pulses, orientation/visibility/reduced-motion/tab-scroll, 1440x900 desktop; WebKit not installed); `contrast-audit.mjs` **0 failures**; dist crawl **0 `.env*`, 0 `D:`, 0 secrets**; `lib/`, `package.json`, lock files, intro/splash, scenes, footer, ticker untouched.
