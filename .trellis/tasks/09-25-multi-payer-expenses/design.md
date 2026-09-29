# 设计：费用支持多人付款

## Data Contract

- Add `ExpensePayment(member, amountCents)` and `Expense.payments`.
- `Expense.payments` records money sent to the merchant. `Expense.allocations` remains the independent record of each person's share and manual settled status.
- A valid expense has unique non-empty payment members, positive integer-cent contributions, and contributions summing exactly to `cents(expense.amount)`.
- Preserve the old `payer` field as a legacy input. When `payments` is absent, deserialize one full-amount payment for `payer ?? '我'`. New code prefers `payments`; serialize `payer` as a compatibility alias only when there is one payment contributor, and omit it for multiple contributors.
- Expenses with no allocations remain single-payer expenses. Multi-payer expenses require explicit allocation rows; this keeps personal-share attribution unambiguous.

## Calculation Rules

- Payment summaries aggregate each payment contribution by normalized currency. `selfPaid` sums entries for `我`; `othersPaid` sums all other members.
- Personal consumption remains based only on allocation amounts. For an unallocated expense, the single payer owns the full amount, matching current behavior.
- Net balances aggregate payments as credits and allocations as cost shares, then use the existing CNY-only settlement suggestion flow. Manual `ExpenseAllocation.settled` state continues to affect the outstanding AA summary only.
- Editing only payment entries does not rewrite allocations or their manual settled state. Changing an allocation member or amount follows the existing reset rule for affected settled state.

## Data Flow

Expense editor -> `Expense.payments` and `Expense.allocations` -> repository update -> JSON persistence -> `TripFinanceService` summaries and balances -> budget tab. The expense detail page continues to own receipt and transaction metadata through the existing task.

## UI

- Keep the common single-payer row and provide an explicit add-payer command for additional contributions.
- Each contributor row selects a trip member or `我` and enters an amount. Display the contribution sum against the expense total before save.
- Keep AA participant selection and equal-split calculation separate from payment entry.
- When multiple payers are present without AA allocations, block saving with a direct prompt to add allocation participants.

## Compatibility and Failure Handling

- Old JSON missing `payments` maps the legacy payer to the full expense amount. All other old fields remain untouched.
- Duplicate members, invalid/negative values, empty contributions, or a non-matching sum block save.
- Store contribution amounts as integer cents to avoid floating-point drift. The expense total remains the existing decimal display value and is converted through the existing `TripFinanceService.cents` helper.
- Currency grouping and current non-CNY settlement limitation remain unchanged.

## Example

For a CNY 1170 lodging expense split among three people, payments `我:390` and `同行人:780` coexist with allocations `我:390`, `同行人:390`, `第三人:390`. Net balances are `我:0`, `同行人:+390`, and `第三人:-390`, so the suggestion is `第三人 -> 同行人:390`.
