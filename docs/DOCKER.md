← [Main README](../README.md)

# How the containers work

- An **image** is an installed system on disk. A **container** is a running image.
- Every part has its own image and its own container. They run side by side and talk through ROS 2 topics.
- All the images are built on one **base image** (ROS 2 Humble and common libraries). The base itself never runs.

| Container | What it does |
|---|---|
| `webdrivesim` | WebDriveSim and its link to ROS |
| `carla_bridge` | link between ROS and CARLA (CARLA itself runs on your PC, outside Docker) |
| `control`, `planning`, `perception` | our code |
| `dev` | extra terminal with ROS 2 |

## What each script turns on

| Command | Containers that run |
|---|---|
| `./scripts/drive_keyboard.sh` | `webdrivesim` |
| `./scripts/start.sh` | `webdrivesim` + `control` + `planning` + `perception` |
| `./scripts/start.sh planning` | `webdrivesim` + `planning` |
| `./scripts/drive_keyboard.sh carla` | `carla_bridge` |
| `./scripts/start.sh carla` | `carla_bridge` + `control` + `planning` + `perception` |
| `./scripts/start.sh carla planning` | `carla_bridge` + `planning` |
| `./scripts/restart.sh planning` | starts `planning` again, the others are not touched |
| `./scripts/shell.sh` | `dev` |
| `./scripts/stop.sh` | none: everything stops |

`start.sh` does this:
1. stops the simulator and the parts that were running;
2. starts the simulator container;
3. starts the parts you named (no name = all three);
4. each part compiles the code in its `src/` folder, then waits. You [start your code by hand](#add-code-to-a-part).

To see what is running: `docker compose ps`

## What to run after a change

| You changed | Run |
|---|---|
| code in `planning/src/` | compile and launch it inside the container ([steps](#after-each-change)) |
| `planning/docker/compose.yaml` | `./scripts/restart.sh planning` |
| `planning/docker/Dockerfile` | `./scripts/build.sh planning`, then `./scripts/restart.sh planning` |
| `common/docker/Dockerfile` (the base) | `./scripts/build.sh`, then `./scripts/start.sh` |
| `.env` | `./scripts/stop.sh`, then `./scripts/start.sh` |

Changing the Dockerfile of one part rebuilds **only that part**.
Changing the base rebuilds all of them (CARLA apart: `./scripts/build.sh carla`).

While you work on your code, the containers stay on: no need to stop or restart them.

## Add code to a part

Example with `control`. For the other parts, just change the name.

- Your code stays on your PC: the folder `control/` is `/ws` inside the container.
- **Leave `command: sleep infinity`** in the part's `docker/compose.yaml`. It keeps the container on and ready, without running your code.
- For now you start your code by hand, with your launch file. Later, new scripts will do it for you.

Start the part and open a terminal inside its container:
```bash
./scripts/start.sh control
./scripts/shell.sh control
```

### Once: create the package

In the terminal inside the container:
```bash
mkdir -p /ws/src && cd /ws/src
ros2 pkg create overtake_control --build-type ament_cmake --node-name control_node \
    --dependencies rclcpp nav_msgs derived_object_msgs carla_msgs
mkdir overtake_control/launch
```
Write your launch file in that `launch/` folder, for example `control.launch.py`.
So that ROS finds it, add this line to `CMakeLists.txt`, before `ament_package()`:
```cmake
install(DIRECTORY launch DESTINATION share/${PROJECT_NAME})
```

### After each change

In the terminal inside the container:
```bash
cd /ws
colcon build --symlink-install                        # compile
source install/setup.bash                             # let ROS find the new code
ros2 launch overtake_control control.launch.py
```
`Ctrl+C` stops your code. The container stays on, so you can edit and repeat.

The container also compiles when it starts. If the code has an error it doesn't start: fix the error on your PC,
then run `./scripts/restart.sh control`.

## Add a library to a part

Write its name in `planning/docker/Dockerfile`, on its own line ending with ` \`, then build and restart the part.
