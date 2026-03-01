# Chapter 7 — Sales Transactions

## Business Focus

Validating that sales documents can be posted end-to-end is the most important pre-go-live
test in the sales area. A sales order that cannot ship because of a missing warehouse setup,
or a sales invoice that cannot post because of a missing VAT posting group combination,
blocks the entire sales operation on day one.

This chapter tests the forward sales flow: quote → order → invoice → shipment, for a
representative set of customers, posting and rolling back to confirm every combination works.

## Checks You Will Build

**Category:** Sales and Customer Readiness *(extends the existing installer)*

| Subcategory | Step | Type |
|-------------|------|------|
| Customers — G/L Invoicing | Post G/L invoice per customer | **Transactional (rollback)** |
| Customers — Item Orders | Post sales order + shipment per customer | **Transactional (rollback)** |

The Sales module installer already has these subcategories as placeholders with
`"GLC Check Type"::None`. Your job is to implement the checks that replace those
placeholders.

## New Technical Skills

- **Document-level transactional checks** — posting a `Sales Header` + `Sales Line` and
  rolling back is meaningfully more complex than posting a single journal line. You will
  work with `Sales-Post` codeunit, header/line initialisation, and the `[TryFunction]`
  pattern at document level.
- **Iterating a representative subset** — posting a full sales document for every customer
  may be expensive. Using `Code1` (a customer filter) or limiting to a sample lets the
  consultant control scope.
- **Codeunit `Sales-Post`** — understanding which fields the sales posting codeunit
  requires at minimum (Posting Date, Document Type, Customer No., G/L Account or Item).

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-sales-posting.md` | Business context: the full sales flow and where it breaks |
| `02-exercise-sales-transactions.md` | Assignment: G/L invoice check + sales order check |
| `03-your-notes.md` | *You write this* |
