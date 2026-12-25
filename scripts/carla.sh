#!/bin/bash
# Start the CARLA simulator. Keep this terminal open; Ctrl+C stops CARLA.
#   ./scripts/carla.sh             on your PC (download it first: docs/CARLA.md). Any graphics card
#   ./scripts/carla.sh --docker    in Docker, nothing to download by hand. NVIDIA cards only
# What it shows depends on GRAPHICS in .env.

source "$(dirname "$0")/common.sh"

WINDOW="-RenderOffScreen"                                # no 3D window...
if [ "$CARLA_WINDOW" = true ]; then                      # ...unless GRAPHICS asks for one
    WINDOW="-windowed -ResX=${CARLA_WINDOW_SIZE%x*} -ResY=${CARLA_WINDOW_SIZE#*x}"
fi
# Start directly in CARLA_TOWN, so the bridge does not need to load the map again (minutes on a slow PC)
export CARLA_ARGS="/Game/Carla/Maps/$CARLA_TOWN -carla-rpc-port=$CARLA_PORT -quality-level=$CARLA_QUALITY -nosound $WINDOW"

if [ "$1" = --docker ]; then
    xhost +local: > /dev/null 2>&1
    docker compose up carla_sim
elif [ -f "$CARLA_ROOT/CarlaUE4.sh" ]; then
    "$CARLA_ROOT/CarlaUE4.sh" $CARLA_ARGS
else
    echo "CARLA not found in $CARLA_ROOT. Download and unpack it (docs/CARLA.md), or fix CARLA_ROOT in .env"
    exit 1
fi
