# 01 — Scenario: The Purchase Side of the Same Coin

## Why Purchase Posting Needs Its Own Validation

A common assumption: if sales posting works, purchase posting works. The posting groups
are configured, the G/L accounts are set up, everything was tested during implementation.

In practice, sales and purchase posting are independent chains through the setup tables:

- **Sales** uses `Customer Posting Group` → `Receivables Account`
- **Purchase** uses `Vendor Posting Group` → `Payables Account`
- Both use `General Posting Setup`, but different fields: `Sales Account` vs `Purch. Account`
- Both use `VAT Posting Setup`, but a company may have tested one direction and not the other

A consultant who validated sales transactions thoroughly but rushed through purchase
testing will discover purchase failures after go-live — usually on the first vendor invoice
for an item that uses a Gen. Prod. Posting Group that exists in the sales setup but was
never added to the purchase setup.

## The Purchase Document Flow

```
Purchase Quote (optional)
  ↓ Make Order
Purchase Order
  ↓ Post Receipt    (creates Purchase Receipt + Item Ledger Entries)
  ↓ Post Invoice    (creates Purchase Invoice + G/L Entries + Vendor Ledger Entry)
```

The direct path — **Purchase Invoice** — combines receipt and invoicing.

The purchase flow differs from sales in one important way: **three-way matching**.
In many BC implementations, purchase invoices are matched to purchase orders before
posting. If `Purchase & Payables Setup` has `Invoice Matching` enabled, a purchase
invoice may require a corresponding receipt. Your transactional check should avoid
triggering this by setting the appropriate header flags.

## Tables and Codeunits

**`Purchase Header`** — `Document Type`, `Buy-from Vendor No.`, `Posting Date`,
`Vendor Invoice No.` (required on most purchase invoices — use `'GLC-TEST'`).

**`Purchase Line`** — `Document Type`, `Document No.`, `Line No.`, `Type`, `No.`,
`Quantity`, `Direct Unit Cost`.

**`Purch.-Post`** (Codeunit) — the purchase posting codeunit. Called via
`PurchPost.Run(PurchHeader)`. Set `PurchHeader.Invoice := true` and/or
`PurchHeader.Receive := true` before calling.

## Key Difference from Sales

**`Vendor Invoice No.`** is mandatory on most purchase invoices by default (controlled by
`Purchase & Payables Setup`.`Ext. Doc. No. Mandatory`). Always set it to `'GLC-TEST'`
when creating test invoices — otherwise the posting will fail with a field-validation
error before it even reaches the posting group checks.
