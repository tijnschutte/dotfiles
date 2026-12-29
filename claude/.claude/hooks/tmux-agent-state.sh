#!/bin/sh
# Shows the state of this Claude Code session in its tmux window title.
# Usage: tmux-agent-state.sh running|waiting|done|clear
# The state lives in the window option @claude_state; .tmux.conf draws it.
[ -n "$TMUX_PANE" ] || exit 0
state=$1
# Stop fires when the main agent ends its turn, also while background agents still
# work. The Stop hook input lists them in background_tasks: stay "running" then.
# Shell tasks do not count: a background dev server would hold "running" forever.
# No input, no jq or no such field all fall through to "done".
if [ "$state" = done ] && [ ! -t 0 ]; then
  input=$(cat)
  if printf '%s' "$input" | jq -e '
      [.background_tasks[]? | select(.type != "shell" and .type != "monitor")] | length > 0
    ' >/dev/null 2>&1; then
    state=running
  fi
fi
if [ "$state" = clear ]; then
  tmux set-option -wu -t "$TMUX_PANE" @claude_state 2>/dev/null
else
  tmux set-option -w -t "$TMUX_PANE" @claude_state "$state" 2>/dev/null
fi
exit 0
