# 02 — Exercise: Journals & Opening Balances Module

## What You Will Produce

Two check codeunits in a new `Journals and Opening Balances` category:

1. **`GLC Gen. Journal Post Check`** — transactional: posts a balanced G/L journal entry
   and rolls back.
2. **`GLC Opening Balance Check`** — read-only: verifies that posted entries exist in
   G/L, customer, and vendor ledgers.

---

## Check 1: G/L Journal Post Check

### What to validate

Find a valid `Gen. Journal Template` of type `General` with a configured `No. Series`.
Find or use its default batch. Create a minimal balanced journal entry — two lines,
same amount, one debit to a balance sheet account, one credit to another — and attempt
to post using `GenJnlPostLine` or `GenJnlPost`. Roll back. Report success or the
specific error.

### RequiresRollback

`true`. This check posts real G/L entries. The TestRunner will roll them back.

### Parameters

- `Code1` — the journal template name to use. Default blank = use the first General type
  template found. Register the label: `'Journal Template'`, `'Gen. Journal Template Name
  to use for posting test. Leave blank to use the first available.'`, not required.
- `Code2` — a G/L account number to debit. Default blank = use the first Balance Sheet
  account. Register the label accordingly.
- `Date1` — the posting date to use. Default: `0D` (use `WorkDate()` if blank).

### Hints

- The posting codeunit is `Codeunit "Gen. Jnl.-Post Line"` (procedure `RunWithCheck`).
  Initialise each `Gen. Journal Line` with `.Init()`, then validate `Journal Template
  Name`, `Journal Batch Name`, `Line No.`, `Document No.` (use `'GLC-TEST'`),
  `Posting Date`, `Account Type`, `Account No.`, `Amount`, `Bal. Account No.`.
- A balanced entry means Line 1 has `Amount = X`, Line 2 has `Amount = -X`, both
  posting to Balance Sheet accounts. This avoids income statement implications.
- Wrap the posting call in a `[TryFunction]`. If it fails, report the error text.
- `Line No.` must be unique within the template + batch. Use 10000 and 20000.

### New enum value

Add `GenJournalPostCheck` (value 90) to `CheckType.Enum.al`.

---

## Check 2: Opening Balance Check

### What to validate

Three sub-checks in one `RunWithWrite()`:

1. **G/L entries exist** — `G/L Entry` with `Posting Date <= Date1` has at least one
   record. Report the count.
2. **Customer ledger entries exist** — `Cust. Ledger Entry` with `Posting Date <= Date1`
   has at least one record.
3. **Vendor ledger entries exist** — `Vend. Ledger Entry` with `Posting Date <= Date1`
   has at least one record.

Use `CacheError()` if none found, `CacheResult()` with the count if found.

### Parameters

- `Date1` — the go-live date (entries should exist on or before this date). If blank,
  use `Today()`. Required. Register the label: `'Go-Live Date'`, `'Opening balance
  entries must exist on or before this date.'`, required.
- `Boolean1` — if `true`, also check that `Accounting Period` exists and is open for
  `Date1`. Default `false`. Register the label.

### New enum value

Add `OpeningBalanceCheck` (value 100) to `CheckType.Enum.al`.

---

## Module Installer

Create `src/Checks/Finance/GLCJournalsModuleInstaller.Codeunit.al`.

> **Note:** This installer goes in `src/Checks/Finance/` alongside the Finance installer
> from Chapter 4, because Opening Balances is part of the Finance category scope.
> Alternatively, create a new `Journals` subfolder. Your call — document the decision
> in your notes.

New category: `'Journals and Opening Balances'` with order 15 (between GL at 10 and
Sales at 20).

Subcategories:
- `'General Journal'` → GenJournalPostCheck step + parameters + labels
- `'Opening Balances'` → OpeningBalanceCheck step + parameters + labels

---

## Your PR Must Include

- [ ] Check codeunits (2 files)
- [ ] Module installer
- [ ] Updated `CheckType.Enum.al` (two new values)
- [ ] `docs/ch05-journals-and-opening-balances/03-your-notes.md`

---

## Success Criteria

- On a company with a locked accounting period, the journal check reports the period
  error specifically — not a generic failure.
- On a company with no posted G/L entries, the opening balance check reports all three
  sub-checks as errors.
- The `Date1` parameter correctly scopes the entry existence check — entries after
  the go-live date do not count.
- The journal check rolls back cleanly: no `GLC-TEST` document number appears in the
  G/L Entry table after the check runs.
