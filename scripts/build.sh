#!/bin/bash
# Build the Docker images: the first time, or after changing a Dockerfile.
# Your code is NOT compiled here: each container compiles its own when it starts.
#   ./scripts/build.sh              everything except CARLA (the first time about 10 minutes)
#   ./scripts/build.sh planning     one part only: control, planning, perception or webdrivesim
#   ./scripts/build.sh carla        the connection to CARLA (only if you use CARLA)

source "$(dirname "$0")/common.sh"
set -e                                                   # stop at the first error

WHAT="$*"
if [ -z "$WHAT" ]; then WHAT="webdrivesim $PARTS"; fi     # nothing given = everything except CARLA
if [ "$WHAT" = carla ]; then WHAT=carla_bridge; fi       # the CARLA container is called carla_bridge

docker compose -f common/docker/base.yaml --env-file .env build base   # 1. the base image (seconds if already built)
docker compose build $WHAT                                             # 2. the images of the parts, on top of it
echo "Done."
