# Chapter 6 — Vendors

## Business Focus

The vendor master is the purchase-side mirror of the customer master. Blocked vendors,
missing posting groups, and vendors without payment terms cause the same category of
go-live failures on the purchase side as their sales equivalents. This chapter validates
vendor master data completeness and posting group configuration.

## Checks You Will Build

**Category:** Purchasing and Vendor Readiness

| Subcategory | Step | Type |
|-------------|------|------|
| Vendor Counts | Validate blocked / unblocked vendor counts | Read-only |
| Vendor Posting Groups | Validate all vendors have a posting group | Read-only |
| Vendor Posting Groups | Validate vendor posting group G/L accounts are set | Read-only |
| Payment Terms | Validate vendors have payment terms assigned | Read-only |

## New Technical Skills

This is deliberately the least scaffolded chapter so far. The patterns are all familiar:

- Count check with Decimal slots → you did this in Ch03 (customer block count reference)
- Cross-table existence validation → you did this in Ch03 (posting setup)
- Code slots for filter parameters → you did this in Ch03

The new thing is **independence**: you are adding a new Check Area enum value
(`Purchasing`) and building the full module installer without a reference implementation
to copy from. The vendor block count is structurally identical to the customer block
count — but you should write it from scratch, not copy-paste.

## A Note on This Chapter's Purpose

By Chapter 6, you have seen the patterns enough times to apply them without step-by-step
guidance. The scenario and exercise files will describe the business problem and the
deliverables, but the hints will be sparse. If you need to look something up, look at
the reference implementations in `src/Checks/` — not at the chapter hints.

The ability to write a clean, idiomatic check module from a business description is the
core skill this repo is building. This chapter tests whether you have it.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-vendor-readiness.md` | Business context: what breaks when vendor master data is wrong |
| `02-exercise-vendor-module.md` | Assignment: full vendor module with minimal hints |
| `03-your-notes.md` | *You write this* |
