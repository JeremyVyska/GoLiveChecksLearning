# 04 — The Runner

**File to open:** `src/Core/CheckRunner.Codeunit.al`

---

## Overview

`GLC Check Runner` is the main orchestrator. It is a regular codeunit (not a TestRunner —
that is a different codeunit, covered in the next section). It is invoked when a consultant
clicks **Run All Checks**, **Run Selected Category**, or **Run Selected Subcategory** in
the UI.

Read the whole file now, then come back and work through the walkthrough below.

---

## The Entry Point: `OnRun()`

```al
trigger OnRun()
var
    GLCCategory: Record "GLC Category";
begin
    DeletePriorResults(0, 0);

    if CategoryIdFilter <> '' then
        GLCCategory.SetFilter(Id, CategoryIdFilter);

    GLCCategory.SetLoadFields(Id);
    GLCCategory.ReadIsolation(IsolationLevel::ReadCommitted);
    if GLCCategory.FindSet() then
        repeat
            RunForCategory(GLCCategory);
        until GLCCategory.Next() < 1;
end;
```

Two things happen before the loop:

**`DeletePriorResults(0, 0)`** — clears all existing `GLC Test Result` records. Passing
`0, 0` means no filter — everything is deleted. This ensures results reflect only the most
recent run. If you are running only a selected category, `DeletePriorResults` is still
called with `0, 0` — so results from *other* categories are also cleared. This is
intentional: a partial run is displayed as a partial result set, not mixed with stale data.

**`CategoryIdFilter`** — a Text variable on the codeunit. If set (by `SetCategoryFilter()`
before the run), it scopes the query to one category. If empty, all categories are included.

---

## The Three-Level Iteration

The runner drills down through three levels:

```
OnRun()
  → RunForCategory(GLCCategory)
      → RunForSubcategory(GLCSubcategory)
          → RunStep(GLCTestStep)
```

Each level reads the next level's records, filtered by parent ID. After all steps in a
subcategory are run, `UpdateSubcategoryRunDate()` stamps today's date on the subcategory.

---

## The Heart: `RunStep()`

```al
local procedure RunStep(var GLCTestStep: Record "GLC Test Step")
var
    Params: Record "GLC Check Parameters";
    ResultHandler: Codeunit "GLC Result Handler";
    Check: Interface "IGLCCheck";
begin
    ResultHandler.ClearData();
    LoadParams(GLCTestStep, Params);

    Check := GLCTestStep."Check Type";

    if Check.RequiresRollback() then
        Check.RunRollback(Params)
    else
        Check.RunWithWrite(Params);

    PersistResults(GLCTestStep);
end;
```

Step by step:

1. **`ResultHandler.ClearData()`** — wipes the in-memory result lists from the previous
   step. `GLC Result Handler` is a SingleInstance codeunit; without this, results from
   one step would bleed into the next.

2. **`LoadParams()`** — fetches the `GLC Check Parameters` record for this step. If one
   doesn't exist (shouldn't happen after a proper install, but defensive), it initialises
   an empty record with the right key fields.

3. **`Check := GLCTestStep."Check Type"`** — this is the enum dispatch. The `Check Type`
   field is `Enum "GLC Check Type"`, which implements `IGLCCheck`. Assigning it to a
   variable of type `Interface "IGLCCheck"` is valid AL and sets up polymorphic dispatch.

4. **`RequiresRollback()` branch** — picks the path. Non-transactional checks go directly
   to `RunWithWrite()`. Transactional checks go through `RunRollback()`, which wraps
   `RunWithWrite()` in a rolled-back transaction (see next section).

5. **`PersistResults()`** — reads from `GLC Result Handler` (still in memory at this point)
   and writes `GLC Test Result` records to the database. Then updates the step's metadata.

---

## `PersistResults()` in Detail

```al
local procedure PersistResults(var GLCTestStep: Record "GLC Test Step")
var
    ResultHandler: Codeunit "GLC Result Handler";
    NextId: Integer;
    ErrorList, ResultList, WarningList : List of [Text];
    ResultText: Text;
begin
    ResultList := ResultHandler.GetResults();
    ErrorList := ResultHandler.GetErrors();
    WarningList := ResultHandler.GetWarnings();

    NextId := 1;
    foreach ResultText in ResultList do begin
        InsertResult(GLCTestStep, NextId, "GLC Result Type"::Success, ResultText);
        NextId += 1;
    end;
    // ... same for WarningList and ErrorList

    GLCTestStep.Get(...);
    GLCTestStep.Validate("Last Run Date", Today());
    GLCTestStep.Validate("Last Run Success", ErrorList.Count() = 0);
    GLCTestStep.Modify(true);
end;
```

Notice: `Last Run Success` is `true` only if there are **zero errors**. Warnings do not
make a step fail. A step with only warnings is still considered successful — the consultant
decides what to do with warnings.

Also notice the `Get()` before `Modify()` with `ReadIsolation(IsolationLevel::UpdLock)`.
This is the correct BC pattern for updating a record after other work has happened —
re-fetch with an update lock to avoid dirty writes.

---

## Scoped Runs

Two public procedures let callers scope the run before invoking it:

```al
procedure SetCategoryFilter(GLCCategory: Record "GLC Category")
begin
    CategoryIdFilter := GLCCategory.GetFilter(Id);
end;

procedure SetSubcategoryFilter(GLCSubcategory: Record "GLC Subcategory")
begin
    SubcategoryIdFilter := GLCSubcategory.GetFilter(Id);
end;
```

The page actions call these before `GLCCheckRunner.Run()`:

```al
// From CategoriesList.Page.al — Run Selected Category action
GLCCheckRunner.SetCategoryFilter(GLCCategory);
GLCCheckRunner.Run();
```

`GetFilter(Id)` returns the current filter on the `Id` field as a string — which is just
the category's ID value. `OnRun()` then applies it with `SetFilter(Id, CategoryIdFilter)`.

---

## Key Takeaway

The runner is a straightforward orchestrator: clear old results, iterate the hierarchy,
for each step clear the result handler, dispatch to the check, persist results. The only
non-obvious part is the `RequiresRollback()` branch and what happens on the `RunRollback()`
path — which is exactly what the next section explains.
