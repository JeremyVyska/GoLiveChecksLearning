# 01 — Scenario: The Purchase Side Mirror

## What Can Go Wrong

Vendor master data failures at go-live mirror customer failures almost exactly, but on the
purchase side. The difference is the timing: sales failures are discovered on day one when
the first customer order is entered. Purchase failures are sometimes discovered later —
on the first payment run, or the first time a purchase invoice is matched to a receipt.

**Blocked vendors that should not be blocked.** Vendors that were blocked during data
preparation (to prevent use before go-live) and never unblocked. Every purchase document
for those vendors will reject.

**Vendors with no posting group.** `Vendor Posting Group` is mandatory on every purchase
transaction. A vendor with a blank posting group cannot be invoiced. This is usually a
data migration gap — the source system had no equivalent concept, so the field was not
populated during migration.

**Vendor posting group with missing accounts.** The `Vendor Posting Group` table maps
vendors to G/L accounts: `Payables Account`, `Payment Disc. Debit Account`, etc.
A posting group that exists but has a blank `Payables Account` will fail on every
purchase invoice posted for vendors in that group.

**No payment terms.** Purchase invoices with no payment terms have no due date. The
payment run will not pick them up correctly. Finance discovers this weeks after go-live
when the first payment proposal is wrong.

## The Structural Parallel

If you read the customer-side reference implementations before writing this chapter,
you already know the structural shape of every check here:

- `CustomerBlockCheck` → `VendorBlockCheck` (count expected vs actual blocked/unblocked)
- Customer posting group validation → Vendor posting group validation
- Customer payment terms assignment → Vendor payment terms assignment (from Ch04)

The BC tables are different but the patterns are identical. That is deliberate: once you
can write a clean block count check for customers, you should be able to write one for
vendors from a description alone.

## Tables Involved

**`Vendor`** — fields: `No.`, `Name`, `Blocked`, `Vendor Posting Group`,
`Payment Terms Code`.

**`Vendor Posting Group`** — field: `Payables Account`. A vendor posting group with a
blank `Payables Account` will fail on every invoice.

**`G/L Account`** — verify the payables account actually exists and is of the right type.

## This Chapter's Pedagogical Purpose

Chapter 6 is the first chapter where the scenario document gives you the business context
and the exercise gives you the deliverables — but the hints are minimal. You are expected
to produce the full vendor module by applying what you learned in Chapters 3–5 to a
familiar pattern.

If you find yourself reaching for the customer block check to copy from, stop. Read it
for reference, understand the pattern, then write the vendor version yourself from
scratch. The goal is to have the pattern in your hands, not in your clipboard.
