# 05 — The Rollback Flow

**Files to open:** `src/Core/ResultHandler.Codeunit.al`,
`src/Core/ParameterProvider.Codeunit.al`,
`src/Core/TransactionalRunner.Codeunit.al`,
`src/Core/TransactionalTestStub.Codeunit.al`,
`src/Core/Utilities.Codeunit.al` (the `RunInIsolation` procedure),
`src/Checks/Items/ItemPosAdjCheck.Codeunit.al`

---

## Why Rollback Is Needed

Some go-live checks work by *trying to do the real thing* and seeing if it succeeds. The
item positive adjustment check posts an item journal line for every item/location combination
to verify the posting setup is complete. The alternative — statically checking every posting
group combination in every related table — would be a complex spider web of queries that
still might miss edge cases.

Actually posting is more reliable. But you are in a customer's sandbox. You cannot leave
real ledger entries behind. The check needs to post, verify, and then **undo**.

---

## SingleInstance: The Key Mechanism

Before explaining the flow, you need to understand what `SingleInstance` means.

A normal codeunit creates a new instance each time code calls it. Variables are initialised
fresh. When the call returns, the instance is gone.

A `SingleInstance = true` codeunit works differently: BC creates **one** instance per
session and keeps it alive. Variables retain their values between calls. There is no
teardown. The instance outlives any individual procedure call — and crucially, it outlives
**transaction boundaries**.

When a database transaction is rolled back, all database writes made inside that transaction
are undone. But in-memory state — variables in running codeunits, lists held in
SingleInstance codeunits — is **not** part of the transaction. It is not rolled back.

`GLC Result Handler` is a SingleInstance codeunit. It holds three in-memory lists:
`ResultList`, `ErrorList`, `WarningList`. A check calls `CacheResult()` / `CacheError()`
during execution. If the transaction rolls back, the database writes (journal entries,
ledger entries) are undone. The lists in `GLC Result Handler` are untouched.

This is the core mechanism. Everything else in the rollback flow is infrastructure that
exploits it.

---

## The Full Execution Path

Here is the complete sequence for a transactional check like `ItemPosAdjustment`:

```
GLC Check Runner: RunStep()
│
├── ResultHandler.ClearData()           [wipe previous step's results]
├── Check := GLCTestStep."Check Type"   [dispatch: Check = ItemPosAdjustment]
├── Check.RequiresRollback() → true
│
└── Check.RunRollback(Params)
      │
      └── GLCUtilities.RunInIsolation("GLC Check Type"::ItemPosAdjustment, Params)
            │
            ├── [1] GLC Parameter Provider.SetCheckAndParams(CheckType, Params)
            │         ↑ SingleInstance — stores CheckType + Params in memory
            │
            ├── [2] Codeunit.Run("GLC Transactional Runner")
            │         │
            │         │   [TestRunner, TestIsolation = Codeunit]
            │         │   Creates an isolated transaction for each codeunit it runs
            │         │
            │         └── OnRun():
            │               Codeunit.Run("GLC Transactional Test Stub")
            │                     │
            │                     │   [Subtype = Test] — runs in the isolated transaction
            │                     │
            │                     └── RunCurrentCheck():
            │                           Params := GLC Parameter Provider.GetParams()
            │                           Check  := GLC Parameter Provider.GetCheckType()
            │                           Check.RunWithWrite(Params)
            │                                 │
            │                                 ├── posts item journal lines (real BC writes)
            │                                 ├── CacheResult() / CacheError() on each
            │                                 │     ↑ goes into GLC Result Handler (SingleInstance)
            │                                 └── returns
            │
            │         ← transaction rolled back here (TestIsolation = Codeunit)
            │           all database writes inside the stub are undone
            │           GLC Result Handler lists are NOT affected
            │
            │         OnAfterTestRun fires (post-rollback):
            │           if not Success: ResultHandler.CacheError(GetLastErrorText())
            │
            ├── [3] GLC Parameter Provider.ClearData()
            │         ↑ housekeeping — clear the stored params
            │
            └── returns to RunStep()

RunStep(): PersistResults()
  → reads GLC Result Handler (lists survived the rollback)
  → inserts GLC Test Result records to the database (new transaction, commits normally)
  → updates GLC Test Step metadata
```

---

## Why the Parameter Provider Exists

`Codeunit.Run()` is parameterless. You cannot pass arguments directly to a codeunit when
invoking it by reference — the TestRunner calls the stub using `Codeunit.Run()`, and that
call has no parameter slot.

`GLC Parameter Provider` solves this the same way `GLC Result Handler` solves the output
problem: a SingleInstance codeunit acts as a mailbox. Before the run, the caller deposits
the parameters. After the run, the stub picks them up.

This is a well-known BC pattern. The comment in `ParameterProvider.Codeunit.al` describes
it precisely: "This is the same pattern GLC Result Handler uses for outputs, applied to
inputs."

---

## The `OnAfterTestRun` Trigger

`GLC Transactional Runner` has an `OnAfterTestRun` trigger. This fires **after** the test
stub's transaction has been rolled back, but before control returns to `RunInIsolation()`.

```al
trigger OnAfterTestRun(...; Success: Boolean)
begin
    if not Success then
        ResultHandler.CacheError(
            StrSubstNo(UnexpectedErr, GetLastErrorText()));
end;
```

Two things this accomplishes:

1. **Error capture for unhandled exceptions.** If the check threw an error that wasn't
   caught by `[TryFunction]` — say, a configuration error BC surfaces as a dialog —
   the TestRunner catches it as `Success = false` and the trigger captures the text.

2. **Message suppression.** Simply having an `OnAfterTestRun` trigger on a TestRunner
   codeunit suppresses confirmation dialogs and error dialogs that would otherwise block
   execution. This is a known BC behaviour used intentionally here.

---

## The `[TryFunction]` Pattern

Open `ItemPosAdjCheck.Codeunit.al`. Notice:

```al
[TryFunction]
local procedure TryPostLine(var ItemJournalLine: Record "Item Journal Line")
var
    ItemJnlPostLine: Codeunit "Item Jnl.-Post Line";
begin
    ItemJnlPostLine.RunWithCheck(ItemJournalLine);
end;
```

`[TryFunction]` makes a procedure return `false` instead of throwing an error when
something goes wrong. The caller tests the return value:

```al
if not TryPostLine(ItemJournalLine) then
    ResultHandler.CacheError(StrSubstNo('Item %1 / Location %2: %3',
        Item."No.", Location.Code, GetLastErrorText()))
else
    ResultHandler.CacheResult(StrSubstNo('Item %1 / Location %2: positive adjustment OK.',
        Item."No.", Location.Code));
```

This lets the check iterate *all* items and locations and collect *all* failures, rather
than stopping at the first one. Without `[TryFunction]`, the first failed posting would
throw an error and abort the entire check.

`[TryFunction]` is the right tool for "I expect some of these to fail and I want to
collect them all." It is not a general error-suppression mechanism — use it where you
genuinely want to continue after a failure.

---

## Key Takeaway

The rollback flow works because SingleInstance codeunits live outside the transaction
boundary. `GLC Result Handler` accumulates results during the check. The TestRunner
(with `TestIsolation = Codeunit`) rolls back the database writes. The results survive.
`GLC Parameter Provider` solves the problem of passing arguments across the parameterless
`Codeunit.Run()` boundary. After the rollback path returns, the runner persists the
survived results to the database in a normal, committed transaction.

This is the most sophisticated pattern in the framework. Read it until you can explain
it out loud without looking at the code.
