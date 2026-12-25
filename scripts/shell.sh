#!/bin/bash
# Open a terminal INSIDE Docker, with ROS 2 loaded. Open as many as you want; "exit" to leave.
#   ./scripts/shell.sh             general terminal, with the whole repository: ros2 topic list, plotjuggler ...
#   ./scripts/shell.sh planning    terminal inside one part, in its folder /ws (the part must be running)

source "$(dirname "$0")/common.sh"
NAME=${1:-dev}

xhost +local: > /dev/null 2>&1                           # let windows open (plotjuggler, rviz2)
if [ "$NAME" = dev ]; then docker compose up -d dev; fi
docker compose exec "$NAME" bash
