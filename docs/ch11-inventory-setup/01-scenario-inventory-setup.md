# 01 — Scenario: The Location Matrix

## Why Inventory Setup Validation Is Different

For every other area in this framework, setup validation has the same shape: find a
required record, check that its key fields are populated, report missing combinations.
Inventory setup validation is more complex because **the right setup depends on which
type of location you are working with.**

A `Bin Code` on an item journal line is required at a bin-mandatory location and will
cause an error at a non-bin location. A `Warehouse Receipt` is required before posting
a purchase receipt at a warehouse-document location, but posting directly from a
purchase order works fine at a basic location. There is no single "correct" inventory
setup — there is a setup that is correct *for the location configuration being used*.

Before you can validate inventory, you need to classify your locations.

## The Four Location Types

**Basic** (`Bin Mandatory = false`, `Require Receive/Ship = false`,
`Directed Put-away and Pick = false`): The simplest case. Item journals post directly.
No bin codes, no warehouse documents. Most small implementations use this.

**Bin-only** (`Bin Mandatory = true`, `Require Receive/Ship = false`,
`Directed Put-away and Pick = false`): Items are tracked by bin, but no warehouse
documents are required. Item journals still post directly, but a `Bin Code` is required
on every line. The most common last-minute go-live misconfiguration: `Bin Mandatory` was
enabled after the opening balance journals were prepared, breaking every journal line.

**Warehouse documents** (`Bin Mandatory = true`, `Require Receive = true` and/or
`Require Ship = true`, `Directed Put-away and Pick = false`): Inbound and/or outbound
movements require warehouse documents (Warehouse Receipt, Warehouse Shipment) before
they can be posted. Direct item journal posting for receipts/shipments is blocked.
Warehouse employees must be assigned. Document number series must be configured.

**Full WMS / Directed Put-away and Pick** (`Directed Put-away and Pick = true`):
Fully managed warehouse. All movements require warehouse documents or warehouse journals.
Item journals are replaced by warehouse journals for adjustments. Zones, bin types,
and bin content records must exist. Covered in Chapter 13.

## What This Chapter Validates (Chapters 11 and 12)

Chapter 11 (this chapter): **setup correctness** — are the locations configured
consistently? Are the required supporting records in place?

Chapter 12: **posting correctness** — can item journals actually post at the configured
locations?

## Tables Involved

**`Location`** — flags: `Bin Mandatory`, `Require Receive`, `Require Ship`,
`Require Put-away`, `Require Pick`, `Directed Put-away and Pick`, `Use As In-Transit`.

**`Inventory Posting Setup`** — one record per `Inventory Posting Group` × `Location Code`
combination. The `Inventory Account` field must be set for each combination in use.
Missing combinations fail silently until the first inventory transaction for that
item/location pair.

**`Bin`** — bin records per location. For bin-mandatory locations, at least one bin must
exist per location for items to be stocked there. The `Default` flag on `Bin Content`
determines which bin is used when none is specified.

**`Warehouse Employee`** — users who can process warehouse documents at a location.
At document-required locations, the user running the check (or the user who will process
documents at go-live) must have a warehouse employee record.

**`Warehouse Setup`** — document number series for warehouse receipts, shipments,
put-aways, picks. All active series must be set before warehouse document processing works.

## The Inventory Posting Group × Location Matrix

This is the most important setup check in this chapter. The `Inventory Posting Setup`
table must contain a record for every combination of `Inventory Posting Group` (from the
`Item` table) × `Location Code` (from `Location`) that will be used in inventory
transactions. A missing combination produces a posting error that names the specific
group and location — but only at transaction time.

Your check needs to find every distinct `Inventory Posting Group` from unblocked items
and every active (non-transit, non-WMS) location, then verify the matrix is complete.
