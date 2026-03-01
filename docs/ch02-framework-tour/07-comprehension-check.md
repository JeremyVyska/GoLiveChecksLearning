# 07 — Comprehension Check

Answer these questions using only the source code. No googling, no asking Copilot to
answer them for you. The point is to verify that you can trace through the code yourself.

Write your answers in a `08-your-answers.md` file in this folder and include it in your
Chapter 2 PR.

---

## Section A — Data Model

**A1.** When a consultant clicks **Run All Checks**, what is the very first database
operation that happens? Find the exact procedure and line. Why does it happen before
any checks run?

**A2.** `GLC Test Step` has a `Last Run Success` field. Look at `PersistResults()` in
`CheckRunner.Codeunit.al`. Under exactly what condition is `Last Run Success` set to
`false`? If a check produces three warnings and zero errors, what is the value of
`Last Run Success` after the run?

**A3.** `GLC Check Parameters` has an `UpsertCheckParameters()` method that is explicitly
a no-op when the record already exists. Find the line in `Utilities.Codeunit.al` where
this happens. Why is it correct to not update existing parameters? Under what circumstance
would this behaviour cause a problem?

**A4.** `GLC Parameter Label` records are *updated* on reinstall, unlike parameter records
which are preserved. Find the `UpsertParameterLabel()` procedure. Why is it safe to
overwrite labels but not parameters?

---

## Section B — The Check Contract

**B1.** Open `CustomerBlockCheck.Codeunit.al`. `RequiresRollback()` returns `false`.
But `RunRollback()` is still implemented — it calls `RunInIsolation()`. If
`RequiresRollback()` is false, will `RunRollback()` ever be called by the runner?
Why is it implemented at all?

**B2.** Look at the `RunWithWrite()` signature: `procedure RunWithWrite(var Params:
Record "GLC Check Parameters"): Boolean`. The `var` keyword means the parameter is passed
by reference. Does `CustomerBlockCheck.RunWithWrite()` ever modify `Params`? Does it need
to? What would happen if a check accidentally modified `Params` inside `RunWithWrite()`?

**B3.** Find every place in the codebase where `CacheError()`, `CacheResult()`, and
`CacheWarning()` are called. List which check calls each one and under what condition.

---

## Section C — Enum Dispatch

**C1.** Look at `CheckType.Enum.al`. The value spacing uses multiples of 10 (0, 10, 20,
30, 40). The comment says partners should use 1000+. Why does spacing matter for an
extensible enum? What would happen if two partners independently added a value `50`?

**C2.** `GLC No Check` is bound to value `0` (None). Trace what happens when the runner
processes a test step whose `Check Type` is `None`. Be specific: which methods are called,
in what order, and what ends up in `GLC Result Handler`?

**C3.** The `GLC Filter Type` enum also implements an interface (`IGLCRecordFilter`).
Open `FilterType.Enum.al` and `FilterAll.Codeunit.al`. What does `FilterAll.ApplyFilter()`
do? How would you use `IGLCRecordFilter` inside a check's `RunWithWrite()` to let the
consultant scope which records are tested?

---

## Section D — The Rollback Flow

**D1.** `GLC Result Handler` is a SingleInstance codeunit. Describe in your own words
what "SingleInstance" means and why it matters for the rollback path. If `GLC Result
Handler` were NOT SingleInstance, what would break?

**D2.** Trace the full execution path for a call to
`Check.RunRollback(Params)` where `Check` is `ItemPosAdjustment`. List every codeunit
that is called, in order, from `RunRollback()` to the moment results appear in
`GLC Result Handler`.

**D3.** `RunInIsolation()` in `Utilities.Codeunit.al` calls `ParamProvider.ClearData()`
after `TransRunner.Run()` returns. Why is this cleanup necessary? What would go wrong if
`ClearData()` were not called?

**D4.** `GLC Transactional Runner` has an `OnAfterTestRun` trigger. What are the **two**
distinct purposes this trigger serves? (Hint: one is about error handling; the other is
about BC runtime behaviour.)

**D5.** `ItemPosAdjCheck.Codeunit.al` uses `[TryFunction]` on `TryPostLine()`. What does
`[TryFunction]` do, and why is it essential for this specific check? What would happen
to the check's output if `TryPostLine()` were a normal procedure instead?

---

## Section E — Module Installers

**E1.** `UpsertCategory()` takes an `Order: Integer` parameter and uses it as the Category
`Id`. Look at how the three existing installers call `UpsertCategory()`. What are the three
Order values used? What would happen if two installers passed the same Order value?

**E2.** The Sales installer registers five placeholder subcategories with
`"GLC Check Type"::None`. Open the framework and trace what happens when the runner
processes one of these placeholder steps. What result text does the consultant see?

**E3.** Module installers subscribe to `OnInstallGLCChecksPerCompany`. When you add a new
module, you subscribe to the same event. Is the execution order of subscribers guaranteed?
Does it matter for correctness? Explain why or why not.

---

## Done?

If you can answer all of these from the code, you understand the framework. If you find
yourself guessing, go back and re-read the relevant tour file and source code until you
can trace the answer precisely.

Add your answers to `08-your-answers.md` and open a PR. Your answers don't need to be
perfectly worded — they need to demonstrate that you traced the code.
