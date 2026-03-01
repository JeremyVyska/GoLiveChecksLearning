# 02 — Exercise: Inventory Setup Checks

## What You Will Produce

A new `Inventory and Warehouse Readiness` category with three check codeunits:

1. **`GLC Location Classification Check`** — reports how many locations of each type
   exist. Read-only, no rollback.
2. **`GLC Inventory Posting Setup Check`** — validates the Item Posting Group × Location
   matrix. Read-only.
3. **`GLC Bin Setup Check`** — for bin-mandatory locations, validates bin records exist.
   Read-only.

---

## Check 1: Location Classification

### What to validate

Count and report locations by type. For each classification bucket, emit a
`CacheResult()` with the count. If any bucket has locations with inconsistent flags
(e.g., `Directed Put-away and Pick = true` but `Bin Mandatory = false` — which BC
normally prevents but data migrations can produce), emit a `CacheWarning()`.

**Classification logic:**

```
Directed Put-away and Pick = true  → Full WMS
Require Receive OR Require Ship = true (and not WMS) → Warehouse documents
Bin Mandatory = true (and not above) → Bin-only
Otherwise → Basic
In-Transit → Separate count (not validated by inventory checks)
```

Report example:
- `"3 basic locations, 2 bin-only locations, 1 warehouse-document location, 0 WMS locations, 1 in-transit location."`

### Parameters

None. This check is always informational.

### New enum value

Add `LocationClassificationCheck` to `CheckType.Enum.al`.

---

## Check 2: Inventory Posting Setup

### What to validate

For every `Inventory Posting Group` code found on unblocked `Item` records, and for
every non-transit, non-WMS `Location`:

- An `Inventory Posting Setup` record exists for that combination
- `Inventory Account` is not blank

### Hints

- Collect distinct Inventory Posting Group codes: iterate `Item` with
  `SetRange(Blocked, false)`, accumulate unique `Inventory Posting Group` values into
  a `List of [Code[20]]`.
- Collect locations: iterate `Location` with `SetRange("Use As In-Transit", false)` and
  `SetRange("Directed Put-away and Pick", false)`.
- For each combination, `InventoryPostingSetup.Get(LocationCode, InvPostingGroup)`.
  Missing = `CacheError()`. Blank `Inventory Account` = `CacheError()`.
- Report successes as a summary count (`"42 of 42 combinations have Inventory Account set."`)
  rather than 42 individual success messages.
- `Code1` parameter: optional location filter to scope the check to one location.

### New enum value

Add `InventoryPostingSetupCheck` to `CheckType.Enum.al`.

---

## Check 3: Bin Setup

### What to validate

For every location where `Bin Mandatory = true` and `Directed Put-away and Pick = false`:

- At least one `Bin` record exists for that location
- At least one `Bin Content` record exists linking an item to a bin at that location
  (optional — use `Boolean1` to enable this deeper check)

### Hints

- `Bin.SetRange("Location Code", Location.Code)` — count bins. Zero bins at a
  bin-mandatory location = `CacheError()`.
- `Bin Content` — `SetRange("Location Code", ...)`. Existence check only — you are
  not validating which items are in which bins, just that some bin content has been set up.
- `Boolean1 = true` enables the bin content check; `false` (default) only checks for
  bin existence.

### New enum value

Add `BinSetupCheck` to `CheckType.Enum.al`.

---

## New Check Area Enum Value

Add `Inventory` to `src/Enums/CheckArea.Enum.al`. All three checks use this area.

---

## Module Installer

Create `src/Checks/Inventory/GLCInventoryModuleInstaller.Codeunit.al`.

Category: `'Inventory and Warehouse Readiness'`, order 50.

Subcategories and steps:
- `'Location Setup'` → LocationClassificationCheck
- `'Inventory Posting Setup'` → InventoryPostingSetupCheck + parameters
- `'Bin Setup'` → BinSetupCheck + parameters (Boolean1 label: `'Check Bin Content'`,
  `'Also verify that Bin Content records exist for items at bin-mandatory locations.'`)

---

## Your PR Must Include

- [ ] Three check codeunits in `src/Checks/Inventory/`
- [ ] `src/Checks/Inventory/GLCInventoryModuleInstaller.Codeunit.al`
- [ ] `src/Enums/CheckArea.Enum.al` — new `Inventory` value
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch11-inventory-setup/03-your-notes.md`

---

## Success Criteria

- Classification check correctly identifies each location type for a company with
  mixed location configurations.
- Posting setup check catches the specific Item Posting Group × Location combination
  that is missing, not just "something is missing."
- Bin setup check distinguishes between "no bins" and "bins exist but no bin content."
