# 06 — Module Installers

**Files to open:** `src/Core/Installation.Codeunit.al`,
`src/Core/Utilities.Codeunit.al` (Upsert procedures),
`src/Checks/Sales/SalesModuleInstaller.Codeunit.al`

---

## The Registration Problem

The framework tables — `GLC Category`, `GLC Subcategory`, `GLC Test Step`,
`GLC Check Parameters`, `GLC Parameter Label` — are empty when the extension is first
deployed. Something has to populate them. And whatever populates them needs to be
**idempotent**: if the extension is updated or reinstalled, it should not create duplicate
categories or overwrite parameters the consultant has already customised.

The module installer pattern solves this.

---

## The Installation Event

Open `Installation.Codeunit.al`:

```al
codeunit 76000 "GLC Installation"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    begin
        OnInstallGLCChecksPerCompany();
    end;

    [BusinessEvent(false)]
    procedure OnInstallGLCChecksPerCompany()
    begin
    end;
}
```

This is a standard BC Install codeunit. `OnInstallAppPerCompany` fires once per company
when the extension is installed or upgraded. The only thing it does is fire the
`OnInstallGLCChecksPerCompany` business event.

`OnInstallGLCChecksPerCompany` is a **business event** — a published event with an empty
body. Its purpose is purely to be a subscription target. Any codeunit that wants to
register checks subscribes to this event.

---

## The Module Installer

Open `SalesModuleInstaller.Codeunit.al`. It has one procedure:

```al
[EventSubscriber(ObjectType::Codeunit, Codeunit::"GLC Installation",
    'OnInstallGLCChecksPerCompany', '', false, false)]
local procedure Register()
```

The `[EventSubscriber]` attribute wires this procedure to fire whenever
`OnInstallGLCChecksPerCompany` is raised. When the extension installs, the sequence is:

```
Installation.OnInstallAppPerCompany()
  → fires OnInstallGLCChecksPerCompany
    → (all subscribers run)
    → SalesModuleInstaller.Register()
    → GLModuleInstaller.Register()
    → ItemsModuleInstaller.Register()
    → (your future installer runs here too)
```

The order between subscribers is not guaranteed — each installer is independent.

---

## The Upsert Helpers

Inside `Register()`, all work goes through `GLC Utilities` helper procedures. Open
`Utilities.Codeunit.al` and read the Upsert section.

**`UpsertCategory(Description, Order)`** — finds a category by Description. If found,
returns its Id. If not found, creates it with the given Order as its Id and returns that.
The `Order` is also the sort key — use multiples of 10 (10, 20, 30...) to leave room
for insertions.

**`UpsertSubcategory(CategoryId, Description)`** — same pattern. Subcategory Id is
auto-incremented via `FindLast()` in the table's `OnInsert` trigger.

**`UpsertTestStep(CategoryId, SubcategoryId, Description, CheckType, FilterType)`** —
finds a step by Description within the category/subcategory. If found, returns Id. If not,
creates it. Note: does **not** update the CheckType on an existing step. Once installed,
the step's check type is fixed.

**`UpsertCheckParameters(CategoryId, SubcategoryId, StepId, DefaultParams)`** — if a
`GLC Check Parameters` record already exists for this step, **does nothing**. This is
the key preservation behaviour: a consultant who has set `Decimal1 = 247` will not have
that overwritten by a reinstall. If no record exists, it creates one from `DefaultParams`.

**`UpsertParameterLabel(CheckType, Slot, Label, Description, Required)`** — insert or
update the label for a given check type + slot combination. Unlike parameters, labels
*are* updated on reinstall — they are framework metadata, not consultant configuration.

---

## Walking Through the Sales Installer

```al
CategoryId := GLCUtilities.UpsertCategory('Sales and Customer Readiness', 20);
```

Category with description "Sales and Customer Readiness" gets Id = 20 (or returns the
existing Id if it already exists). The number 20 is the sort order on the Categories page.

```al
SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customer Counts (Blocked / Unblocked)');
StepId := GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId,
    'Validate Customer Counts', "GLC Check Type"::CustomerBlockCount,
    "GLC Filter Type"::AllInclusive);
```

One subcategory, one step. The step binds to `CustomerBlockCount` enum value.

```al
Check := "GLC Check Type"::CustomerBlockCount;
Clear(GLCCheckParameters);
Check.GetDefaultParameters(GLCCheckParameters);
GLCUtilities.UpsertCheckParameters(CategoryId, SubcategoryId, StepId, GLCCheckParameters);
```

Get the default parameters from the check itself (so the check owns its own defaults),
then seed them into the database. If a record already exists, this is a no-op.

```al
GLCUtilities.UpsertParameterLabel("GLC Check Type"::CustomerBlockCount, 'Decimal1',
    'Expected Unblocked',
    'Expected number of active (unblocked) customers after migration. Set this before running.',
    true);
```

Register the label for the `Decimal1` slot. The consultant sees "Expected Unblocked"
instead of "Decimal 1" in the Parameters Card. `Required = true` flags this as a
must-fill field.

The bottom of the installer registers **placeholder subcategories** — future assignment
targets with `"GLC Check Type"::None`:

```al
SubcategoryId := GLCUtilities.UpsertSubcategory(CategoryId, 'Customer Posting Groups');
GLCUtilities.UpsertTestStep(CategoryId, SubcategoryId,
    'Validate Customer Posting Groups', "GLC Check Type"::None,
    "GLC Filter Type"::AllInclusive);
```

These show up in the UI as steps with no implementation. When the runner hits one, it
calls `GLC No Check.RunWithWrite()`, which produces a warning and exits. They are
breadcrumbs — "this is where the next check should go."

---

## When You Add a New Module

Your module installer will follow exactly this structure:

1. `UpsertCategory` — pick a Description and an Order
2. For each logical grouping: `UpsertSubcategory` + `UpsertTestStep` with your enum value
3. `GetDefaultParameters` + `UpsertCheckParameters` for any steps with real parameters
4. `UpsertParameterLabel` for each slot your check uses
5. Placeholder steps with `"GLC Check Type"::None` for things you aren't implementing yet

This is where business domain knowledge matters. Choosing the right subcategory structure
— granular enough to be useful, coarse enough to be readable — requires knowing the BC
module you're working in and what a consultant would actually care about at go-live.

---

## Key Takeaway

The module installer subscribes to a business event that fires at install time. It uses
idempotent Upsert helpers to populate the framework tables without duplicating data or
overwriting consultant customisations. Each installer is self-contained — it registers
its own area without touching other areas. Adding your check module means adding one
installer codeunit with this pattern.
