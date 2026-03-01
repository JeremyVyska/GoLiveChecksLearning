# 02 — Exercise: Item Journal Checks for Basic and Bin Locations

## What You Will Produce

One or two transactional check codeunits extending the Inventory module from Chapter 11.
The split (one unified vs two separate) is your architectural decision.

At minimum:

- **Basic location check** — posts a positive adjustment for each unblocked item at each
  basic location (no bins). You may extend/reference the existing `ItemPosAdjCheck` or
  write a new one.
- **Bin-mandatory location check** — posts a positive adjustment for each unblocked item
  at each bin-mandatory (non-WMS) location, supplying a valid bin code.

Both are transactional: `RequiresRollback() = true`.

---

## Basic Location Check

The existing `ItemPosAdjCheck` already does this. Your task:

1. Read and understand `ItemPosAdjCheck.Codeunit.al` fully — it is the most important
   reference implementation in the repo.
2. Decide: extend it to add bin awareness, or write a separate check that handles only
   basic locations with a tighter scope. Document the decision.
3. Register it in the Inventory module installer.

If you write a separate check, use the same `[TryFunction] TryPostLine()` pattern.
Do not replicate the WMS filter (`Directed Put-away and Pick = false`) — add an
additional filter for `Bin Mandatory = false` to scope it explicitly to basic locations.

---

## Bin-Mandatory Location Check

### What to validate

For each location where `Bin Mandatory = true` and `Directed Put-away and Pick = false`:
  For each unblocked item:
    - Find a valid bin code for this item at this location
    - Create an `Item Journal Line` with the bin code set
    - Attempt `ItemJnlPostLine.RunWithCheck()`
    - Roll back
    - Report result

### Finding a valid bin code

```al
// Option 1: Use Bin Content (item has been put away at this bin before)
BinContent.SetRange("Location Code", Location.Code);
BinContent.SetRange("Item No.", Item."No.");
if BinContent.FindFirst() then
    BinCode := BinContent."Bin Code"
else begin
    // Option 2: Use first available bin at location
    Bin.SetRange("Location Code", Location.Code);
    if Bin.FindFirst() then
        BinCode := Bin.Code
    else begin
        ResultHandler.CacheError(StrSubstNo(
            'Location %1: Bin Mandatory but no bins configured.',
            Location.Code));
        continue; // skip to next location
    end;
end;
```

### Parameters

- `Code1` — location filter (limit to specific location codes).
- `Code2` — item filter.
- `Boolean1` — if `true`, require `Bin Content` record (strict mode); if `false`,
  fall back to any bin (permissive mode). Default `false`.

### New enum value(s)

Add values to `CheckType.Enum.al` for whichever new codeunits you create.

---

## Using `GLC Filter Type`

This chapter is the intended home for the `IGLCRecordFilter` interface. The `Filter Type`
and `Filter Text` fields on `GLC Check Parameters` let a consultant scope a check to
specific location codes without modifying the check code.

For example, setting `Filter Type = PKFilter` and `Filter Text = 'MAIN|EAST'` on the
bin-mandatory check should limit it to those two locations. Look at how `GLC Filter PK`
and `GLC Filter Complex` are implemented in `src/Filters/`. Then, in your check's
`RunWithWrite()`, use the filter:

```al
RecRef.Open(Database::Location);
FilterType := Params."Filter Type";
Filter := FilterType;  // assigns the enum value to IGLCRecordFilter variable
Filter.ApplyFilter(RecRef, Params."Filter Text");
// now iterate RecRef instead of Location directly
```

This is optional — implement it if you want to explore the filter interface. Document
whether you used it and why in your notes.

---

## Module Installer Changes

Add the new steps to the Inventory module installer under:
- `'Basic Locations — Item Journal'`
- `'Bin Locations — Item Journal'`

---

## Your PR Must Include

- [ ] One or two check codeunits in `src/Checks/Inventory/`
- [ ] Updated Inventory module installer
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch12-inventory-basic-and-bin/03-your-notes.md`
  — include the one-vs-two check decision and rationale, and whether you implemented
  the `IGLCRecordFilter` integration

---

## Success Criteria

- Bin-mandatory check fails with a specific, actionable error when a location has
  `Bin Mandatory = true` but no bins configured.
- Bin-mandatory check succeeds and rolls back cleanly when bins exist and are correctly
  configured.
- Basic location check and bin-mandatory check do not overlap — each location is tested
  by exactly one check.
