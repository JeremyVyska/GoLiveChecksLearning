# 02 — Exercise: Purchase Returns & Payments Checks

## What You Will Produce

Two transactional check codeunits extending the Purchasing module:

1. **`GLC Purch Credit Memo Check`** — posts a purchase credit memo per vendor, rolls back.
2. **`GLC Vendor Payment Check`** — posts a payment journal line per vendor, rolls back.

---

## Check 1: Purchase Credit Memo

Mirror of the Sales Credit Memo check (Chapter 8) on the purchase side.

### What to validate

For each unblocked vendor (filtered by `Code1`), create a `Purchase Header` with
`Document Type = "Credit Memo"` and one `Purchase Line` with `Type = "G/L Account"`.
Post using `Purch.-Post`. Roll back.

### Required fields

- `Purchase Header`.`Vendor Cr. Memo No.` = `'GLC-TEST'` (equivalent of `Vendor Invoice No.`
  on the credit side — check if it is mandatory in `Purchase & Payables Setup`).
- `Purchase Line`.`Direct Unit Cost` must be positive (the credit memo reverses the cost).

### Parameters

- `Code1` — vendor filter.
- `Code2` — G/L Account No. for the credit line. Required.
- `Date1` — posting date.

### New enum value

Add `PurchCreditMemoCheck` (value 170) to `CheckType.Enum.al`.

---

## Check 2: Vendor Payment

### What to validate

For each unblocked vendor (filtered by `Code1`), create a `Gen. Journal Line`:
- `Account Type = Vendor`
- `Account No.` = vendor `No.`
- `Document Type = Payment`
- `Amount` = -1 (negative — reduces the vendor balance)
- `Bal. Account Type = Bank Account`
- `Bal. Account No.` = `Code2` parameter

Post via `GenJnlPostLine.RunWithCheck()`. Roll back.

### Hints

- Validate bank account setup before the loop (not inside it) — if the bank account is
  misconfigured, every vendor iteration will fail with the same error. One early
  `CacheError()` and `exit(true)` is cleaner than N identical errors.
- Use `Code3` for the journal template name, following the pattern from Chapter 8.
- The `Amount` sign matters. `-1` on an `Account Type = Vendor` line means "I am paying
  this vendor 1.00" — it debits the payables account and credits the bank.

### Parameters

- `Code1` — vendor filter.
- `Code2` — bank account code. Required.
- `Code3` — journal template name.
- `Date1` — posting date.

### New enum value

Add `VendorPaymentCheck` (value 180) to `CheckType.Enum.al`.

---

## The Reflection Question

Before writing these checks, consider: the Vendor Payment check and the Sales Receipt
check from Chapter 8 are structurally very similar — both post a `Gen. Journal Line`
with a customer/vendor account balanced against a bank account. Could a single
parameterised check handle both? What would the parameters look like? What are the
trade-offs of a unified check versus two separate ones?

Answer this in your `03-your-notes.md`. You do not need to implement the unified version —
just think through it.

---

## Module Installer Changes

Add to the Purchasing module installer:
- `'Vendors — Credits'` → PurchCreditMemoCheck
- `'Vendors — Payment'` → VendorPaymentCheck

---

## Your PR Must Include

- [ ] Two check codeunits in `src/Checks/Purchasing/`
- [ ] Updated Purchasing module installer
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch10-purchase-returns-and-payments/03-your-notes.md`
  (include the reflection question answer)
