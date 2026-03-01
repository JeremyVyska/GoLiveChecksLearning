# Chapter 14 — Open Assignment

## What This Is

You have built twelve check modules across the full breadth of a BC implementation.
You know the framework. You know the patterns. You have written transactional checks,
cross-table config validators, and parameter-driven filters.

This chapter is yours. You propose the area, design the checks, write the scenario
document, build the module, and submit it.

## Requirements

Your PR must include:

1. **A `01-your-scenario.md`** — written by you, before any code, describing:
   - Which BC area you chose and why
   - What a consultant would care about in this area at go-live
   - What specific failure modes your checks will catch
   - Which tables and codeunits are involved

2. **The code** — at minimum one category, two subcategories, and three test steps.
   At least one step must be a transactional check (or a justified explanation of why
   the area has no meaningful transactional validation).

3. **A `02-your-notes.md`** — written after building it, covering:
   - What surprised you during research
   - Any edge cases you found that you didn't expect
   - What you would check next if you had more time

## Suggested Areas

If you are unsure where to start, here are areas not yet covered by the framework:

- **Fixed Assets** — asset depreciation books configured, acquisition journal can post
- **Manufacturing** — production BOM completeness, work centres configured, output journal
- **Service Management** — service items, service contracts, service order posting
- **Human Resources** — employee records, absence setup
- **Intercompany** — IC partner setup, IC inbox/outbox can process
- **Recurring Journals** — recurring journal templates configured, can post a cycle

Any BC functional area that is part of your customer's implementation scope is fair game.

## The Goal

By this point, you should be able to look at an unfamiliar area of BC, identify what
a consultant would check before go-live, and build a check module that captures it —
without scaffolding, without hints, and with documentation that demonstrates you
understand the business domain as well as the code.

That is the skill this entire repo was designed to build.
