#!/bin/sh
# Shows the state of this Claude Code session in its tmux window title.
# Usage: tmux-agent-state.sh running|waiting|done|clear
# The state lives in the window option @claude_state; .tmux.conf draws it.
[ -n "$TMUX_PANE" ] || exit 0
if [ "$1" = clear ]; then
  tmux set-option -wu -t "$TMUX_PANE" @claude_state 2>/dev/null
else
  tmux set-option -w -t "$TMUX_PANE" @claude_state "$1" 2>/dev/null
fi
exit 0
