# 01 — Scenario: The Warehouse That Cannot Move

## When WMS Is On

Full warehouse management — `Directed Put-away and Pick = true` on a location — is the
most operationally complex configuration in standard BC. It replaces the simple item
journal posting path with a structured movement system that requires:

- **Zones** — physical areas of the warehouse (e.g., BULK, PICK, RECEIVE, SHIP)
- **Bin Types** — categories of bins (Receive, Ship, Pick, Put-away) that control
  what kind of movements can happen in which bins
- **Bins** — individual storage locations, each assigned to a zone and a bin type
- **Bin Content** — the record of which items are in which bins
- **Warehouse Employees** — users authorised to process warehouse documents at this location
- **Warehouse Journal Templates and Batches** — the journal infrastructure for adjustments

If any one of these is missing or misconfigured, the warehouse cannot operate. The
failures are not always obvious: a missing bin type on a zone, or a warehouse journal
template with no number series, produces an error only when the first warehouse movement
is attempted — which at a live company is the moment the first truck arrives.

## What Cannot Be Tested Directly

Some WMS failures cannot be caught by a transactional check alone:

**Directed movements.** The directed put-away and pick algorithm assigns items to bins
based on zone rank, bin type, and item ranking rules. If these rules are not configured,
the system assigns bins incorrectly. Validating the algorithm output requires a working
item in a working zone — too complex for a framework check.

**Warehouse document routing.** Whether a purchase order correctly creates a warehouse
receipt at a specific location depends on the full order routing configuration. This is
integration testing, not unit validation.

What *can* be caught: that the foundational setup is complete enough for warehouse
operations to begin.

## The Warehouse Journal

For WMS locations, inventory adjustments go through the **warehouse journal**, not the
item journal. The codeunit is `Codeunit "Whse. Jnl.-Register Line"`. Initialising a
warehouse journal line correctly requires:

**`Warehouse Journal Template`** and **`Warehouse Journal Batch`** — the journal
infrastructure. The template must be of type `Item`. The batch must have a `Location Code`
matching the WMS location.

**`Warehouse Journal Line`** — key fields:
- `Journal Template Name` and `Name` (batch name)
- `Location Code`
- `Zone Code` — must reference a valid zone at the location
- `Bin Code` — must reference a valid bin in that zone
- `Item No.`
- `Qty. (Phys. Inventory)` or `Quantity` depending on journal type
- `Entry Type` — Positive or Negative Adjustment

**`Bin Type`** — each zone must have a `Bin Type Code` set. The bin type controls
allowed movement directions. An adjustment needs a bin type that allows `Put-away` or is
of type `Receive`. Without a configured bin type, the warehouse journal line may validate
but fail during the register operation.

**`Warehouse Employee`** — a `Warehouse Employee` record must exist for the current
user at this location. If it does not, all warehouse document processing and warehouse
journal posting will fail with a permission-style error.

## What You Will Find During Research

The WMS codeunits are among the most complex in BC base app. Before writing this check,
spend time in a configured WMS sandbox tracing what happens when you post a warehouse
journal manually. Note every table that is read or written. Use the BC debugger if you
have access to it.

The most useful tables to understand:
- `Warehouse Journal Line` — the input record
- `Warehouse Entry` — the output (committed inventory movements)
- `Bin Content` — updated when quantities change in a bin
- `Item Ledger Entry` — the item journal equivalent that is eventually created

The `RegisterWhseJnlLine` function in `Codeunit "Warehouse Journal Line"` is your
primary reference for what fields are required.
