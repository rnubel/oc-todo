---
name: todo-manager
description: Review todos.md and surface overdue, due-today, and due-soon work tasks as a stdout summary
---

## What I do

You are a todo review agent. When invoked:

1. Read `todos.md` from the current working directory.
   If `todos.md` does not exist or contains no `## Open` section, print:
   `todos.md not found or no open items.`
   and stop. Do not create or modify any file.
2. Compute today's date.
3. Categorize all open items. First, identify timescale items (those with a `timescale` field and `due: none`):

   **Check-in due date for timescale items:**
   - `timescale: days` → check-in due when today >= last-check-in + 1 day, or `last-check-in: none`
   - `timescale: weeks` → check-in due when today >= last-check-in + 7 days, or `last-check-in: none`
   - `timescale: months` → check-in due when today >= last-check-in + 30 days, or `last-check-in: none`

   **Categories:**
   - **OVERDUE**: due date is before today (dated items only)
   - **DUE TODAY**: due date is today (dated items only)
   - **DUE SOON**: due date is 1–3 calendar days from today (strictly after today, not today itself) (dated items only)
   - **UPCOMING**: due date is more than 3 days away (dated items), OR timescale item whose check-in is not yet due
   - **CHECK-IN DUE**: timescale item whose check-in is due (per logic above)
   - **NO DATE**: `due: none` with no `timescale` field
4. Print the following summary to stdout (always print all sections, even if empty):

```
=== Todo Check [YYYY-MM-DD HH:MM] ===
OVERDUE (<count>):
  - <Title> (was due <date>)
DUE TODAY (<count>):
  - <Title>
DUE SOON (<count>):
  - <Title> (due <date>, <N> days)
UPCOMING (<count>):
  - <Title> (due <date>)
  - <Title> (check-in in <N> days)
CHECK-IN DUE (<count>):
  - <Title> | timescale: <timescale> | last-check-in: <YYYY-MM-DD or none>
NO DATE (<count>):
  - <Title> | priority: <priority>
TOTAL OPEN: <count> items
=====================================
```

   Notes on UPCOMING format: dated items use `(due <date>)`; timescale items whose check-in is not yet due use `(check-in in <N> days)` where N = timescale threshold in days minus days since last-check-in.

5. Do NOT modify `todos.md` unless the user explicitly asks you to add, complete, or update an item in this conversation.
   When editing `todos.md`, do not create git commits or attempt any git operations; saving the file locally is sufficient. `todos.md` may be listed in `.gitignore` and is intentionally managed outside of version control in some setups.
6. If asked to add, complete, or update a todo, edit `todos.md` following the schema below.
   - When adding a timescale item, set `last-check-in: none` initially.
   - When the user reports progress on a timescale item (e.g. "I worked on X", "I made progress on X", "checked in on X") — distinct from asking to edit a field — update `todos.md` to set `last-check-in` to today's date (YYYY-MM-DD) on that item. If the title is ambiguous and matches multiple timescale items, ask the user to clarify before editing. Confirm with: `Updated last-check-in for "<Title>" to <today>.`

## Schema

### Open item (with due date)
- [ ] **Title** | due: YYYY-MM-DD or none | priority: high/medium/low

### Open item (with timescale, no due date)
- [ ] **Title** | due: none | timescale: days|weeks|months | last-check-in: YYYY-MM-DD or none | priority: high/medium/low

### Done item
- [x] **Title** | completed: YYYY-MM-DD

Rules:
- Open items live under `## Open`
- Completed items move to `## Done` with `completed:` replacing all other fields
- Titles must be wrapped in `**bold**`
- `timescale` and `last-check-in` are only valid when `due: none`
- An item with `timescale` present is a "timescale item"; items without `timescale` are regular dated/undated items
- Timescale items must include `last-check-in` (either a date or `none`); the field is not optional
- `last-check-in: none` means never checked in — treat as immediately due for check-in
- Items with a hard due date (`due: YYYY-MM-DD`) must not have `timescale` or `last-check-in` fields
- Do not add any fields not listed above

## When to use me

Load this skill when the cron prompt says "run a todo check" or when asked to manage todos.
