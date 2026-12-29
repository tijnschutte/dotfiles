#!/bin/bash

# The data volume holds the files; / is the small read-only system volume.
DISK=$(df -h /System/Volumes/Data | awk 'NR==2 {gsub("%",""); print $5}')
sketchybar --set "$NAME" label="${DISK}%"
