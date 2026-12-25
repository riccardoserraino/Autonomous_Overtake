#!/bin/bash
# Stop the containers. Your files are not touched.
#   ./scripts/stop.sh              everything
#   ./scripts/stop.sh planning     only one part
# CARLA on your PC is not a container: stop it with Ctrl+C in its terminal.

source "$(dirname "$0")/common.sh"
if [ -n "$1" ]; then docker compose rm -sf "$@"; exit; fi
docker compose --profile "*" down                        # --profile "*" = also the containers started by name
