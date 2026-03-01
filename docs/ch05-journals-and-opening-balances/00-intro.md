# Chapter 5 — Journals & Opening Balances

## Business Focus

Opening balances are the financial starting point of every live BC company. A G/L journal
must be able to post before the opening balance entries are entered. If it cannot —
because of a missing posting setup, a locked accounting period, or a number series
problem — the consultant finds out at the worst possible moment.

This chapter validates that the G/L journal infrastructure is working and that opening
balance entries have actually been posted, not just prepared.

## Checks You Will Build

**Category:** Journals and Opening Balances

| Subcategory | Step | Type |
|-------------|------|------|
| General Journal | Validate G/L journal line can post | **Transactional (rollback)** |
| Opening Balances — G/L | Validate G/L opening balance entries exist | Read-only |
| Opening Balances — Customers | Validate customer ledger entries exist | Read-only |
| Opening Balances — Vendors | Validate vendor ledger entries exist | Read-only |
| Accounting Periods | Validate accounting period exists for go-live date | Read-only |

## New Technical Skills

- **Your first transactional check from scratch** — posting a G/L journal line and
  rolling back. This is simpler than `ItemPosAdjCheck` (a single G/L line vs item ×
  location combinations) and is the right place to learn the `RequiresRollback()` path
  independently for the first time.
- **Date slots** — `Date1` for the target go-live date; the accounting period check uses
  it to verify that a period exists for that date.
- **Existence vs count** — some checks only need to know that *at least one* record
  exists (`FindFirst()` or `not IsEmpty()`), rather than counting or comparing to an
  expected value.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-opening-balances.md` | Business context: what a missing opening balance means at go-live |
| `02-exercise-journals-module.md` | Assignment: G/L journal transactional check + balance existence checks |
| `03-your-notes.md` | *You write this* |
