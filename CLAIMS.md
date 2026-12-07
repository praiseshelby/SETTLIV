# Verified Public Claims (`CLAIMS.md`)

Every factual claim on the public landing pages (`/`, `/features`, `/about`) is verified against the Flutter source code below.

| Claim | Source File | Line |
| --- | --- | --- |
| Split modes: Equal, exact, percentage, or shares | `lib/data/models/expense.dart` | 5 |
| Exact integer paise with deterministic remainder | `lib/data/engine/split_calculator.dart` | 1 |
| Rupees with Indian lakh/crore grouping | `lib/core/utils/currency_formatter.dart` | 1 |
| Group balances netted into direct transfers before anyone pays | `lib/data/engine/balance_engine.dart` | 1 |
| Quick add reads plain sentences on-device (amount, people, category) | `lib/features/add_expense/logic/quick_expense_parser.dart` | 1 |
| Paste bank SMS extracts amount, merchant, and date (review before saving) | `lib/features/add_expense/logic/bank_sms_parser.dart` | 1 |
| Android-only optional opt-in SMS suggestions | `lib/features/add_expense/presentation/add_expense_screen.dart` | 1 |
| Invite by username, 8-character join code, or share link (`/join`) | `lib/data/repositories/join_code_helper.dart` | 1 |
| Accept or decline incoming group invites | `lib/features/groups/presentation/widgets/join_and_invites_sheets.dart` | 1 |
| Explore without an account (demo data stays on device; groups need an account) | `lib/core/auth/auth_provider.dart` | 131 |
| Settle over UPI (`upi://pay` prefilled, copies UPI ID on desktop) or mark cash settled | `lib/features/group_detail/sheets/settle_sheet.dart` | 1 |
| Copy a nudge reminder message for pending balances | `lib/features/group_detail/sheets/nudge_sheet.dart` | 1 |
| Monthly spending overview, category breakdown, Month in review, and budgets | `lib/features/insights/presentation/insights_screen.dart` | 1 |
| Switch between app layout and web layouts after sign in | `lib/core/profile/experience_mode.dart` | 1 |
| Light and dark themes in Settings | `lib/core/theme/theme_provider.dart` | 1 |
| Cloud accounts use Supabase with row-level security; privacy policy at `/privacy` | `supabase/migrations/202611270004_sharing.sql` | 1 |
| Built with Flutter and Supabase | `pubspec.yaml` | 1 |
| Planned future update: conversational assistant (`/about` only, labelled planned) | `landing/about.html` | 60 |
