# 02 — Exercise: Finance Module

## What You Will Produce

A new `Finance and Payment Configuration` category with two check codeunits:

1. **`GLC Bank Account Setup Check`** — validates bank account → posting group → G/L
   account chain.
2. **`GLC Payment Terms Check`** — validates payment terms exist and are assigned to
   customers and vendors.

---

## Before You Start

Add `Finance` to `src/Enums/CheckArea.Enum.al`. Choose a value that fits between the
existing ones — look at the spacing convention already used.

---

## Check 1: Bank Account Setup

### What to validate

For every non-blocked `Bank Account`:
- `Bank Acc. Posting Group` is not blank
- The referenced `Bank Account Posting Group` record exists
- `Bank Account Posting Group`.`G/L Account No.` is not blank

### Result messages

Errors should identify the specific bank account and which link in the chain is broken:
- `"Bank account HSBC-GBP: Bank Acc. Posting Group is blank."`
- `"Bank account HSBC-GBP: Posting group BANK-GBP has no G/L Account set."`

### Parameters

No parameters needed. All non-blocked bank accounts are always checked.

### New enum value

Add `BankAccountSetupCheck` (value 70) to `CheckType.Enum.al`.

---

## Check 2: Payment Terms

### What to validate

- At least one `Payment Terms` record exists in the system
- Every unblocked `Customer` has a non-blank `Payment Terms Code`
- Every unblocked `Vendor` has a non-blank `Payment Terms Code`

Use `CacheError()` for missing assignments, `CacheResult()` for counts that are clean.
A useful result message: `"47 of 47 customers have payment terms assigned."` or
`"3 customers have no payment terms: C00010, C00015, C00023."`

### Hints

- To collect the customer codes with missing terms, iterate with a filter
  `SetRange("Payment Terms Code", '')` and build a comma-separated list. Cap the list at
  10 entries and add `"... and N more"` if there are more — result text is `Text[2048]`
  but a wall of customer numbers is not readable.
- `Boolean1` can parameterise strictness: `true` = treat missing terms as errors,
  `false` = treat as warnings. Register the label in the installer.

### New enum value

Add `PaymentTermsCheck` (value 80) to `CheckType.Enum.al`.

---

## Module Installer

Create `src/Checks/Finance/GLCFinanceModuleInstaller.Codeunit.al`. New category:
`'Finance and Payment Configuration'` with order 5 (before G/L, which is order 10).

Subcategories:
- `'Bank Accounts'` → BankAccountSetupCheck step
- `'Payment Terms'` → PaymentTermsCheck step

Register parameter labels for `Boolean1` on the PaymentTermsCheck.

---

## Your PR Must Include

- [ ] `src/Enums/CheckArea.Enum.al` — new `Finance` value
- [ ] `src/Checks/Finance/GLCBankAccountSetupCheck.Codeunit.al`
- [ ] `src/Checks/Finance/GLCPaymentTermsCheck.Codeunit.al`
- [ ] `src/Checks/Finance/GLCFinanceModuleInstaller.Codeunit.al`
- [ ] Updated `src/Enums/CheckType.Enum.al` (two new values)
- [ ] `docs/ch04-bank-and-payment-terms/03-your-notes.md`

---

## Success Criteria

- The Finance category appears in the Categories List above G/L (order 5 < 10).
- A bank account with a missing posting group produces a specific, actionable error.
- A company where all customers have payment terms produces a clean success result.
- `Boolean1 = false` on the PaymentTermsCheck produces warnings instead of errors for
  customers/vendors missing terms.
