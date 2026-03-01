# Chapter 1 — Orientation

## What Is This Repo?

This is a Business Central extension that runs automated go-live readiness checks against
a customer's data in a sandbox environment. Before a customer goes live, a consultant
deploys this app, sets some expected values, clicks **Run All Checks**, and gets a report
showing exactly which data problems still need attention.

The checks are not testing code. They are testing **data**:

- Are the right number of customers migrated and active?
- Are item/location combinations configured to post?
- Does the chart of accounts have the right income/balance split?

The BC test framework (specifically, `TestRunner` and `[Test]` codeunits) gives the
framework a way to post journal entries and roll the transaction back — so a check can
verify that something *would* post without creating real ledger entries in the sandbox.

## Who This Is For

You: a junior developer/consultant with some AL and BC experience. You know what a codeunit
is. You've probably set up a BC company or two. You haven't necessarily built a production
extension from scratch.

By the end of the full chapter sequence, you will have:

- Read and understood a non-trivial BC extension architecture
- Written multiple check modules across different BC functional areas
- Documented your business domain knowledge alongside the code
- Made PRs against a real repo using AL patterns that scale to production

## How Chapters Work

Each chapter (starting from Chapter 2) follows the same structure:

| File | Purpose |
|------|---------|
| `00-intro.md` | What this chapter covers and what you'll understand by the end |
| `01-...md` | Background: the business problem or the framework concept |
| `02-...md` | The exercise: what you need to build |
| `03-...md` | (Optional) Deeper dives, hints, or extensions |

**This chapter (Chapter 1) is just orientation.** There is no exercise yet.

**Chapter 2** is a guided tour of the existing framework code — also no original code to
write, but there is a comprehension check at the end. Do not skip it.

**From Chapter 3 onward**, every chapter has a real coding assignment. You'll write a check
module for a specific area of BC, document the business logic you researched, and submit
it as a PR.

## The Assignment Contract

For every coding chapter, your PR must contain **both**:

1. **The code** — your check codeunit, module installer, and enum value, following the
   patterns you learned in Chapter 2.
2. **A short write-up** — added as a `03-your-notes.md` file in that chapter's folder,
   covering: what the check validates, why it matters at go-live, which BC tables you
   touched, and any edge cases you found.

The write-up is not optional. Understanding *why* something matters at go-live is half
the skill being developed here.

## Setting Up

You need:

- **VS Code** with the **AL Language** extension (from Microsoft)
- Access to a **Business Central sandbox or Docker container** (BC 24+ recommended)
- This repo cloned locally and opened in VS Code

Steps:
1. Clone the repo and open the `GoLiveChecks/` folder in VS Code.
2. In VS Code, open the Command Palette and run **AL: Download Symbols** to pull the
   BC base app symbols.
3. Update `.vscode/launch.json` with your sandbox connection details (this file is
   gitignored — you won't commit it).
4. Press **F5** to deploy the extension to your sandbox.
5. In BC, assign the **GLC All** permission set to your user.
6. Search for **Go-Live Readiness** in the BC search bar to open the Role Center.

If the Role Center shows a dashboard with zero checks, the install ran but no check
modules are loaded — that's expected on a fresh deploy before the installers run.
Re-run the install codeunit manually or reinstall the extension to trigger the
`OnInstallGLCChecksPerCompany` event.

## Navigating the Repo

```
src/
  Core/         The engine. Read these in Chapter 2. Don't modify without understanding fully.
  Interfaces/   The contracts every check must fulfill.
  Enums/        The dispatch enums — GLC Check Type is how the runner finds your check.
  Tables/       All persistent data lives here.
  Filters/      Filter strategies for scoping what a check runs against.
  Checks/       Reference implementations. Study these before writing your own.
    GeneralLedger/
    Sales/
    Items/
    Shared/
  Pages/        The UI. You won't need to modify these.
docs/
  ch01-orientation/   You are here.
  ch02-framework-tour/  Start here next.
  ch03.../              Future module chapters.
```

## Next Step

Go to `docs/ch02-framework-tour/00-intro.md` and start the framework tour.
Do not start writing code until you have finished Chapter 2.
