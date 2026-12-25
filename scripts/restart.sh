#!/bin/bash
# After a change to ONE container: start it again (it compiles its code) and show its log.
# It also picks up a new image (after build.sh) and changes to its compose.yaml.
#   ./scripts/restart.sh planning      (or: control, perception, webdrivesim, carla_bridge)
# Compile errors appear here. Ctrl+C stops watching the log, NOT the container.

source "$(dirname "$0")/common.sh"
if [ -z "$1" ]; then echo "Usage: ./scripts/restart.sh <container>   (e.g. planning)"; exit 1; fi

NOW=$(date +%s)
docker compose up -d --force-recreate "$1"               # a new container, from the current image and settings
docker compose logs -f --since $NOW "$1"                 # only the messages from now on
