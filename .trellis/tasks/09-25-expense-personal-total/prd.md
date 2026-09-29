# Show my expense share total

## Goal

Add a currency-grouped total for the current user's actual allocated expense share to the trip budget summary.

## Requirements

- Add a currency-grouped summary of the current user's actual expense share.
- For an expense with allocation records, count only the share allocated to the member `我`; do not count other members' shares.
- For an expense without allocations, count the full amount only when `我` is its sole payment contributor; multi-payer expenses require explicit allocations.
- Show the total alongside the existing payment totals, grouped by normalized currency without conversion.
- Show each expense's amount attributed to `我`, or clearly mark that it is not included in my share.
- Show a separate category breakdown calculated from my shares, grouped by currency; keep the existing all-expense category breakdown.
- Keep budget progress and payer totals unchanged; do not add or migrate persisted fields.
- All new totals, category labels, and empty-state copy use the app's localization resources.

## Acceptance Criteria

- [ ] The budget summary displays the current user's expense share, including shares from expenses paid by other members.
- [ ] Other members' allocated shares are excluded from the current user's total.
- [ ] An unshared single-payer expense is attributed fully to its payer; an expense paid by someone else contributes zero to the current user's total.
- [ ] Each expense row clearly shows its own-share amount or that it does not count toward my share.
- [ ] Personal category totals are based on the same per-expense share values and reconcile with the personal total for each currency.
- [ ] Totals remain grouped by currency and existing budget progress/payment figures are unchanged.

## Notes

- Keep `prd.md` focused on requirements, constraints, and acceptance criteria.
- Lightweight tasks can remain PRD-only.
- For complex tasks, add `design.md` for technical design and `implement.md` for execution planning before `task.py start`.
