# todo

A personal work task list managed by [OpenCode](https://opencode.ai). An AI agent reviews your todos on a schedule and surfaces overdue, due-today, and upcoming items via macOS notifications.

## How it works

- `todos.md` stores your tasks in a structured markdown format.
- A cron job runs `cron.sh` every few hours during work days, which invokes OpenCode with the `todo-manager` skill.
- The agent reads `todos.md`, categorizes items, prints a summary, and triggers a macOS notification if any items need attention.

By default, the prompts run under the `github-copilot/gpt-5-mini` model, but you can adjust this in `cron.sh`.

## Setup

### 1. Clone and configure

```bash
git clone <repo-url>
cd todo
```

### 2. Add the cron job

```bash
crontab -e
```

Add this line (adjust the path, and timing if desired):

```
0 9,11,13,15,17 * * 1-5  /path/to/todo/cron.sh >> /tmp/todo-cron.log 2>&1
```

This runs at 9am, 11am, 1pm, 3pm, and 5pm on weekdays.

### 3. Create your todos file

```bash
cp todos.example.md todos.md
```

## Todo format

Todos are stored in `todos.md` under `## Open` and `## Done` sections.

### Dated item

```markdown
- [ ] **Task title** | due: 2026-04-01 | priority: high
```

### Timescale item (recurring check-in)

```markdown
- [ ] **Ongoing project** | due: none | timescale: weeks | last-check-in: none | priority: medium
```

Timescale values: `days`, `weeks`, `months`. The agent will flag the item when a check-in is due based on the `last-check-in` date.

### Completed item

```markdown
- [x] **Task title** | completed: 2026-03-15
```

Priority values: `high`, `medium`, `low`.

## Manual usage

Open OpenCode in this repo to manage todos interactively:

```bash
opencode
```

Example prompts:
- "Add a todo: review Q2 roadmap, due 2026-04-10, priority high"
- "Mark 'review Q2 roadmap' as done"
- "Run a todo check"
- "I made progress on the ongoing project"

To run a manual check without opening the interactive UI:

```bash
./cron.sh
```

## Notification summary format

When actionable items exist, the cron job sends a macOS notification. The agent also prints a summary to stdout:

```
=== Todo Check [2026-03-23 09:00] ===
OVERDUE (1):
  - Old task (was due 2026-03-20)
DUE TODAY (0):
DUE SOON (1):
  - Upcoming task (due 2026-03-25, 2 days)
UPCOMING (2):
  - Future task (due 2026-04-01)
  - Recurring project (check-in in 4 days)
CHECK-IN DUE (0):
NO DATE (1):
  - Someday task | priority: low
TOTAL OPEN: 5 items
=====================================
```
