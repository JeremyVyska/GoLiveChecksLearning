# 01 — The Data Model

**Files to open:** `src/Tables/` (all files), `src/Pages/RoleCenter/Cue.Table.al`

---

## The Hierarchy

All persistent state in GoLive Checks flows through a four-level hierarchy:

```
GLC Category
  └── GLC Subcategory  (many per category)
        └── GLC Test Step  (many per subcategory)
              └── GLC Test Result  (many per step, replaced on every run)
```

A **Category** is a broad functional area — "Sales and Customer Readiness",
"Items and Inventory Readiness". It is registered by a module installer.

A **Subcategory** groups related checks within a category — "Customer Counts
(Blocked / Unblocked)", "Customer Posting Groups". One category has many subcategories.

A **Test Step** is one specific check — "Validate Customer Counts". It has a `Check Type`
(enum) that points to the implementing codeunit, and a `Last Run Date` / `Last Run Success`
that are updated every time it runs.

A **Test Result** is one line of output from a check run — "Unblocked customer count
correct: 247." or "Expected 247 unblocked customers, found 249." Every run deletes the
previous results and writes fresh ones.

Notice that `GLC Test Result` has a composite key: `Category Id + Subcategory Id +
Test Step Id + Id`. The first three fields locate which step produced the result.
The `Id` is sequential within that step (1, 2, 3...).

---

## The Two Supporting Tables

Two additional tables sit alongside the hierarchy:

**`GLC Check Parameters`** — One record per test step, keyed by
`Category Id + Subcategory Id + Test Step Id`. Stores the typed parameter slots
that configure a check: `Decimal1`–`Decimal10`, `Code1`–`Code4`, `Boolean1`–`Boolean5`,
`Date1`–`Date2`, plus `Filter Type` and `Filter Text`. These are created at install time
with default values from `Check.GetDefaultParameters()`, and edited by the consultant
before running.

**`GLC Parameter Label`** — One record per slot per check type, keyed by
`Check Type + Parameter Slot` (e.g., `CustomerBlockCount + 'Decimal1'`). Stores a
human-readable label, description, and required flag. This table is what tells the
consultant "Decimal1 means Expected Unblocked Customers" — without it, the Parameters
Card would just show an unlabelled number field.

---

## FlowFields

Several fields in the hierarchy are `FlowField` — they are calculated on demand, not
stored. Look at `Category.Table.al`: `Successes`, `Failures`, and `Warnings` are FlowFields
counting results across all steps in that category. Same pattern in `Subcategory.Table.al`.

FlowFields are read-only and require `CalcFields()` before you can access their value.
The pages call `Rec.CalcFields(Successes, Failures)` in `OnAfterGetRecord` to populate
them for display.

---

## What Happens During a Run

Trace this scenario: consultant clicks **Run All Checks**.

1. `GLC Check Runner` is invoked. It first calls `DeletePriorResults(0, 0)` — deletes
   *all* existing `GLC Test Result` records (the 0, 0 means no filter; all are cleared).

2. Runner iterates every `GLC Category`, then every `GLC Subcategory`, then every
   `GLC Test Step`.

3. For each step, it loads the `GLC Check Parameters` record for that step.

4. It runs the check. The check writes to `GLC Result Handler` (in-memory — more on this
   in `05-the-rollback-flow.md`).

5. After the check finishes, runner reads from `GLC Result Handler` and inserts
   `GLC Test Result` records — one per result/warning/error text.

6. Runner updates the step's `Last Run Date` and `Last Run Success` fields.

7. Runner updates the subcategory's `Last Run Date`.

After the run, the Category and Subcategory FlowFields recalculate on the next page load
to reflect the new results.

---

## The Cue Table

`Cue.Table.al` (in `src/Pages/RoleCenter/`) is a singleton table — it has a single record
with a blank primary key. All its meaningful fields are FlowFields that aggregate counts
across the whole framework:

- `Total Checks` — count of all `GLC Test Step` records
- `Passing Checks` — steps where `Last Run Success = true`
- `Failing Checks` — steps where `Last Run Success = false`
- `Total Failures` — count of `GLC Test Result` records with type = Failure
- `Total Warnings` — count with type = Warning

This is what powers the dashboard cues on the Role Center. The Activities page creates
the singleton record if it does not exist, then calls `CalcFields` on all five.

---

## Key Takeaway

The data model is a hierarchy with two supporting tables. Every run replaces results at
the bottom of the hierarchy. Parameters and labels sit alongside the hierarchy and
configure each step. The Cue table is a purely aggregate view used for the dashboard.

When you write a new check module, your module installer creates the Category/Subcategory/
Step records and seeds the Parameters record. Your check codeunit writes to the Result
records (indirectly, via `GLC Result Handler`). You never write to the hierarchy tables
directly from a check.
