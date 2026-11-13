#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# ps reports %cpu per core, so the sum is divided by the core count.
CPU=$(ps -A -o %cpu | awk -v c="$(sysctl -n hw.ncpu)" '{s+=$1} END {printf "%.0f", s/c}')
sketchybar --set "$NAME" label="${CPU}%"

# Build the popup only when it is opened, not on every poll.
[ "$SENDER" = "mouse.clicked" ] || exit 0

# Top 5 CPU-consuming processes. awk reads ps to the end: `head` closed the pipe early
# and every run logged "ps: stdout: Broken pipe".
args=(--set "$NAME" popup.drawing=toggle --remove '/cpu\.proc\..*/')
INDEX=0
while read -r PROC_CPU PROC_NAME _; do
  args+=(--add item "cpu.proc.$INDEX" popup.cpu
         --set "cpu.proc.$INDEX"
           icon="$PROC_NAME"
           icon.font="Hack Nerd Font:Regular:13.0"
           icon.color="$FG"
           icon.padding_left=8
           label="${PROC_CPU}%"
           label.font="Hack Nerd Font:Bold:13.0"
           label.color="$BLUE"
           label.padding_right=8
           background.height=26)
  INDEX=$((INDEX + 1))
done < <(ps -Arco %cpu,comm | awk 'NR > 1 && NR <= 6')
sketchybar "${args[@]}" 2>/dev/null
