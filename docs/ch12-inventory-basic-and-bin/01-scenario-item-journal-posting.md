# 01 — Scenario: The Bin Mandatory Surprise

## The Most Common Last-Minute Go-Live Blocker

The opening balance item journals are ready. 4,000 lines. Every item, every location,
every quantity. The consultant has been building this journal for two weeks from the
migration data. It is tested and approved.

Three days before go-live, the warehouse manager asks: "Can we track items by bin in
the system?" The consultant enables `Bin Mandatory` on the main warehouse location.

The opening balance journals, which were prepared without bin codes, now fail on every
single line:

> *"Bin Code must have a value in Item Journal Line: Journal Template Name=ITEM,
> Journal Batch Name=DEFAULT, Line No.=10000."*

4,000 lines. Every one invalid. The journal cannot be posted.

This is the most common inventory go-live blocker and it is almost always discovered
at the worst possible time: late at night, during the final data migration run, with
go-live scheduled for the next morning. The `ItemPosAdjCheck` reference implementation
(which this chapter extends) was written specifically because of this scenario.

## Why the Reference Check Is Incomplete

The existing `ItemPosAdjCheck` in `src/Checks/Items/ItemPosAdjCheck.Codeunit.al`
handles basic locations (no bins). It explicitly filters them out:

```al
Location.SetRange("Directed Put-away and Pick", false);
Location.SetRange("Use As In-Transit", false);
```

This covers the non-WMS case but does **not** distinguish between basic locations
(no bins needed) and bin-mandatory locations (bin code required). For a company with
bin-mandatory locations, the reference check produces false confidence — it reports
success for a location type it is not actually testing.

## What a Bin-Aware Check Needs

When `Location.Bin Mandatory = true`, an item journal line requires a `Bin Code`.
The bin code must reference a `Bin` record that exists at that location.

The most reliable source for a valid bin code is the `Bin Content` table — if an item
has a default bin at a location, use it. If not, use the first bin at the location.
If no bins exist at all, report the error from Chapter 11's setup check (this check
should not re-run setup validation — it should assert setup is complete and fail fast
if it is not).

## The Item × Location × Bin Triangle

Posting an item journal line at a bin-mandatory location requires:

1. The item exists and is not blocked
2. The location exists and has bins configured
3. A bin exists at that location
4. The `Inventory Posting Setup` for this item's posting group × location is complete

If any of these is missing, the posting will fail. The check should report which link
in the chain broke, not just that posting failed.

## Two Checks or One?

You have a choice in how to structure this:

**Option A: Two separate checks** — one for basic locations (extending or referencing
the existing `ItemPosAdjCheck`), one for bin-mandatory locations. Simple, explicit,
easy to run independently.

**Option B: One unified check** that detects the location type at runtime and applies
the appropriate logic.

Consider the trade-offs (see Chapter 12's `IGLCRecordFilter` notes in `00-intro.md`)
and document your decision in `03-your-notes.md` before writing code.
