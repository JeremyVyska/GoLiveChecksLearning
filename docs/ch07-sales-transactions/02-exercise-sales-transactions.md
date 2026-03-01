# 02 — Exercise: Sales Transaction Checks

## What You Will Produce

Two new check codeunits added to the **existing** `Sales and Customer Readiness` category
(replacing the `None` placeholder steps the Sales module installer already registered):

1. **`GLC Sales GL Invoice Check`** — posts a G/L sales invoice per customer, rolls back.
2. **`GLC Sales Order Check`** — posts a sales order + shipment per customer × item, rolls back.

Both are transactional: `RequiresRollback() = true`.

---

## Check 1: Sales G/L Invoice

### What to validate

For each unblocked customer, create a `Sales Header` with `Document Type = Invoice`
and one `Sales Line` with `Type = "G/L Account"`. Post the invoice. Roll back.

### Minimum required fields

**Sales Header:**
- `Document Type` = `"Sales Header Document Type"::Invoice`
- `Sell-to Customer No.` = customer's `No.`
- `Posting Date` = `Date1` parameter (default: `WorkDate()`)

**Sales Line:**
- `Document Type` = same as header
- `Document No.` = header `No.` (populated after `Header.Insert`)
- `Line No.` = 10000
- `Type` = `"Sales Line Type"::"G/L Account"`
- `No.` = `Code1` parameter (a valid G/L income account)
- `Quantity` = 1
- `Unit Price` = 1 (or `Decimal1` if set; default 1)

Post using: `SalesPost.Run(SalesHeader)` after setting `SalesHeader.Invoice := true`.
Wrap in a `[TryFunction]`.

### Parameters

- `Code1` — G/L Account No. to use on the sales line. Required. Label: `'G/L Account No.'`
- `Date1` — posting date. Label: `'Posting Date'`, default `WorkDate()`.

### New enum value

Add `SalesGLInvoiceCheck` (value 110) to `CheckType.Enum.al`.

---

## Check 2: Sales Order + Shipment

### What to validate

For each unblocked customer × unblocked item combination (limited by filter parameters),
create a `Sales Header` with `Document Type = Order`, add one `Sales Line` with
`Type = Item`, post the shipment (`Ship = true`, `Invoice = false`). Roll back.

### Hints

- This check can be expensive on large datasets. Use `Code1` as a customer filter
  (standard BC filter syntax via `Customer.SetFilter("No.", Params.Code1)`) and `Code2`
  as an item filter. If both are blank, test one customer × one item (the first found).
  Document this scoping decision clearly in the result text.
- `Sales Header` with `Document Type = Order` requires `Ship-to` fields to be resolved.
  Calling `SalesHeader.Validate("Sell-to Customer No.", ...)` populates defaults.
- After inserting the header, call `SalesLine.Validate("Document No.", SalesHeader."No.")`
  before setting other line fields.
- Set `SalesHeader.Ship := true; SalesHeader.Invoice := false;` before posting — you
  only want to test the shipment, not generate an invoice entry.
- The `[TryFunction]` wrapper is essential here. Warehouse-routing failures, location
  misconfigurations, and posting group gaps will all surface as errors from `Sales-Post`.

### Parameters

- `Code1` — customer filter (e.g., `'C00001'` or `'C00001|C00002'`). Blank = first found.
- `Code2` — item filter. Blank = first found.
- `Date1` — posting date.

### New enum value

Add `SalesOrderCheck` (value 120) to `CheckType.Enum.al`.

---

## Module Installer Changes

Open `src/Checks/Sales/SalesModuleInstaller.Codeunit.al`. The subcategories
`'Customers — G/L Invoicing'` and `'Customers — Item Orders'` already exist as
placeholder steps with `"GLC Check Type"::None`. Update those steps to use your
new enum values. Do **not** create new subcategories — replace the placeholders.

> **Important:** `UpsertTestStep()` finds an existing step by Description and returns
> its Id without modifying it. To change the `Check Type` on an existing step, you will
> need to find the record and update it directly — or change the installer logic to
> handle this. Consider which approach is cleaner and document your choice.

---

## Your PR Must Include

- [ ] Two check codeunits in `src/Checks/Sales/`
- [ ] Updated `SalesModuleInstaller.Codeunit.al`
- [ ] Updated `CheckType.Enum.al`
- [ ] `docs/ch07-sales-transactions/03-your-notes.md`

---

## Success Criteria

- G/L invoice check reports a specific customer + error for any customer with missing
  posting setup, rather than stopping at the first failure.
- Shipment check correctly distinguishes between a `Sales-Post` failure (posting
  setup gap) and a warehouse routing failure (location misconfiguration).
- No `GLC-TEST` document numbers appear in `Sales Invoice Header` or
  `Sales Shipment Header` after the check runs — the rollback is clean.
- The placeholder steps in the Sales category are replaced, not duplicated.
