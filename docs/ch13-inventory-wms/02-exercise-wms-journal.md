# 02 — Exercise: WMS Validation Checks

## What You Will Produce

Two check codeunits extending the Inventory module from Chapter 11:

1. **`GLC WMS Setup Check`** — read-only: validates WMS foundational setup at each
   Directed Put-away and Pick location.
2. **`GLC WMS Journal Check`** — transactional: posts a warehouse journal adjustment
   at each WMS location and rolls back.

---

## Check 1: WMS Setup Validation

### What to validate

For each location where `Directed Put-away and Pick = true`:

| What to check | Error condition |
|---------------|----------------|
| Zone records exist | `Zone.SetRange("Location Code", ...)` — zero records |
| Each zone has a `Bin Type Code` | Zone with blank `Bin Type Code` |
| Bin records exist in at least one zone | `Bin.SetRange("Location Code", ...)` — zero records |
| A `Warehouse Employee` record exists for **any** user at this location | `Warehouse Employee` table, filtered by location |
| `Warehouse Setup`.`Whse. Receipt Nos.` is set | Required for inbound warehouse documents |
| `Warehouse Setup`.`Whse. Shipment Nos.` is set | Required for outbound warehouse documents |

### Warehouse Employee note

The framework runs as a specific BC user. A `Warehouse Employee` record must exist for
that user at the WMS location, otherwise warehouse journal posting will fail. The setup
check should verify that *at least one* warehouse employee is configured at the location
and warn if the current user is not in the list. Use `UserId()` to get the current user.

### Parameters

None required. All WMS locations are always checked.

### New enum value

Add `WMSSetupCheck` to `CheckType.Enum.al`.

---

## Check 2: Warehouse Journal Post Check

### What to validate

For each WMS location, for each unblocked item that has a `Bin Content` record at that
location, create a `Warehouse Journal Line` and attempt to register it.

This is the hardest posting call in the repo. Work through it step by step.

### Initialising a Warehouse Journal Line

```al
// 1. Find or get the warehouse journal template and batch
WhseJnlTemplate.SetRange(Type, WhseJnlTemplate.Type::Item);
WhseJnlTemplate.FindFirst();

WhseJnlBatch.SetRange("Journal Template Name", WhseJnlTemplate.Name);
WhseJnlBatch.SetRange("Location Code", Location.Code);
if not WhseJnlBatch.FindFirst() then begin
    ResultHandler.CacheError(StrSubstNo(
        'WMS location %1: No warehouse journal batch configured.', Location.Code));
    continue;
end;

// 2. Find a bin with content for this item
BinContent.SetRange("Location Code", Location.Code);
BinContent.SetRange("Item No.", Item."No.");
if not BinContent.FindFirst() then begin
    ResultHandler.CacheWarning(StrSubstNo(
        'Item %1 / Location %2: No bin content record. Skipping.', Item."No.", Location.Code));
    continue;
end;

// 3. Create the journal line
WhseJnlLine.Init();
WhseJnlLine.Validate("Journal Template Name", WhseJnlTemplate.Name);
WhseJnlLine.Validate(Name, WhseJnlBatch.Name);
WhseJnlLine.Validate("Location Code", Location.Code);
WhseJnlLine.Validate("Bin Code", BinContent."Bin Code");
WhseJnlLine.Validate("Zone Code", BinContent."Zone Code");
WhseJnlLine.Validate("Item No.", Item."No.");
WhseJnlLine.Validate("Entry Type", WhseJnlLine."Entry Type"::"Positive Adjmt.");
WhseJnlLine.Validate(Quantity, 1);
WhseJnlLine."Registering Date" := WorkDate();
```

### Posting the warehouse journal

The posting codeunit is `Codeunit "Whse. Jnl.-Register Line"`. Use a `[TryFunction]`
wrapper:

```al
[TryFunction]
local procedure TryRegisterWhseJnlLine(var WhseJnlLine: Record "Warehouse Journal Line")
var
    WhseJnlRegisterLine: Codeunit "Whse. Jnl.-Register Line";
begin
    WhseJnlRegisterLine.Run(WhseJnlLine);
end;
```

### RequiresRollback

`true`. Warehouse journal posting creates `Warehouse Entry` records that must be rolled back.

### Parameters

- `Code1` — location filter.
- `Code2` — item filter (limit the item × location matrix for performance).

### New enum value

Add `WMSJournalCheck` to `CheckType.Enum.al`.

---

## What to Expect

This check will likely fail on the first attempt in your sandbox. Common reasons:

- **No warehouse journal batch for the location** — must be created manually in BC
  before the check can run.
- **No bin content records** — items have not been assigned to bins at the WMS location.
- **Current user not a warehouse employee** — add yourself to `Warehouse Employee` first.
- **Zone or bin type missing** — the setup check (Check 1) should catch this.

Each of these is a real go-live blocker. Document in your notes what failed, why, and
what you had to configure to make the check pass. That documentation is the most valuable
output of this chapter.

---

## Module Installer Changes

Add to the Inventory module installer:
- `'WMS Locations — Zone and Bin Setup'` → WMSSetupCheck
- `'WMS Locations — Warehouse Journal'` → WMSJournalCheck + parameters

---

## Your PR Must Include

- [ ] Two check codeunits in `src/Checks/Inventory/`
- [ ] Updated Inventory module installer
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch13-inventory-wms/03-your-notes.md`
  — this is the most important write-up in the repo. Document every failure you hit,
  every table you had to configure, and the full dependency chain for WMS journal posting.

---

## Success Criteria

- Setup check correctly identifies WMS locations missing zones, bin types, or warehouse
  employees — and produces specific, actionable error messages.
- Journal check rolls back cleanly — no `Warehouse Entry` records with entry type
  `Positive Adjmt.` and quantity 1 remain after the check runs.
- A company with no WMS locations produces informational warnings from both checks
  ("No WMS locations found") rather than errors.
