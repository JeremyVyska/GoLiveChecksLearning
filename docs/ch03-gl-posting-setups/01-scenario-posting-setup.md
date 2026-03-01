# 01 — Scenario: The Silent Posting Setup Gap

## The Consulting Situation

It is two days before go-live. The chart of accounts is set up, customers and vendors are
migrated, and the opening balance journals are ready. The consultant enters the first test
sales invoice — and it fails with:

> *"Gen. Prod. Posting Group RETAIL is missing from General Posting Setup."*

The item they tried to invoice uses `Gen. Prod. Posting Group = RETAIL`. The customer uses
`Gen. Bus. Posting Group = DOMESTIC`. That specific combination — DOMESTIC × RETAIL — was
never added to the General Posting Setup table. It was not needed during migration testing
because only G/L invoices were used. It was not noticed during setup review because there
is no visual indicator in the posting group configuration that a combination is missing.

This category of failure is extremely common. It only surfaces at the first real
transaction. And there are usually multiple missing combinations, not just one.

## The Tables Involved

**`General Posting Setup`** (`G/L Account` → entries per `Gen. Bus. Posting Group` ×
`Gen. Prod. Posting Group` combination). Key fields to check:
- `Sales Account` — must be set for any combination used on sales
- `Purch. Account` — must be set for any combination used on purchases
- `COGS Account` — must be set for any combination used on item sales

**`VAT Posting Setup`** — same structure but for VAT. Every `VAT Bus. Posting Group` ×
`VAT Prod. Posting Group` combination used on documents needs an entry. Missing VAT
combinations fail in the same silent way.

**`Gen. Business Posting Group`** and **`Gen. Product Posting Group`** — the master lists
of valid group codes. Any code used on a customer, vendor, or item that doesn't have a
corresponding Setup entry is a gap.

## What "Complete" Looks Like

For every `Gen. Bus. Posting Group` × `Gen. Prod. Posting Group` combination that is
actually assigned to a customer, vendor, or item — a `General Posting Setup` record must
exist with the relevant account fields populated.

The same applies to VAT: every `VAT Bus. Posting Group` × `VAT Prod. Posting Group`
combination on customers, vendors, and items needs a `VAT Posting Setup` record.

You do not need to check every theoretical combination — only the combinations that are
actually in use. An unused combination cannot cause a posting failure.

## The Gotcha: Partially Filled Setups

A `General Posting Setup` record can exist but have blank account fields. For example,
a DOMESTIC × RETAIL combination might be in the table with a `Sales Account` filled but
a blank `COGS Account`. The record exists, so a simple existence check passes — but the
first item shipment on that combination will still fail.

Your check should verify that the relevant account fields are **non-blank**, not just that
the record exists.

## Reference: The Existing GL Check

`src/Checks/GeneralLedger/GLAccTypeCheck.Codeunit.al` validates the income/balance
boundary. Read it before writing new checks for this category — it shows how to work with
G/L accounts and use Code parameters for configuration. Your posting setup checks will
live in the same category, alongside it.

Also read `src/Checks/GeneralLedger/GLModuleInstaller.Codeunit.al` — your new steps
get added to the same installer, extending the existing category rather than creating
a new one.
