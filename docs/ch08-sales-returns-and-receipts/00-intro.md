# Chapter 8 — Sales Returns & Receipts

## Business Focus

The reverse sales flow — returns, credits, and payment receipts — uses different document
types and posting paths than the forward flow. A company that can post a sales invoice
successfully may still fail on a sales return order if the return reason codes are not
set up, or on a cash receipt if the payment journal template is not configured.

Testing the full cycle — including the bits that happen after the customer pays or returns
goods — closes the loop on sales readiness.

## Checks You Will Build

**Category:** Sales and Customer Readiness *(extends the existing installer)*

| Subcategory | Step | Type |
|-------------|------|------|
| Customers — Payment Receipt | Post cash receipt per customer | **Transactional (rollback)** |
| Customers — Credits | Post credit memo per customer | **Transactional (rollback)** |

## New Technical Skills

- **Date slots in practice** — `Date1` as the posting date parameter, allowing the
  consultant to test with a specific go-live date rather than work date.
- **Payment journal setup** — posting a cash receipt requires a configured journal
  template and batch. Understanding the `Gen. Journal Template` and `Gen. Journal Batch`
  tables and how to initialise a payment journal line.
- **Return document flow** — `Sales Header` with `Document Type = "Return Order"` has
  different required fields than a standard order. Understanding why.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-returns-and-receipts.md` | Business context: why the reverse flow needs separate validation |
| `02-exercise-sales-returns.md` | Assignment: credit memo check + cash receipt check |
| `03-your-notes.md` | *You write this* |
