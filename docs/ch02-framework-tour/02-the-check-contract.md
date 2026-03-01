# 02 — The Check Contract

**Files to open:** `src/Interfaces/IGLCCheck.Interface.al`,
`src/Checks/Shared/NoCheck.Codeunit.al`,
`src/Checks/Sales/CustomerBlockCheck.Codeunit.al`

---

## The Interface

Open `IGLCCheck.Interface.al`. Six methods. Every check codeunit in this repo — and every
one you write — must implement all six:

```al
procedure RunWithWrite(var Params: Record "GLC Check Parameters"): Boolean;
procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean;
procedure RequiresRollback(): Boolean;
procedure GetDefaultParameters(var Params: Record "GLC Check Parameters");
procedure GetArea(): Enum "GLC Check Area";
procedure GetDescription(): Text[250];
```

Let's go through each one.

---

### `RunWithWrite(var Params)`

This is where the check logic lives. The runner calls this when `RequiresRollback()` is
false. The transactional test stub also calls this when running inside an isolated
transaction (the name "WithWrite" indicates it may write data — in the transactional case,
those writes will be rolled back by the test runner).

A check reads its configuration from `Params`, queries BC tables, compares what it finds
to what it expects, and writes results using `GLC Result Handler`:

```al
ResultHandler.CacheResult('Unblocked customer count correct: 247.');  // success
ResultHandler.CacheWarning('No active locations found — skipping.');   // warning
ResultHandler.CacheError('Expected 247 unblocked customers, found 249.'); // failure
```

**The result text is what the consultant reads.** It needs to be specific enough to act on.
"Item check failed" is useless at 8pm before a go-live. "Item BIKE-001 / Location MAIN:
posting setup missing for Gen. Bus. Posting Group DOMESTIC" is actionable.

`RunWithWrite` returns `Boolean` — convention is to always return `true`. The framework
does not currently use the return value; it reads from `GLC Result Handler` instead.

---

### `RunRollback(var Params)` and `RequiresRollback()`

If a check posts BC data as part of its validation (journal lines, for example), those
writes need to be rolled back — you are in a customer's sandbox, not a scratch database.

`RequiresRollback()` returns `true` or `false`. The runner checks this before deciding
which path to take:

```al
if Check.RequiresRollback() then
    Check.RunRollback(Params)
else
    Check.RunWithWrite(Params);
```

For checks that **do not** post anything, `RequiresRollback()` returns `false` and
`RunRollback()` is never called. You still need to implement `RunRollback()` to satisfy
the interface — the convention is to just call `RunInIsolation()` as a one-liner, even
if it will never be invoked.

For checks that **do** post, `RequiresRollback()` returns `true`. `RunRollback()` is
responsible for executing `RunWithWrite()` inside a transaction that gets rolled back.
The standard pattern is:

```al
procedure RunRollback(var Params: Record "GLC Check Parameters"): Boolean
var
    U: Codeunit "GLC Utilities";
begin
    U.RunInIsolation("GLC Check Type"::YourCheckType, Params);
    exit(true);
end;
```

How `RunInIsolation` achieves the rollback is the subject of `05-the-rollback-flow.md`.

---

### `GetDefaultParameters(var Params)`

Called by the module installer at install time. Populate `Params` with sensible starting
values for this check. For a count check, that might mean setting `Decimal1 := 0` and
`Decimal2 := 0`. For a check with no parameters, leave this empty.

The installer then passes these defaults to `UpsertCheckParameters()`, which only creates
the record if one does not already exist — so if the consultant has already customised the
parameters, reinstalling won't overwrite them.

---

### `GetArea()` and `GetDescription()`

`GetArea()` returns the `GLC Check Area` enum value for this check's functional area.
This is used for display grouping. If you are adding a check for a new area not yet in the
enum, you will also add a new enum value to `CheckArea.Enum.al`.

`GetDescription()` returns a short text describing what the check validates. This appears
in the UI and in docs. Keep it to one sentence that a consultant can read quickly.

---

## The Simplest Example: NoCheck

Open `src/Checks/Shared/NoCheck.Codeunit.al`. This is the implementation for enum value
`None` — a placeholder that produces a warning and does nothing else. It is the floor:
every method has the minimum valid implementation.

Notice the declaration line:

```al
codeunit 76020 "GLC No Check" implements "IGLCCheck"
```

The `implements "IGLCCheck"` clause is what tells the compiler to verify that all six
interface methods are present. If you remove one, the app won't compile.

---

## A Real Example: CustomerBlockCheck

Open `src/Checks/Sales/CustomerBlockCheck.Codeunit.al`. Same declaration pattern:

```al
codeunit 76040 "GLC Customer Block Check" implements "IGLCCheck"
```

Read `RunWithWrite()`. It:
1. Reads `Params.Decimal1` (expected unblocked) and `Params.Decimal2` (expected blocked)
2. Counts customers with `Blocked = ' '` (not blocked) and with `Blocked <> ' '` (blocked)
3. Compares actual to expected — calls `CacheError()` on mismatch, `CacheResult()` on match

This is the pattern all count-based checks follow.

Notice `RequiresRollback()` returns `false`. This check only reads data — no posting,
no modifications. The runner will call `RunWithWrite()` directly.

Notice the labels defined as local `Label` variables inside `RunWithWrite`. This is the
correct AL pattern for translatable strings — do not use string literals for user-facing
text.

---

## Key Takeaway

Every check you write is a codeunit that `implements "IGLCCheck"`. The compiler enforces
the six-method contract. The most important method is `RunWithWrite()` — that is where
the check logic and result messages live. `RequiresRollback()` is the flag that controls
whether the runner uses the simple path or the transactional isolation path.
