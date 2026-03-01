# 01 — Scenario: After the Sale

## The Reverse Flow

Every sales implementation eventually needs to handle three things that go backwards:

**A customer returns goods.** The sales return flow creates a `Sales Return Order`,
receives the returned items (Return Receipt), and posts a credit memo that reduces
the customer balance. If `Return Reason Codes` are mandatory (a BC setup option) but
none are configured, every return will fail at the first line.

**A customer gets a credit.** A `Sales Credit Memo` can exist without a return order —
used for price adjustments, billing errors, goodwill credits. The posting path is
`Sales-Post` with `Document Type = Credit Memo`. It hits the same posting group
combinations as a sales invoice, but in reverse. A company that tested sales invoices
but not credit memos may have asymmetric posting setup — one direction works, the other
does not.

**A customer pays.** Cash receipts are posted through a `Gen. Journal Line` with
`Account Type = Customer`, `Document Type = Payment`. The journal requires a
`Journal Template Name` and `Batch Name` of type `Cash Receipts` (or `General`).
It needs a `Bal. Account Type = Bank Account` pointing to a configured bank account.
If the bank account posting group is wrong, the payment posts to the wrong G/L account.
Finance notices this on the first bank reconciliation.

## The Hidden Setup Dependencies

The reverse flow exposes setup gaps that the forward flow does not:

**`Reason Code`** — `Sales & Receivables Setup` has a field `Return Reason Codes
Mandatory`. If this is `true`, every `Sales Line` on a return order requires a
`Reason Code`. If no `Reason Code` records exist in the `Reason Code` table, every
return will fail.

**`Gen. Journal Template` type** — the template used for cash receipts should be type
`Cash Receipts` (or `General`). The batch must have a valid `No. Series` and `Bal.
Account Type` = `Bank Account` pointing to a real bank account. If the template was
not configured during implementation, the first payment entry fails.

**`Customer Posting Group` credit fields** — the `Customer Posting Group` table has
separate G/L account fields for receivables, payment discounts, and debit/credit
rounding. A posting group configured only for invoicing may be missing the fields
needed for credit memos or discount reversal.

## The Asymmetry Problem

This is the core reason the reverse flow needs its own chapter and its own checks:
**the forward path and the reverse path use different fields of the same setup tables.**
Validating only the forward path gives false confidence. The go-live readiness check
must exercise both directions to be meaningful.
