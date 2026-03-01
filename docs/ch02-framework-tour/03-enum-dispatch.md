# 03 — Enum Dispatch

**Files to open:** `src/Enums/CheckType.Enum.al`, `src/Core/CheckRunner.Codeunit.al`
(specifically the `RunStep` procedure)

---

## The Problem Enum Dispatch Solves

The runner needs to call the correct check for each test step. The test step record has a
`Check Type` field. How does the runner go from "the Check Type is `CustomerBlockCount`"
to "call `RunWithWrite()` on `GLC Customer Block Check`"?

The old approach (visible in the `GoLiveChecklisting` reference repo) was a `Codeunit.Run()`
call using a stored integer ID:

```al
// Old pattern — don't do this
Codeunit.Run(GLCTestStep."Check Codeunit Id");
```

This has problems:
- **No compile-time safety.** If you mistype the ID or delete the codeunit, it fails at runtime.
- **No contract enforcement.** There is nothing stopping you from pointing to a codeunit that
  doesn't have a `RunWithWrite()` method.
- **No discoverability.** Reading the code, you cannot tell what codeunits are valid choices.
- **Hard to extend.** A partner adding a new check type would need to communicate their codeunit
  ID to the runner code — there is no clean extension point.

---

## How Enum Dispatch Works

Open `CheckType.Enum.al`:

```al
enum 76000 "GLC Check Type" implements "IGLCCheck"
{
    Extensible = true;

    value(0; None)
    {
        Caption = 'None';
        Implementation = "IGLCCheck" = "GLC No Check";
    }
    value(20; CustomerBlockCount)
    {
        Caption = 'Customer Block Count';
        Implementation = "IGLCCheck" = "GLC Customer Block Check";
    }
    // ...
}
```

Two things are happening here:

1. **The enum implements the interface.** `enum 76000 "GLC Check Type" implements "IGLCCheck"`
   means every value of this enum can be used as an `IGLCCheck`. The compiler verifies that
   every `Implementation` binding points to a codeunit that actually implements `IGLCCheck`.

2. **Each value names its implementation.** `Implementation = "IGLCCheck" = "GLC Customer Block Check"`
   is the binding — when you call an interface method on the value `CustomerBlockCount`, AL
   dispatches to `GLC Customer Block Check`.

Now look at `RunStep()` in `CheckRunner.Codeunit.al`:

```al
Check := GLCTestStep."Check Type";

if Check.RequiresRollback() then
    Check.RunRollback(Params)
else
    Check.RunWithWrite(Params);
```

`GLCTestStep."Check Type"` is of type `Enum "GLC Check Type"`. Because that enum implements
`IGLCCheck`, you can assign it directly to a variable of type `Interface "IGLCCheck"`.
From that point, calling `Check.RunWithWrite(Params)` dispatches to whichever codeunit is
bound to that enum value — with no switch, no case, no integer IDs anywhere.

The runner knows nothing about `GLC Customer Block Check`. It only knows about `IGLCCheck`.
The enum is the lookup table that connects the two.

---

## Extensibility

The enum is declared `Extensible = true`. This means a partner or module author can add
new values via an **enum extension object** without modifying this file:

```al
// In a separate extension (not this repo — just an example)
enumextension 77001 "My Checks Ext" extends "GLC Check Type"
{
    value(1000; MyVendorCheck)
    {
        Caption = 'Vendor Payment Terms Check';
        Implementation = "IGLCCheck" = "My Vendor Payment Terms Check";
    }
}
```

Their new check integrates completely with the existing runner, result display, and
permission set — no changes to the framework required.

For the junior developer working in this repo, the process is simpler: add a new value
directly to `CheckType.Enum.al`. Use a value in the 1000+ range to avoid collisions with
framework values (0, 10, 20, 30, 40) and leave gaps for future additions.

---

## The Check Area Enum

`CheckArea.Enum.al` works the same way but doesn't implement an interface — it is just
a grouping enum used for display and organisation. It is also `Extensible = true`.

When you add a check for a new area of BC that doesn't have an existing enum value (say,
Warehouse or Payroll), you add a new value to `CheckArea.Enum.al` as part of your PR.

---

## Key Takeaway

`GLC Check Type` is an enum that implements `IGLCCheck`. Each value binds to one
implementing codeunit. The runner assigns the step's `Check Type` field to an
`IGLCCheck` variable and calls interface methods — no IDs, no switch statements,
compiler-verified dispatch. `Extensible = true` means new check types can be added
without touching framework code.
