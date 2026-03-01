# Chapter 13 — Inventory Transactions: Full WMS

## Business Focus

Locations with `Directed Put-away and Pick = true` use an entirely different posting path
from standard locations. Item journals are replaced by warehouse journals. Inventory
adjustments go through `Whse. Jnl.-Register Line`, not `Item Jnl.-Post Line`. Zones, bin
types, and bin content records must exist before any warehouse movement can be registered.

A go-live at a company with full WMS locations without testing this path first is the
fastest way to discover that the entire warehouse operation cannot function on day one.

## Checks You Will Build

**Category:** Inventory and Warehouse Readiness *(extends the installer from Ch11)*

| Subcategory | Step | Type |
|-------------|------|------|
| WMS Locations — Zone Setup | Validate zones exist and have bin types assigned | Read-only |
| WMS Locations — Bin Content | Validate bin content records exist per item per WMS location | Read-only |
| WMS Locations — Warehouse Journal | Post warehouse journal adjustment per item / WMS location | **Transactional (rollback)** |

## New Technical Skills

- **`Whse. Jnl.-Register Line`** — the warehouse journal posting codeunit. Initialising a
  `Warehouse Journal Line` correctly requires understanding zone codes, bin codes, bin
  types, and the `Whse. Journal Template` / `Whse. Journal Batch` setup. This is the most
  complex single posting call in the repo.
- **Zone and bin type validation** — the `Zone`, `Bin`, and `Bin Type` tables and how
  they relate to the location. A zone without a bin type assigned, or bins without a zone,
  cause silent failures in warehouse movements.
- **Warehouse employee setup** — `Warehouse Employee` records must exist for the user
  running the check at each WMS location. The check needs to account for this or it will
  fail for the wrong reason.
- **The hardest comprehension challenge in the repo** — the WMS posting path has more
  prerequisites than any other area. Part of the assignment is documenting the full
  dependency chain you discovered.

## A Note on Difficulty

This is intentionally the most difficult coding chapter. By this point you have built
ten check modules across every other area of BC. You know the framework patterns cold.
The challenge here is the BC business logic, not the framework.

If you get stuck on the WMS posting path, that is expected. The research — reading BC
docs, tracing the WMS codeunits, testing in a configured sandbox — is the point.
Document what you tried, what failed, and what you eventually learned. That documentation
is as valuable as the working check code.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-wms.md` | Business context: the WMS posting path and its dependencies |
| `02-exercise-wms-journal.md` | Assignment: zone/bin validation + warehouse journal transactional check |
| `03-your-notes.md` | *You write this — this one matters most* |
