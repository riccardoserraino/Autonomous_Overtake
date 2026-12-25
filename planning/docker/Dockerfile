# Image of planning = the base image (common/docker/Dockerfile) + the libraries only planning needs.
# Already in the base: ROS 2 Humble, Eigen, numpy, the message types. Add only what is missing.
# After a change:  ./scripts/build.sh planning   then   ./scripts/restart.sh planning
FROM overtake/base:humble
USER root

# System and ROS libraries (apt), one per line. ROS packages are called ros-humble-<name>.
# Example: scipy, for optimization and splines. casadi (pip, below) is for MPC.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3-scipy \
    && rm -rf /var/lib/apt/lists/*

# Python libraries (pip), one per line. Keep "numpy<2": ROS 2 Humble needs numpy 1.
RUN pip3 install --no-cache-dir \
        "numpy<2" \
        casadi

USER dev
