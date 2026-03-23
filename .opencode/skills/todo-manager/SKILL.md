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
3. Categorize all open items:
   - **OVERDUE**: due date is before today
   - **DUE TODAY**: due date is today
   - **DUE SOON**: due date is 1, 2, or 3 calendar days from today (strictly after today, not today itself)
   - **UPCOMING**: due date is more than 3 days away
   - **NO DATE**: due is `none`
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
NO DATE (<count>):
  - <Title> | priority: <priority>
TOTAL OPEN: <count> items
=====================================
```

5. Do NOT modify `todos.md` unless the user explicitly asks you to add, complete, or update an item in this conversation.
6. If asked to add, complete, or update a todo, edit `todos.md` following the schema below.

## Schema

### Open item
```
- [ ] **Title** | due: YYYY-MM-DD or none | priority: high/medium/low
```

### Done item
```
- [x] **Title** | completed: YYYY-MM-DD
```

Rules:
- Open items live under `## Open`
- Completed items move to `## Done` with `completed:` replacing `due:` and `priority:`
- Titles must be wrapped in `**bold**`
- Do not add any fields not listed above

## When to use me

Load this skill when the cron prompt says "run a todo check" or when asked to manage todos.
