← [Main README](../README.md)

# scripts

Run them from the `TakeOver` folder. Each script explains itself in the comments at its top.

## Setup (once)

| Command | What it does |
|---|---|
| `./scripts/build.sh` | build all the Docker images except CARLA (about 10 minutes) |
| `./scripts/build.sh carla` | build the connection to CARLA (only if you use CARLA) |

## Use

| Command | What it does |
|---|---|
| `./scripts/start.sh webdrivesim` | start WebDriveSim + `control`, `planning`, `perception`, in the background |
| `./scripts/carla.sh` | start CARLA on your PC (keep the terminal open). `--docker` = in Docker, NVIDIA only |
| `./scripts/start.sh carla` | start the connection to CARLA + our parts (CARLA must be running) |
| `./scripts/drive_keyboard.sh webdrivesim` | drive by hand (or `carla`); `control` and `planning` are stopped |
| `./scripts/rviz.sh` | open RViz with our view |
| `./scripts/shell.sh` | open a terminal with ROS 2 |
| `./scripts/shell.sh planning` | open a terminal inside one part |
| `./scripts/stop.sh` | stop everything |

## After a change

| Command | When |
|---|---|
| `./scripts/restart.sh planning` | you changed the code of one part, or its `docker/compose.yaml`: compile, restart, show its log |
| `./scripts/build.sh planning` | you changed the `docker/Dockerfile` of one part: rebuild its image, then `restart.sh planning` |

`common.sh` is loaded by the other scripts: you never run it. It holds `PARTS`, the list of our parts.
The same commands without the scripts (plain `docker compose`): [main README, section 4](../README.md#run-the-containers).
