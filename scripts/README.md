← [Main README](../README.md)

# Scripts

Run them from the `TakeOver` folder.

| Command | What it does |
|---|---|
| `./scripts/build.sh` | build all the images, except CARLA (once) |
| `./scripts/build.sh planning` | build one image: `control`, `planning`, `perception`, `webdrivesim` or `carla` |
| `./scripts/start.sh` | start the simulator + all the parts |
| `./scripts/start.sh planning` | start the simulator + only that part |
| `./scripts/restart.sh planning` | start that container again, for example after building its image, and show its messages (`Ctrl+C` leaves them) |
| `./scripts/stop.sh` | stop everything (one part: `./scripts/stop.sh planning`) |
| `./scripts/drive_keyboard.sh` | drive by hand: only the simulator runs |
| `./scripts/shell.sh planning` | terminal inside a running part (no name = general ROS 2 terminal) |
| `./scripts/carla.sh` | start CARLA on your PC |

**With CARLA** add the word `carla`: `./scripts/start.sh carla`, `./scripts/start.sh carla planning`, `./scripts/drive_keyboard.sh carla`.

`common.sh` is used by the other scripts: don't run it and don't delete it.

Which containers each command turns on: [docs/DOCKER.md](../docs/DOCKER.md).
