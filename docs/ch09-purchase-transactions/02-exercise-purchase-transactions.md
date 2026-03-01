# 02 — Exercise: Purchase Transaction Checks

## What You Will Produce

Two transactional check codeunits extending the Purchasing module from Chapter 6:

1. **`GLC Purch GL Invoice Check`** — posts a G/L purchase invoice per vendor, rolls back.
2. **`GLC Purch Order Check`** — posts a purchase order + receipt per vendor × item, rolls back.

The structure mirrors Chapter 7 exactly. The differences are in the tables and codeunits
used, and in the purchase-specific fields that must be set.

---

## Check 1: Purchase G/L Invoice

### What to validate

For each unblocked vendor (filtered by `Code1`), create a `Purchase Header` with
`Document Type = Invoice` and one `Purchase Line` with `Type = "G/L Account"`.
Post using `Purch.-Post`. Roll back.

### Required fields (in addition to the sales invoice equivalents)

- `Purchase Header`.`Vendor Invoice No.` = `'GLC-TEST'`
- `Purchase Line`.`Direct Unit Cost` instead of `Unit Price`
- `Purchase Header.Invoice := true` before posting

### Parameters

Same as the sales G/L invoice check: `Code1` (vendor filter), `Code2` (G/L account),
`Date1` (posting date).

### New enum value

Add `PurchGLInvoiceCheck` (value 150) to `CheckType.Enum.al`.

---

## Check 2: Purchase Order + Receipt

### What to validate

For each vendor × item combination (scoped by `Code1` / `Code2`), create a
`Purchase Header` with `Document Type = Order`, add one `Purchase Line` with `Type = Item`.
Post only the receipt (`Receive := true`, `Invoice := false`). Roll back.

### Hints

- Set `Purchase Header.Receive := true` and `Purchase Header.Invoice := false` — you
  are testing receipt posting only, not invoice matching.
- `Vendor Invoice No.` is not required for receipt-only posting (no invoice is created),
  but set it anyway to avoid configuration-dependent failures.
- `Purchase Line`.`Quantity` must be positive. `Direct Unit Cost` can be 0 for a receipt
  test — you are testing the warehouse and item posting chains, not financials.
- Same `[TryFunction]` pattern as the sales order check.

### Parameters

- `Code1` — vendor filter.
- `Code2` — item filter.
- `Date1` — posting date.

### New enum value

Add `PurchOrderCheck` (value 160) to `CheckType.Enum.al`.

---

## Module Installer Changes

Add the two new subcategories to the Purchasing module installer:
- `'Vendors — G/L Invoicing'` → PurchGLInvoiceCheck
- `'Vendors — Item Orders'` → PurchOrderCheck

These are new subcategories — the Purchasing installer from Chapter 6 did not create
placeholders for these. Add them in the installer.

---

## Your PR Must Include

- [ ] Two check codeunits in `src/Checks/Purchasing/`
- [ ] Updated Purchasing module installer
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch09-purchase-transactions/03-your-notes.md`

---

## Success Criteria

- Purchase G/L invoice check catches `Purch. Account` blank in `General Posting Setup`
  as a distinct error from `Payables Account` blank in `Vendor Posting Group`.
- Receipt check rolls back without leaving `Item Ledger Entry` records with `GLC-TEST`
  document numbers.
- Running both the sales (Ch07) and purchase (Ch09) transaction checks against the same
  company reveals any asymmetric posting setup gaps.
