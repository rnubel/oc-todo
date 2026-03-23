# Todo Manager

This repo manages a personal work task list via OpenCode.

## Key files

- `todos.md` — the todo database. Follow the schema in `.opencode/skills/todo-manager/SKILL.md` when editing.
- `cron.sh` — invoked by crontab every 2-4 hours during work hours.
- `.opencode/skills/todo-manager/SKILL.md` — agent skill defining review and edit behavior.

## Cron setup

Add to crontab (`crontab -e`):

```
0 9,11,13,15,17 * * 1-5  /path/to/todo/cron.sh >> /tmp/todo-cron.log 2>&1
```

## Manual usage

To add a todo interactively, open OpenCode in this repo and ask it to add an item.
To run a manual check: `./cron.sh`
