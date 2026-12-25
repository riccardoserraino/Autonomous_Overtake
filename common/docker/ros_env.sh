# Loads ROS in layers: ROS 2 -> messages -> CARLA bridge (only in its image) -> the code of this container.
# "source /ros_env.sh no_ws" skips the last one (used before compiling it).
for prefix in /opt/ros/humble /opt/carla_msgs/install /opt/carla_bridge/install /ws/install; do
    if [ "$prefix" = /ws/install ] && [ "$1" = no_ws ]; then continue; fi
    if [ -f $prefix/setup.bash ]; then source $prefix/setup.bash; fi
done
