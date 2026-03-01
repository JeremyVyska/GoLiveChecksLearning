# Chapter 2 — Framework Tour

## What This Chapter Covers

Before you write a single line of new code, you need to understand how the existing
framework works. This chapter walks you through every significant file in `src/Core/`,
`src/Interfaces/`, `src/Enums/`, and the reference check implementations in `src/Checks/`.

There is no exercise that produces new code. There is a **comprehension check** at the end
(`07-comprehension-check.md`) — a set of questions you answer by reading the code. Do not
look at the answers first. The point is to trace through the code yourself.

## By the End of This Chapter You Will Understand

- How the seven core tables relate to each other and what gets written to them during a run
- What the `IGLCCheck` interface requires from every check implementation
- How enum-implements-interface dispatch works and why it is used here instead of
  `Codeunit.Run(integer_id)`
- How `GLC Check Runner` orchestrates a run from top to bottom
- What `SingleInstance` means and why it is critical to the rollback flow
- The full execution path for a transactional check, from button click to persisted result
- How a module installer registers a category, steps, and parameters at install time

## Files to Read (in order)

Work through the tour files in sequence. Each one tells you which files to open in the repo.

| File | What it covers |
|------|---------------|
| `01-the-data-model.md` | Tables: the hierarchy and what gets written during a run |
| `02-the-check-contract.md` | IGLCCheck interface and what each method does |
| `03-enum-dispatch.md` | How the Check Type enum routes calls to implementations |
| `04-the-runner.md` | How GLC Check Runner orchestrates everything |
| `05-the-rollback-flow.md` | SingleInstance, TestRunner, and the transactional isolation path |
| `06-module-installers.md` | How checks get registered at install time |
| `07-comprehension-check.md` | Questions to answer — do this last |

## A Note on Reading AL Code

If you are newer to AL, a few things to know before diving in:

- `Record.FindSet()` + `repeat ... until Record.Next() < 1` is the standard BC loop over
  a filtered record set. It is equivalent to a `while` loop over query results.
- `SingleInstance = true` on a codeunit means BC creates one instance per session and
  reuses it — no constructor, no teardown between calls. Variables retain their values.
- `Subtype = TestRunner` and `Subtype = Test` are special BC codeunit subtypes that give
  the framework its transaction isolation capability. They behave differently from regular
  codeunits — the tour explains this in detail.
- `implements "IGLCCheck"` on a codeunit means that codeunit fulfills a contract: it must
  have all the methods the interface declares. The compiler enforces this.

Open `src/Core/` in VS Code now, alongside this document, so you can follow along.
