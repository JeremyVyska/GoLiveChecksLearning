# 02 — Exercise: Vendor Module

## What You Will Produce

A new `Purchasing and Vendor Readiness` category with three check codeunits.

---

## The Checks

**1. Vendor Block Count** — same pattern as `GLC Customer Block Check`. Validate actual
blocked vs unblocked vendor counts against expected values in `Decimal1` and `Decimal2`.
`RequiresRollback() = false`.

**2. Vendor Posting Group Check** — for every unblocked vendor, verify:
- `Vendor Posting Group` is not blank
- The referenced `Vendor Posting Group` record exists
- `Vendor Posting Group`.`Payables Account` is not blank

**3. Vendor Payment Terms Check** — for every unblocked vendor, verify
`Payment Terms Code` is not blank. Report the count of vendors missing terms, naming
up to 10 in the result text.

---

## What Is Not Provided

Unlike previous chapters, there are no hint sections. You have the reference
implementations in `src/Checks/Sales/` and `src/Checks/GeneralLedger/`, you have the
scenario document, and you have the framework patterns from Chapter 2.

Use those. Do not ask Copilot to generate the checks for you — ask it to explain BC
table relationships and field names if you are unsure, then write the code yourself.

---

## Decisions You Need to Make

Before writing code, answer these in your `03-your-notes.md`:

1. What enum values will you use? (Pick from the 1000+ range if this is your fork;
   use the next available value in the main repo's sequence otherwise.)
2. Should Vendor Payment Terms be a new check or reuse the check from Chapter 4 with
   a different parameter? What are the trade-offs of each approach?
3. The `Vendor Posting Group` check is structurally the same as a Bank Account setup
   check — a chain of references. Is there a useful abstraction here, or is it cleaner
   to keep the two checks separate?

---

## New Check Area Enum Value

Add `Purchasing` to `src/Enums/CheckArea.Enum.al`. All three checks use this area.

---

## Your PR Must Include

- [ ] `src/Enums/CheckArea.Enum.al` — new `Purchasing` value
- [ ] Three check codeunits in `src/Checks/Purchasing/`
- [ ] `src/Checks/Purchasing/GLCPurchasingModuleInstaller.Codeunit.al`
- [ ] Updated `src/Enums/CheckType.Enum.al`
- [ ] `docs/ch06-vendors/03-your-notes.md` — including answers to the three decisions above

---

## Success Criteria

- All three checks produce actionable, specific result messages.
- The Purchasing category appears in the correct position in the Categories List.
- The vendor block count check behaves identically to the customer block count check
  when given matching expected values.
- Reinstalling does not overwrite consultant-customised expected counts.
