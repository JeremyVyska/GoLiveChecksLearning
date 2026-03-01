# 02 — Exercise: G/L Posting Setup Checks

## What You Will Produce

Two new check codeunits, registered in the existing GL module installer:

1. **`GLC Gen. Posting Setup Check`** — validates that every Gen. Bus. × Gen. Prod.
   posting group combination in use has a complete `General Posting Setup` record.
2. **`GLC VAT Posting Setup Check`** — same pattern for `VAT Posting Setup`.

Both checks are read-only. `RequiresRollback()` returns `false`.

---

## Check 1: Gen. Posting Setup Completeness

### What to validate

For each active combination of `Gen. Bus. Posting Group` × `Gen. Prod. Posting Group`
that appears on `Customer`, `Vendor`, or `Item` records:
- A `General Posting Setup` record exists for that combination
- `Sales Account` is not blank (if any customers use this Gen. Bus. group)
- `Purch. Account` is not blank (if any vendors use this Gen. Bus. group)

### Hints

- `Customer` has field `Gen. Bus. Posting Group`. `Item` has `Gen. Prod. Posting Group`.
  You need the combinations that appear together on transactions — collect the distinct
  Gen. Bus. values from customers and vendors, and the distinct Gen. Prod. values from
  items, then check the matrix.
- `General Posting Setup.Get(GenBusPostingGroup, GenProdPostingGroup)` is the lookup.
- Use `CacheError()` for missing or incomplete combinations, including which groups are
  involved in the message.
- `Decimal1` can be used as a parameter: `0 = errors only`, `1 = report all combinations
  checked (verbose)`. Register the label in the installer.

### New enum value

Add `GenPostingSetupCheck` (value 50) to `CheckType.Enum.al` pointing at your codeunit.

---

## Check 2: VAT Posting Setup Completeness

### What to validate

For each `VAT Bus. Posting Group` × `VAT Prod. Posting Group` combination on `Customer`,
`Vendor`, and `Item`:
- A `VAT Posting Setup` record exists
- `VAT Calculation Type` is set (not blank)
- If `VAT Calculation Type = Normal VAT`: `VAT %` is set

### Hints

- `Customer` has `VAT Bus. Posting Group`. `Item` has `VAT Prod. Posting Group`.
- `VAT Posting Setup.Get(VATBusPostingGroup, VATProdPostingGroup)` is the lookup.
- VAT setup varies significantly by country. Your check should report gaps without
  assuming what the correct VAT % is — that is a consultant decision.

### New enum value

Add `VATPostingSetupCheck` (value 60) to `CheckType.Enum.al`.

---

## Module Installer Changes

Open `src/Checks/GeneralLedger/GLModuleInstaller.Codeunit.al`. Add two new subcategories
and steps to the **existing** `General Ledger and Posting Setups` category:

```al
SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'General Posting Setup');
StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId,
    'Validate Gen. Posting Setup Completeness',
    "GLC Check Type"::GenPostingSetupCheck, "GLC Filter Type"::AllInclusive);
// ... GetDefaultParameters + UpsertCheckParameters + UpsertParameterLabel
```

Do the same for the VAT check.

---

## Your PR Must Include

- [ ] `src/Checks/GeneralLedger/GLCGenPostingSetupCheck.Codeunit.al`
- [ ] `src/Checks/GeneralLedger/GLCVATPostingSetupCheck.Codeunit.al`
- [ ] Updated `src/Enums/CheckType.Enum.al` (two new values)
- [ ] Updated `src/Checks/GeneralLedger/GLModuleInstaller.Codeunit.al`
- [ ] `docs/ch03-gl-posting-setups/03-your-notes.md`

---

## Success Criteria

- Running the check against a BC company with deliberate missing posting setup entries
  produces `CacheError()` results naming the specific Gen. Bus. × Gen. Prod. combination.
- Running it against a fully configured company produces only `CacheResult()` entries.
- Reinstalling the extension does not duplicate categories or overwrite parameters.
