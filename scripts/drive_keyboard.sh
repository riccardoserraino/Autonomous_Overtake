#!/bin/bash
# Drive the car yourself: only the simulator runs, our parts are stopped.
#   ./scripts/drive_keyboard.sh          WebDriveSim: open http://localhost:8080, choose Manual, then W/A/S/D
#   ./scripts/drive_keyboard.sh carla    CARLA (start it first: ./scripts/carla.sh). A window opens: press B, then W/A/S/D

source "$(dirname "$0")/common.sh"

if [ "$1" != carla ]; then
    need_image webdrivesim
    stop_driving
    docker compose up -d webdrivesim
    echo "Open http://localhost:$WEBDRIVESIM_WEB_PORT -> 'Drive & test' -> Manual, click on the road, then W/A/S/D"
    exit
fi

need_image carla carla
need_carla
stop_driving
xhost +local: > /dev/null 2>&1                           # let the container open the window
export CARLA_CAMERAS=true CARLA_RENDER=true              # the window shows a camera: CARLA must draw
docker compose up -d carla_bridge
echo "Waiting 30 s for the bridge to load the map and spawn the car..."
sleep 30
docker compose exec carla_bridge bash -c "source /ros_env.sh && \
    ros2 launch carla_manual_control carla_manual_control.launch.py role_name:=ego_vehicle"
