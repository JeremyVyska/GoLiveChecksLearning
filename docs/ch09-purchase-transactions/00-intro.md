# Chapter 9 — Purchase Transactions

## Business Focus

The purchase flow — order → receipt → invoice — is the structural mirror of the sales
flow but uses different posting codeunits, different required fields, and different
configuration dependencies (vendor posting groups instead of customer posting groups,
purchase payables accounts instead of receivables). Validating it separately is not
redundant: a company can have working sales posting and broken purchase posting.

## Checks You Will Build

**Category:** Purchasing and Vendor Readiness *(extends the installer from Ch06)*

| Subcategory | Step | Type |
|-------------|------|------|
| Vendors — G/L Invoicing | Post G/L purchase invoice per vendor | **Transactional (rollback)** |
| Vendors — Item Orders | Post purchase order + receipt per vendor | **Transactional (rollback)** |

## New Technical Skills

This chapter is intentionally a consolidation chapter. The patterns are the same as
Chapter 7 — document-level transactional checks with `[TryFunction]` — applied to the
purchase side:

- `Purchase Header` + `Purchase Line` instead of `Sales Header` + `Sales Line`
- `Purch.-Post` codeunit instead of `Sales-Post`
- Vendor posting group dependencies instead of customer

The new learning is in the **differences** between sales and purchase posting behaviour:
which fields are required, which validations BC runs on the purchase side that don't
exist on the sales side, and what `Purch.-Post` expects at minimum for a rollback test.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-purchase-posting.md` | Business context: the full purchase flow and its dependencies |
| `02-exercise-purchase-transactions.md` | Assignment: G/L purchase invoice + purchase order check |
| `03-your-notes.md` | *You write this* |
