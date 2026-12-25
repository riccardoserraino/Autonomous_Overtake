# Image of WebDriveSim: the base (common/docker) + rosbridge, the link between the web page and ROS.
FROM overtake/base:humble

USER root
RUN apt-get update && apt-get install -y --no-install-recommends ros-humble-rosbridge-server \
    && rm -rf /var/lib/apt/lists/*
USER dev
