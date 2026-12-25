# Base image, shared by all the parts: Ubuntu 22.04 + ROS 2 Humble + RViz + the message types.
# Every other Dockerfile starts from it and adds only its own libraries, so this is stored once on disk.
# Our code is NOT copied here: the folders are mounted, so code changes need no new image.

FROM ros:humble-ros-base-jammy
ARG USER_UID=1000
ARG USER_GID=1000
ENV DEBIAN_FRONTEND=noninteractive
SHELL ["/bin/bash", "-c"]

# 1) ROS packages used by more than one part, and the tools to look at the data
#    mesa = graphics drivers for Intel/AMD GPUs (RViz)
RUN apt-get update && apt-get install -y --no-install-recommends \
      git sudo nano python3-pip python3-colcon-common-extensions \
      ros-humble-rviz2 ros-humble-tf2-ros ros-humble-tf2-tools ros-humble-visualization-msgs \
      ros-humble-derived-object-msgs ros-humble-ackermann-msgs \
      ros-humble-foxglove-bridge ros-humble-rosbag2-storage-mcap ros-humble-plotjuggler-ros \
      mesa-utils libgl1-mesa-dri libglx-mesa0 libegl1 \
    && rm -rf /var/lib/apt/lists/*

# 2) carla_msgs: the messages of the car (throttle, brake, steer). Not in the Ubuntu packages, so built from source
RUN git clone https://github.com/carla-simulator/ros-carla-msgs.git /opt/carla_msgs/src/carla_msgs \
 && cd /opt/carla_msgs && source /opt/ros/humble/setup.bash \
 && colcon build && rm -rf build log

# 3) Normal user "dev" with YOUR user id, so files created inside belong to you
RUN (getent group ${USER_GID} || groupadd -g ${USER_GID} dev) \
 && useradd -m -u ${USER_UID} -g ${USER_GID} -s /bin/bash dev \
 && echo "dev ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/dev \
 && echo "source /ros_env.sh" >> /home/dev/.bashrc
# --chmod: readable by user "dev", whatever the file permissions are on your PC
COPY --chmod=755 ros_env.sh entrypoint.sh /

USER dev
WORKDIR /ws
ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
