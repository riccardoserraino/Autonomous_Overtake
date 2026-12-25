#!/bin/bash
# Start a simulator + our parts, in the background. Only what you name runs: the other parts are stopped.
#   ./scripts/start.sh                    WebDriveSim + control + planning + perception
#   ./scripts/start.sh planning           WebDriveSim + only planning (or: control, perception)
#   ./scripts/start.sh carla              CARLA + all our parts (start CARLA first: ./scripts/carla.sh)
#   ./scripts/start.sh carla planning     CARLA + only planning

source "$(dirname "$0")/common.sh"

# 1. The simulator: WebDriveSim, unless the first word is "carla"
SIMULATOR=webdrivesim
if [ "$1" = carla ]; then SIMULATOR=carla_bridge; fi
if [ "$1" = carla ] || [ "$1" = webdrivesim ]; then shift; fi

# 2. Our parts: the ones you name, or all of them
WHAT=${*:-$PARTS}

# 3. Check that everything can start
if [ $SIMULATOR = carla_bridge ]; then need_image carla carla; need_carla; else need_image webdrivesim; fi
for part in $WHAT; do
    if [ ! -f "$part/docker/compose.yaml" ]; then echo "There is no part called '$part'. Choose from: $PARTS"; exit 1; fi
    need_image $part $part
done

# 4. Stop what was running, then start
stop_driving
docker compose up -d $SIMULATOR $WHAT
docker compose ps --format "table {{.Service}}\t{{.Status}}"
if [ $SIMULATOR = webdrivesim ]; then echo "Open http://localhost:$WEBDRIVESIM_WEB_PORT in your browser"; fi
