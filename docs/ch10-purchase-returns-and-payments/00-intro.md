# Chapter 10 — Purchase Returns & Payments

## Business Focus

Purchase returns, credit memos, and vendor payments close out the purchase cycle. Payment
journals require a configured journal template and a bank account with posting setup — the
same dependencies as the sales receipt, but pointing at the payables side of the chart of
accounts. Purchase credit memos require a reason code setup in some configurations.

## Checks You Will Build

**Category:** Purchasing and Vendor Readiness *(extends the installer from Ch06)*

| Subcategory | Step | Type |
|-------------|------|------|
| Vendors — Payment | Post payment journal per vendor | **Transactional (rollback)** |
| Vendors — Credits | Post purchase credit memo per vendor | **Transactional (rollback)** |

## New Technical Skills

This is the mirror of Chapter 8 applied to the purchase side. The structural learning
is the same — date slots, payment journal setup, return document flow — with the
purchase-specific differences:

- **Payment journal vs cash receipt journal** — while both are `Gen. Journal Line`
  records, a vendor payment uses `Account Type = Vendor` and `Bal. Account Type = Bank Account`,
  the reverse of a cash receipt. Understanding the double-entry being constructed matters.
- **Applies-to patterns** — at go-live, payments often need to apply to open vendor
  ledger entries (the opening balances from Ch05). This is an optional extension: does
  the apply-to logic work when an open entry exists?

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-purchase-returns.md` | Business context: why purchase reverse flow has its own failure modes |
| `02-exercise-purchase-returns.md` | Assignment: payment journal check + purchase credit memo check |
| `03-your-notes.md` | *You write this* |
