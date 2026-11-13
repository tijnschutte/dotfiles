#!/bin/bash

source "$CONFIG_DIR/colors.sh"

read -r USED USED_GB TOTAL_GB < <(vm_stat | awk -v total="$(sysctl -n hw.memsize)" -v ps="$(sysctl -n hw.pagesize)" '
  /Pages active/                 {a=$NF+0}
  /Pages wired/                  {w=$NF+0}
  /Pages occupied by compressor/ {c=$NF+0}
  END {u=(a+w+c)*ps; printf "%.0f %.1f %.0f", u/total*100, u/1073741824, total/1073741824}
')

PRESSURE=$(memory_pressure | awk '/System-wide memory free percentage/ {print $NF+0}')
if [ "$PRESSURE" -ge 50 ]; then
  PCOLOR=$GREEN
elif [ "$PRESSURE" -ge 25 ]; then
  PCOLOR=$YELLOW
else
  PCOLOR=$RED
fi

sketchybar --set "$NAME" label="${USED}% ${PRESSURE}%f" label.color="$PCOLOR"

# Build the popup only when it is opened, not on every poll.
[ "$SENDER" = "mouse.clicked" ] || exit 0

# Header: used / total
args=(--set "$NAME" popup.drawing=toggle --remove '/memory\.proc\..*/'
      --add item memory.proc.header popup.memory
      --set memory.proc.header
        icon="${USED_GB}G / ${TOTAL_GB}G"
        icon.font="Hack Nerd Font:Bold:13.0"
        icon.color="$GREEN"
        icon.padding_left=8
        label.drawing=off
        background.height=26)

# Top 5 memory-consuming processes. awk reads ps to the end: `head` closed the pipe early
# and every run logged "ps: stdout: Broken pipe".
INDEX=0
while read -r PROC_MEM PROC_NAME; do
  args+=(--add item "memory.proc.$INDEX" popup.memory
         --set "memory.proc.$INDEX"
           icon="$PROC_NAME"
           icon.font="Hack Nerd Font:Regular:13.0"
           icon.color="$FG"
           icon.padding_left=8
           label="$PROC_MEM"
           label.font="Hack Nerd Font:Bold:13.0"
           label.color="$GREEN"
           label.padding_right=8
           background.height=26)
  INDEX=$((INDEX + 1))
done < <(ps -Amco rss,comm | awk 'NR > 1 && NR <= 6 {printf "%.0fM %s\n", $1/1024, $2}')
sketchybar "${args[@]}" 2>/dev/null
