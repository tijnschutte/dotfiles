#!/bin/bash

source "$CONFIG_DIR/colors.sh"

# Online when any interface has an address: wifi, or ethernet through the dock
if scutil --nwi | grep -q address; then
  ICON=󰖩
  COLOR=$BLUE
else
  ICON=󰖪
  COLOR=$COMMENT
fi

sketchybar --set "$NAME" icon="$ICON" icon.color="$COLOR" label=""
