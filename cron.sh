#!/usr/bin/env bash
set -euo pipefail

# Ensure common tool paths are available under cron's minimal PATH
export PATH="/usr/local/bin:/opt/homebrew/bin:/usr/bin:/bin:$PATH"

# Absolute path to this repo (so cron doesn't depend on CWD)
REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
TODAY=$(date +%Y-%m-%d)
TITLE="${TODAY} todo review"
MODEL="github-copilot/gpt-5-mini"

cd "$REPO_DIR"

# Find today's session ID, if one exists
SESSION_ID=$(opencode session list --format json 2>/dev/null \
  | jq -r --arg t "$TITLE" '.[] | select(.title == $t) | .id' \
  | head -1 || true)

PROMPT="Load the todo-manager skill and run a todo check."

if [ -n "$SESSION_ID" ]; then
  OUTPUT=$(opencode run --model "$MODEL" --session "$SESSION_ID" "$PROMPT")
else
  OUTPUT=$(opencode run --model "$MODEL" --title "$TITLE" "$PROMPT")
fi

echo "$OUTPUT"

# Notify if there are any actionable items (OVERDUE, DUE TODAY, or CHECK-IN DUE with count > 0)
notify_parts=()
while IFS= read -r line; do
  if [[ "$line" =~ ^(OVERDUE|DUE\ TODAY|CHECK-IN\ DUE)\ \(([0-9]+)\) ]]; then
    section="${BASH_REMATCH[1]}"
    count="${BASH_REMATCH[2]}"
    if [[ "$count" -gt 0 ]]; then
      notify_parts+=("${count} ${section}")
    fi
  fi
done <<< "$OUTPUT"

if [[ "${#notify_parts[@]}" -gt 0 ]]; then
  # Join parts with ", "
  message="${notify_parts[0]}"
  for part in "${notify_parts[@]:1}"; do
    message="${message}, ${part}"
  done
  osascript -e "display notification \"${message}\" with title \"Todo Review\" sound name \"default\""
fi
