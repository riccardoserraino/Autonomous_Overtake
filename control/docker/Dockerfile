# Image of control = the base image (common/docker/Dockerfile) + the libraries only control needs.
# Already in the base: ROS 2 Humble, Eigen, numpy, the message types. Add only what is missing.
# After a change:  ./scripts/build.sh control   then   ./scripts/restart.sh control
FROM overtake/base:humble
USER root

# System and ROS libraries (apt), one per line. ROS packages are called ros-humble-<name>.
# Example: scipy, for LQR gains (scipy.linalg) and filters.
RUN apt-get update && apt-get install -y --no-install-recommends \
        python3-scipy \
    && rm -rf /var/lib/apt/lists/*

# Python libraries (pip), one per line. Keep "numpy<2": ROS 2 Humble needs numpy 1.
RUN pip3 install --no-cache-dir \
        "numpy<2"

USER dev
