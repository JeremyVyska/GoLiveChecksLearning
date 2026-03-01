# 01 — Scenario: Configuration That Looks Fine Until It Isn't

## Bank Accounts

A bank account in BC is three records deep before it can post:

```
Bank Account
  → Bank Account Posting Group  (field: Bank Acc. Posting Group)
      → G/L Account No.         (field: G/L Account No.)
```

If any link in this chain is broken — the posting group field is blank, or the posting
group exists but has no G/L account — every payment journal and bank reconciliation entry
will fail. The error message is clear enough (`Bank Acc. Posting Group must have a value`)
but it surfaces at transaction time, not at setup time.

The typical go-live failure scenario: the bank accounts were migrated from a spreadsheet,
the posting group field was left blank on two of six accounts, and nobody noticed because
no payments were processed during testing.

**`Bank Account`** — key fields: `No.`, `Name`, `Bank Acc. Posting Group`, `Blocked`.
Check only non-blocked accounts.

**`Bank Account Posting Group`** — key field: `G/L Account No.`. This is the account
that receives the bank balance. It must point to a G/L account of type `Balance Sheet`.

## Payment Terms

Payment terms control due dates on every sales and purchase document. They also affect
discount calculations (`Payment Discount %`, `Calc. Pmt. Disc. on Cr. Memos`).

**The failure mode is silent.** If a customer has no payment terms assigned, documents
for that customer will have no payment terms — the `Payment Terms Code` on the document
will be blank. BC will not error. The due date will be the posting date. Finance will
discover this when reconciling receivables weeks after go-live.

**`Payment Terms`** — the master list. Check that at least one record exists and that
the `Due Date Calculation` formula is set.

**`Customer`** and **`Vendor`** — field: `Payment Terms Code`. A blank value here means
that customer or vendor will never get a payment term on their documents unless one is
manually entered every time. You are not validating whether the *right* payment term is
assigned — just that *any* term is assigned.

## What This Chapter Is Really About

Both of these checks have the same shape: **follow a chain of references and verify
every link is populated**. This is one of the most common patterns in go-live validation
and applies across dozens of BC configuration areas. Master it here and you will
recognise it everywhere.

## The New Check Area

This chapter introduces the `Finance` value in `GLC Check Area`. Bank accounts and payment
terms are finance infrastructure — they sit outside the Sales and Purchasing functional
areas but support both. Add `Finance` to `src/Enums/CheckArea.Enum.al` before building
the checks.
