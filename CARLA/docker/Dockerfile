# Image of the CARLA connection: the base (common/docker) + CARLA's Python client and its ROS bridge.
# CARLA itself (the simulator) is NOT here: it runs on your PC (see docs/CARLA.md).
FROM overtake/base:humble
ARG CARLA_VERSION=0.9.16
SHELL ["/bin/bash", "-c"]
USER root

# 1) Python packages: CARLA client (SAME version as the CARLA you downloaded),
#    pygame (keyboard-driving window), simple-pid + transforms3d (needed by the bridge).
#    numpy < 2: the ROS Humble packages are built for numpy 1
RUN pip3 install --no-cache-dir carla==${CARLA_VERSION} pygame simple-pid transforms3d "numpy<2"

# 2) CARLA ROS bridge, built once in /opt/carla_bridge
#    Its CARLA_VERSION file must equal the client version, otherwise it refuses to start.
#    Skipped: pcl_recorder, rviz_carla_plugin (not needed) and carla_ad_demo (needs rviz_carla_plugin).
#    --skip-keys: carla_msgs is already in the base image, transforms3d is installed by pip above.
RUN git clone https://github.com/carla-simulator/ros-bridge.git /opt/carla_bridge/src/ros-bridge \
 && echo ${CARLA_VERSION} > /opt/carla_bridge/src/ros-bridge/carla_ros_bridge/src/carla_ros_bridge/CARLA_VERSION \
 && cd /opt/carla_bridge && source /ros_env.sh \
 && apt-get update && (rosdep init 2> /dev/null || true) && rosdep update \
 && rosdep install --from-paths src --ignore-src -r -y --skip-keys "carla_msgs python-transforms3d-pip" \
 && colcon build --packages-skip pcl_recorder rviz_carla_plugin carla_ad_demo \
 && rm -rf build log /var/lib/apt/lists/*

# 3) The keyboard-driving window (carla_manual_control) is fixed at 800x600 in its code:
#    make it read KEYBOARD_WINDOW_SIZE from .env instead
RUN f=/opt/carla_bridge/install/carla_manual_control/lib/python3.10/site-packages/carla_manual_control/carla_manual_control.py \
 && sed -i 's/resolution = {"width": 800, "height": 600}/w, h = __import__("os").environ.get("KEYBOARD_WINDOW_SIZE", "800x600").split("x"); resolution = {"width": int(w), "height": int(h)}/' $f \
 && grep -q KEYBOARD_WINDOW_SIZE $f

USER dev
