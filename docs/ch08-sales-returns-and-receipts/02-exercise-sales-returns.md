# 02 — Exercise: Sales Returns & Receipts Checks

## What You Will Produce

Two new transactional check codeunits extending the Sales module:

1. **`GLC Sales Credit Memo Check`** — posts a sales credit memo per customer, rolls back.
2. **`GLC Sales Receipt Check`** — posts a cash receipt journal line per customer, rolls back.

---

## Check 1: Sales Credit Memo

### What to validate

For each unblocked customer (filtered by `Code1`), create a `Sales Header` with
`Document Type = "Credit Memo"` and one `Sales Line` with `Type = "G/L Account"`.
Post it using `Sales-Post`. Roll back. Report success or the specific error.

### Key difference from the invoice check

A credit memo reverses the flow — it creates a negative receivable and credits the
sales G/L account. The same posting groups are used, but the debit/credit direction is
swapped. If `Customer Posting Group` has a separate `Receivables Account` for credit
entries, that field must also be populated.

### Parameters

- `Code1` — customer filter. Blank = all unblocked customers.
- `Code2` — G/L Account No. for the credit memo line. Required.
- `Date1` — posting date.

### New enum value

Add `SalesCreditMemoCheck` (value 130) to `CheckType.Enum.al`.

---

## Check 2: Cash Receipt

### What to validate

For each unblocked customer (filtered by `Code1`), create a `Gen. Journal Line` with:
- `Account Type = Customer`
- `Account No.` = customer's `No.`
- `Document Type = Payment`
- `Amount` = -1 (a credit to the customer balance — receipt of cash)
- `Bal. Account Type = Bank Account`
- `Bal. Account No.` = the bank account from `Code2`

Attempt to post via `GenJnlPostLine.RunWithCheck()`. Roll back. Report result.

### Hints

- The journal line needs a valid `Journal Template Name` and `Journal Batch Name`.
  Use `Code3` as a parameter for the template name (default: find first `Cash Receipts`
  type template, or first `General` type if none).
- A cash receipt does not require an open customer ledger entry to apply to — you are
  testing whether the posting infrastructure works, not whether the apply-to logic works.
  Set `Applies-to Doc. No.` to blank.
- The bank account (`Code2`) must have a posting group with a G/L account — validate
  this first with an early exit and `CacheError()` if missing, rather than failing with
  a cryptic BC error.

### Parameters

- `Code1` — customer filter.
- `Code2` — bank account code to use as balancing account. Required.
- `Code3` — journal template name. Blank = find automatically.
- `Date1` — posting date.

### New enum value

Add `SalesReceiptCheck` (value 140) to `CheckType.Enum.al`.

---

## Module Installer Changes

The Sales installer already has `'Customers — Payment Receipt'` and `'Customers —
Credits'` as placeholder steps. Replace them with your new enum values, following the
same approach you used in Chapter 7.

---

## Your PR Must Include

- [ ] Two check codeunits in `src/Checks/Sales/`
- [ ] Updated `SalesModuleInstaller.Codeunit.al`
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch08-sales-returns-and-receipts/03-your-notes.md`

---

## Success Criteria

- Credit memo check produces a different error message than invoice check for the
  same misconfigured customer — demonstrating it exercises different posting paths.
- Receipt check validates bank account setup before attempting to post, giving a clear
  error if the bank account is not configured rather than a BC runtime error.
- All posted data (including in-progress journal lines) is rolled back cleanly.
