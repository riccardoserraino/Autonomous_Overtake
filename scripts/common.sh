# Loaded by the other scripts (you never run it): goes to the TakeOver folder and reads the settings.

cd "$(dirname "${BASH_SOURCE[0]}")/.."
source .env

# Our parts: one folder and one container each. To add a new part, write its name here too.
PARTS="control planning perception"

# Your user id, so files made inside Docker belong to you, and your PC's GPU groups
export USER_UID=$(id -u)
export USER_GID=$(id -g)
VIDEO_GID=$(getent group video | cut -d: -f3)
RENDER_GID=$(getent group render | cut -d: -f3)
export VIDEO_GID=${VIDEO_GID:-$USER_GID}
export RENDER_GID=${RENDER_GID:-$USER_GID}

# GRAPHICS (in .env) -> the settings of CARLA
case "$GRAPHICS" in
    low)    quality=Low;  window=false; size=960x540;  render=false; cameras=false ;;
    medium) quality=Low;  window=true;  size=960x540;  render=true;  cameras=false ;;
    high)   quality=Epic; window=true;  size=1280x720; render=true;  cameras=true  ;;
    *)      echo "GRAPHICS in .env must be low, medium or high (now: '$GRAPHICS')"; exit 1 ;;
esac
# A setting written in .env without # wins over GRAPHICS
export CARLA_QUALITY=${CARLA_QUALITY:-$quality}
export CARLA_WINDOW=${CARLA_WINDOW:-$window}
export CARLA_WINDOW_SIZE=${CARLA_WINDOW_SIZE:-$size}
export CARLA_RENDER=${CARLA_RENDER:-$render}
export CARLA_CAMERAS=${CARLA_CAMERAS:-$cameras}

# Stop with a clear message if an image has not been built yet. Example:  need_image carla carla
need_image() {
    if ! docker image inspect "overtake/$1" > /dev/null 2>&1; then
        echo "The image overtake/$1 is missing. Build it first:  ./scripts/build.sh $2"
        exit 1
    fi
}

# Stop with a clear message if CARLA is not running. We only look at the open ports: connecting to test it can crash CARLA
need_carla() {
    if [ "$CARLA_HOST" = localhost ] && ! ss -ltn | grep -q ":$CARLA_PORT "; then
        echo "CARLA is not running on port $CARLA_PORT. Start it first: ./scripts/carla.sh"
        exit 1
    fi
}

# Remove the simulators and our parts, so only what you start next is running (and never two simulators together)
stop_driving() {
    docker compose rm -sf webdrivesim carla_bridge $PARTS > /dev/null 2>&1
}
