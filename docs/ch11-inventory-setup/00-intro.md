# Chapter 11 — Inventory Setup Validation

## Business Focus

Before testing whether inventory can post, you need to validate that the *configuration*
is internally consistent. A location that has `Bin Mandatory = true` but no bin records
will fail every item journal line posted to it. A location that requires warehouse
receipts but has no warehouse employees assigned will silently reject warehouse documents.
An item with no Inventory Posting Group assigned will fail to post anywhere.

This chapter validates the inventory setup matrix — location by location, item by item —
before any transactional testing begins.

## The Location Type Matrix

Inventory behaviour in BC is entirely driven by location setup. You will work with four
meaningfully different configurations:

| Type | Bin Mandatory | Require Rcv/Ship | Directed P&P | Validation focus |
|------|--------------|-----------------|--------------|-----------------|
| Basic | No | No | No | Inventory Posting Setup completeness |
| Bin-only | Yes | No | No | Bin records exist for items at this location |
| Warehouse docs | Yes | Yes | No | Warehouse employees, document series, WMS setup |
| Full WMS | Yes | Yes | Yes | Zones, bin types, bin content records *(Ch13)* |

Full WMS (Directed Put-away and Pick) is covered in Chapter 13. This chapter covers
the first three tiers.

## Checks You Will Build

**Category:** Inventory and Warehouse Readiness

| Subcategory | Step | Type |
|-------------|------|------|
| Location Classification | Report location count by type | Read-only |
| Inventory Posting Setup | Validate all Item Posting Group × Location combinations exist | Read-only |
| Bin Setup | Validate bin-mandatory locations have bin records per item | Read-only |
| Warehouse Setup | Validate warehouse employees assigned at document-required locations | Read-only |
| Warehouse Setup | Validate warehouse document number series configured | Read-only |

## New Technical Skills

- **`IGLCRecordFilter` in practice** — this is the chapter where the filter interface
  gets its first real workout. The `Filter Type` and `Filter Text` slots on
  `GLC Check Parameters` let a consultant scope a check to "only WMS locations" or
  "only a specific location code" without modifying the check code.
- **Location classification logic** — reading `Location` table flags to categorise each
  location into a tier, then running tier-appropriate validation.
- **The `Inventory Posting Setup` table** — cross-referencing Item Posting Groups against
  Locations to find missing combinations is a multi-table scan pattern that appears in
  many BC readiness checks.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-inventory-setup.md` | Business context: the location matrix and what breaks at each tier |
| `02-exercise-inventory-setup.md` | Assignment: location classification + posting setup + bin existence checks |
| `03-your-notes.md` | *You write this* |
