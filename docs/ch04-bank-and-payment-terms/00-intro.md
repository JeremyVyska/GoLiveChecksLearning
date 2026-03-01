# Chapter 4 — Bank Accounts & Payment Terms

## Business Focus

Bank accounts and payment terms are two pieces of master data that block go-live in
different ways. A bank account with no posting group, or with a posting group that has
no G/L account, will fail on the first payment journal. Payment terms that exist in the
system but are not assigned to customers or vendors mean every new document will default
to blank — causing incorrect due date calculations and payment matching failures.

This chapter validates that both are configured and consistently applied.

## Checks You Will Build

**Category:** Finance and Payment Configuration

| Subcategory | Step | Type |
|-------------|------|------|
| Bank Accounts | Validate bank accounts have posting groups | Read-only |
| Bank Accounts | Validate bank posting group G/L account is set | Read-only |
| Payment Terms | Validate payment terms exist | Read-only |
| Payment Terms | Validate customers have payment terms assigned | Read-only |
| Payment Terms | Validate vendors have payment terms assigned | Read-only |

## New Technical Skills

- **New Check Area enum value** — Finance is not in the existing `CheckArea.Enum.al`.
  This is the first chapter where you add a new value to a framework enum.
- **Boolean slots** — `Boolean1` can be used to parameterise whether the check should
  flag missing payment terms as errors (strict) or warnings (advisory).
- **Multi-table validation without a common key** — bank account → bank account posting
  group → G/L account is a three-hop chain. Tracing setup completeness across disconnected
  tables is a common consulting pattern.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-bank-and-terms.md` | Business context: what breaks when these are wrong |
| `02-exercise-finance-module.md` | Assignment: build the Finance module installer and checks |
| `03-your-notes.md` | *You write this* |
