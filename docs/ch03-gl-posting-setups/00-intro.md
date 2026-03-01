# Chapter 3 — G/L Accounts & Posting Setups

## Business Focus

The chart of accounts and General Posting Setup are the backbone of every BC posting
transaction. If a G/L account is on the wrong side of the income/balance boundary, period
closes will be wrong. If a Gen. Business × Gen. Product posting group combination is
missing from the General Posting Setup, any transaction that hits that combination will
fail at posting time — often discovered at go-live when the first real invoice is entered.

This chapter validates that the posting setup matrix is complete and consistent before
any transactional testing begins.

## Checks You Will Build

**Category:** General Ledger and Posting Setups

| Subcategory | Step | Type |
|-------------|------|------|
| Income / Balance Sheet Settings | Validate Account Types | Read-only (reference — already built) |
| General Posting Setup | Validate Gen. Posting Setup completeness | Read-only |
| VAT Posting Setup | Validate VAT Posting Setup completeness | Read-only |
| Gen. Business Posting Groups | Validate all groups have a description | Read-only |
| Gen. Product Posting Groups | Validate all groups have a description | Read-only |

The G/L Account Type check already exists as a reference implementation (`GLAccTypeCheck`).
Study it, then build the posting setup checks alongside it.

## New Technical Skills

- **Code slots in practice** — `Code1` and `Code2` are used to pass G/L account number
  boundaries for the existing check. For new checks, you will use `Code` slots to pass
  posting group filter values.
- **Cross-table existence validation** — checking that every combination in one table
  (Gen. Posting Setup) is populated, rather than just counting records in one table.
- **The `IsEmpty()` pattern** — using filtered `Record.IsEmpty()` as a fast existence
  check before iterating.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-posting-setup.md` | Business context: why posting setup gaps kill go-live |
| `02-exercise-gl-module.md` | Assignment: build the Gen. Posting Setup and VAT checks |
| `03-your-notes.md` | *You write this* — what you learned, edge cases found |
