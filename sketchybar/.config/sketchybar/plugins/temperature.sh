#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# -f falls back to smctemp's own cache of the last valid value when the sensor read fails,
# which it does for a while after wake.
TEMP=$(/opt/homebrew/bin/smctemp -c -i25 -n180 -f | awk '{printf "%.0f", $1}')

COLOR=$GREEN
if [ -z "$TEMP" ]; then
  TEMP="–"
elif [ "$TEMP" -ge 80 ]; then
  COLOR=$RED
elif [ "$TEMP" -ge 60 ]; then
  COLOR=$YELLOW
fi

sketchybar --set "$NAME" label="${TEMP}°" \
                         icon.color="$COLOR" \
                         label.color="$COLOR"
