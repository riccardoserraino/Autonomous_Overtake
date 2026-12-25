#!/bin/bash
# First thing every container runs: compile its own code (only what changed), load ROS, start the command.
# BUILD_CODE=true is set in the compose file of the parts that have code (mounted in /ws).
source /ros_env.sh no_ws
if [ "$BUILD_CODE" = true ]; then
    cd /ws
    if ! colcon build --symlink-install --base-paths src; then
        echo "===== The code does not compile: fix the error above, then run ./scripts/restart.sh <name> ====="
        exit 1
    fi
fi
source /ros_env.sh
exec "$@"
