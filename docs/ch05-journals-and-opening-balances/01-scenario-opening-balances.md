# 01 — Scenario: The Migration That Isn't Finished

## The Consulting Situation

Everything is migrated. Customers, vendors, items, chart of accounts. The consultant
marks the data migration complete and starts validating opening balances. They open the
G/L journal, enter the first line, and click Post.

> *"The date is not within your allowed range of posting dates."*

The accounting period for the go-live month was never opened. Or it was opened in one
company but not the one the consultant is working in (multi-company implementations).
The opening balance data is ready. The journal template is configured. But the period
is locked and nothing can post until finance opens it.

This is the mildest version. Here are the others:

**The journal template problem.** G/L Journal templates require a `No. Series` and a
`Source Code`. If either is blank, the first journal line in that template will fail.
Number series are sometimes configured in the source system but not carried over correctly
— the series exists but `Starting No.` and `Ending No.` are wrong.

**The opening balance that was never posted.** The migration consultant prepared the
journal but forgot to post it, or posted it to the wrong company. The G/L account
balances look correct in the import spreadsheet but the `G/L Entry` table has no records
for the go-live date. The first trial balance is empty.

**The customer/vendor opening balance gap.** Customer and vendor opening balances are
typically migrated as posted ledger entries, not as journal lines. If the `Cust. Ledger
Entry` table has no entries, the customer aging report is blank on day one. Finance
assumes the migration is incomplete. It may just be that the opening balance run was
skipped.

## What This Chapter Validates

1. **Can the G/L journal post at all?** Create a minimal balanced journal entry (one
   debit, one credit, same amount) using the standard journal template, attempt to post,
   roll back. If it fails, you know exactly what the blocker is before the consultant
   tries to post 10,000 opening balance lines.

2. **Do opening balance entries exist?** Check that `G/L Entry` records exist with a
   posting date on or before the go-live date. Check that `Cust. Ledger Entry` and
   `Vend. Ledger Entry` records exist. These are existence checks, not balance checks —
   you are verifying the migration ran, not that it ran correctly.

## Tables Involved

**`Gen. Journal Template`** and **`Gen. Journal Batch`** — the journal infrastructure.
A journal line cannot be created without a valid template + batch combination. Key fields:
`Type`, `No. Series`, `Source Code`.

**`Gen. Journal Line`** — the actual journal entry. Minimum required fields: `Journal
Template Name`, `Journal Batch Name`, `Line No.`, `Document No.`, `Posting Date`,
`Account Type`, `Account No.`, `Amount`.

**`G/L Entry`** — posted G/L transactions. Existence check filtered by `Posting Date`.

**`Cust. Ledger Entry`** and **`Vend. Ledger Entry`** — posted customer/vendor
transactions. Same existence check.

**`Accounting Period`** — must have an open period covering the go-live date.

## Why This Is the First Transactional Check You Write

The G/L journal posting check is the simplest meaningful transactional check in the
framework. A single balanced journal entry is the minimum viable transaction in BC. It
has fewer prerequisites than a sales document (no customer posting groups, no item
setup, no VAT combinations) and fewer than an item journal (no location, no item
posting group). If you can post a G/L journal line, the fundamental posting infrastructure
— number series, source codes, accounting period, G/L account existence — is working.

It is also the check most likely to fail on a real go-live, which makes it worth getting
right early.
