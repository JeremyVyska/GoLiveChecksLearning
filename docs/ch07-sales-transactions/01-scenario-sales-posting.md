# 01 — Scenario: The First Real Sale

## The Go-Live Moment

The system is live. The first customer calls and places an order. The sales clerk enters
a sales order, adds the items, and clicks Post. One of three things happens:

**It works.** Great. Move on.

**It fails with a posting setup error.** The item's Gen. Prod. Posting Group combined
with the customer's Gen. Bus. Posting Group is missing from General Posting Setup (the
check from Chapter 3 should have caught this). Or the VAT combination is wrong.

**It fails with something nobody expected.** The item is set up for a location that
requires warehouse shipment, but no warehouse shipment was created. The customer has a
`Shipping Agent` that requires a `Shipping Agent Service` code that is blank. The number
series for sales invoices has no available numbers because it was set to end at 99999 and
was exhausted in testing.

This last category — the unexpected failures — is exactly what transactional checks are
for. By actually posting a document and rolling it back, you exercise the entire posting
chain: validation, number series, warehouse routing, posting groups, G/L accounts,
VAT, everything. You discover failures that no static check could find.

## The Sales Document Flow

A sales transaction in BC follows a fixed path:

```
Sales Quote (optional)
  ↓ Make Order
Sales Order
  ↓ Post Shipment     (creates Sales Shipment + Item Ledger Entries)
  ↓ Post Invoice      (creates Sales Invoice + G/L Entries + VAT Entries)
```

Or, more directly: a **Sales Invoice** posted without a preceding order combines shipment
and invoicing in one step.

For go-live validation, two tests cover the main failure modes:

1. **G/L Invoice per customer** — simplest possible sales transaction. Sales header with
   one line pointing to a G/L account (not an item). No warehouse involvement, no item
   posting groups. Tests: customer posting group, VAT, sales G/L account, number series.

2. **Item Sales Order + Shipment per customer** — adds item posting groups, inventory
   posting setup, location setup, warehouse routing. Tests everything the G/L invoice
   tests, plus the inventory layer.

## Tables and Codeunits

**`Sales Header`** — `Document Type`, `Sell-to Customer No.`, `Posting Date`,
`Document No.` (blank = auto-assigned from number series).

**`Sales Line`** — `Document Type`, `Document No.`, `Line No.`, `Type` (G/L Account or
Item), `No.`, `Quantity`, `Unit Price`.

**`Sales-Post`** (Codeunit) — the posting codeunit. Called via
`SalesPost.Run(SalesHeader)`. Before calling, set `SalesHeader.Ship := true` and/or
`SalesHeader.Invoice := true` to control what gets posted.

## The Key Insight About Document-Level Tests

Item journal checks (Chapter 4 reference, Chapter 12) test one item at one location.
Sales document checks test the full customer → item → location → posting group →
VAT → G/L chain in a single post. They are slower (one posting attempt per customer)
but catch integration failures that component-level checks miss.

For large customer lists, the `Code1` filter parameter limits the check to a representative
sample rather than running for every customer.
