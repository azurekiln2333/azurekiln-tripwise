# 实施计划

1. Add the integer-cent payment contribution model and legacy `payer` deserialization/serialization behavior in `models.dart`.
2. Update `TripFinanceService` to aggregate payment contributions for paid totals and compute balances as payment credits minus allocation shares.
3. Add multi-payer entry, validation, sum feedback, and AA-required behavior to the expense editor while preserving current single-payer defaults.
4. Connect the contribution-based paid totals and settlement suggestions to budget and expense details without changing the personal-share calculation or manual AA status behavior.
5. Review old JSON and ZIP import/export compatibility, run Dart analysis, Trellis task validation, formatting, and `git diff --check`.

## Expected Files

- `lib/models/models.dart`
- `lib/services/trip_finance_service.dart`
- `lib/data/app_repository.dart` if expense mutation needs a payment-specific contract
- `lib/pages/trip_budget_tab.dart`
- `lib/pages/expense_detail_page.dart` and/or the existing expense editor

## Rollback

The new `payments` JSON field is optional. If the UI is rolled back, existing single-payer records continue to load through the legacy `payer` field. No bulk rewrite of stored trip data is required.
