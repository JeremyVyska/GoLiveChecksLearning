# Chapter 12 — Inventory Transactions: Basic & Bin Locations

## Business Focus

With setup validated in Chapter 11, this chapter tests whether inventory can actually
post — for basic locations and bin-mandatory locations. The existing `ItemPosAdjCheck`
reference covers basic locations but skips bin-mandatory ones. This chapter extends that
coverage and introduces the pattern of adapting check logic based on the location
configuration encountered at runtime.

## Checks You Will Build

**Category:** Inventory and Warehouse Readiness *(extends the installer from Ch11)*

| Subcategory | Step | Type |
|-------------|------|------|
| Basic Locations — Item Journal | Post positive adjustment per item / basic location | **Transactional (rollback)** |
| Bin Locations — Item Journal | Post positive adjustment per item / bin-mandatory location with default bin | **Transactional (rollback)** |

The reference `ItemPosAdjCheck` already handles basic locations (it is already in the
repo). Your check for bin-mandatory locations is new. Study the reference first, then
write the bin-aware version.

## New Technical Skills

- **Runtime location branching** — rather than two separate checks, this chapter
  encourages writing a single check that detects the location type and applies the
  appropriate logic. The `Bin Mandatory` flag on `Location` drives which path to take.
- **Default bin lookup** — when `Bin Mandatory = true`, the item journal line requires a
  `Bin Code`. The `Bin` table and `Item` × `Location` default bin logic is the source.
  Understanding `Warehouse Setup` and `Location.Default Bin Selection` is part of the
  research task.
- **`GLC Filter Type` in action** — using `PKFilter` or `ComplexFilter` to restrict a
  check to a specific location code, so a consultant can run it for just one location
  during testing.

## Files in This Chapter

| File | Contents |
|------|----------|
| `00-intro.md` | This file |
| `01-scenario-item-journal-posting.md` | Business context: why bin setup is the most common last-minute go-live blocker |
| `02-exercise-basic-and-bin.md` | Assignment: extend the reference check to handle bin-mandatory locations |
| `03-your-notes.md` | *You write this* |
