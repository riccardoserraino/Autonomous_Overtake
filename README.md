# TakeOver: autonomous overtaking

ROS 2 software that drives a car on a highway and overtakes, plus two simulators to test it.
Everything runs in Docker, so you don't install ROS on your PC.

| Simulator | What it is | When to use it |
|---|---|---|
| **WebDriveSim** | ours, light, runs in the browser | every day |
| **CARLA 0.9.16** | realistic, heavy, needs a good GPU | to validate at the end |

Guides: [WebDriveSim](docs/WEBDRIVESIM.md) (maps, scenarios) · [CARLA](docs/CARLA.md) (install, sensors, towns)

---

## 1. Setup (once)

For Ubuntu 22.04 and 24.04.

**Step 1: install Docker** with the [official guide](https://docs.docker.com/engine/install/ubuntu/), section *Install using the apt repository*.

**Step 2: use it without `sudo`**, then **log out and log in again**:
```bash
sudo usermod -aG docker $USER
```
Check:
```bash
docker run hello-world       # prints "Hello from Docker!"
docker compose version       # must be 2.24 or newer
```

**Step 3: download the project and build it** (about 10 minutes the first time):
```bash
cd ~/Desktop
git clone https://github.com/riccardoserraino/Autonomous_Overtake.git TakeOver
cd TakeOver
./scripts/build.sh
```
It must end with `Done.` From now on, run every command from this `TakeOver` folder.

---

## 2. First test: drive with the keyboard

### WebDriveSim

1. Start the simulator:
   ```bash
   ./scripts/drive_keyboard.sh
   ```
2. Open **http://localhost:8080** (if it doesn't load, wait 20 seconds and reload). The top of the page must say **ROS connected**.
3. On the left, in *Drive & test*, choose **Manual**, then click on the road.
4. Drive: `W` throttle, `S` brake, `A` / `D` steer, `R` restart, `H` help.
5. Stop: `./scripts/stop.sh`

If the car moves, Docker, ROS and the simulator all work.

### CARLA

Install it first: [CARLA guide](docs/CARLA.md).

1. **Terminal 1:** start CARLA and wait until it stops printing. No window opens: that is normal.
   ```bash
   ./scripts/carla.sh
   ```
2. **Terminal 2:** after about 30 seconds a window opens.
   ```bash
   ./scripts/drive_keyboard.sh carla
   ```
3. Click on the window, press **`B`** to take control, then drive with `W` `A` `S` `D`.
4. Stop: close the window, `./scripts/stop.sh` in terminal 2, `Ctrl+C` in terminal 1.

---

## 3. The commands

| Command | What it does |
|---|---|
| `./scripts/build.sh` | build everything (once). CARLA apart: `./scripts/build.sh carla` |
| `./scripts/start.sh` | WebDriveSim + all our parts, then open http://localhost:8080 |
| `./scripts/start.sh planning` | WebDriveSim + **only** that part (or `control`, `perception`) |
| `./scripts/restart.sh planning` | after a change to its code: compile it and start it again. `Ctrl+C` leaves the log, the part keeps running |
| `./scripts/stop.sh` | stop everything |
| `./scripts/drive_keyboard.sh` | drive by hand |

**With CARLA:** run `./scripts/carla.sh` in another terminal, then add the word `carla`:
`./scripts/start.sh carla`, `./scripts/start.sh carla planning`, `./scripts/drive_keyboard.sh carla`.

---

## 4. Docker in short

- Every part has **its own container**, so each one can run alone.
- **Your code stays on your PC**: `planning/` is the folder `/ws` inside the container. At every start the container compiles
  `src/`, then runs the `command` written in `planning/docker/compose.yaml`.
- **Libraries** are in the part's `Dockerfile`. All parts start from the same base image (`common/docker/Dockerfile`): ROS 2 Humble, RViz, messages.

---

## 5. Work on one part (control, planning, perception)

For now each part contains only `docker/`: the code is yours to write.

### Run only that part

```bash
./scripts/start.sh planning
```
Only the simulator and `planning` run, so you don't need the code of the others:

| Part | Who drives (*Drive & test* in the page) | What you check |
|---|---|---|
| `control` | your code: **ROS 2 node** | the car follows the lane centre (`waypoints`) |
| `planning` | you: **Manual** | the path it publishes makes sense while you drive |
| `perception` | you: **Manual** | its cars match the exact ones in `/carla/ego_vehicle/objects` |

### Test a part before writing its code

It shows that the container, ROS and the link to the simulator work. Example with `control`:

1. `./scripts/start.sh control`, then open http://localhost:8080
2. Open a terminal inside the part: `./scripts/shell.sh control`
3. Run the command of that part (`Ctrl+C` stops it, `exit` leaves):

| Part | Command | It works if |
|---|---|---|
| `control` | `ros2 topic pub -r 20 /carla/ego_vehicle/vehicle_control_cmd carla_msgs/msg/CarlaEgoVehicleControl '{throttle: 0.5}'` | the car accelerates |
| `planning` | `ros2 topic hz /carla/ego_vehicle/waypoints` | it prints `average rate` |
| `perception` | `ros2 topic hz /carla/ego_vehicle/radar_front` | it prints `average rate` |

### Add your code

1. Open a terminal inside the part, as above, and create a package (for Python: `--build-type ament_python` and `rclpy`):
   ```bash
   mkdir -p /ws/src && cd /ws/src
   ros2 pkg create overtake_planning --build-type ament_cmake --node-name planning_node \
       --dependencies rclcpp nav_msgs derived_object_msgs carla_msgs
   ```
   It appears on your PC in `planning/src/overtake_planning/`: edit it there.
2. In `planning/docker/compose.yaml` replace `command: sleep infinity` with
   ```yaml
   command: ros2 run overtake_planning planning_node
   ```
3. Compile and start: `./scripts/restart.sh planning`. The example node only prints `hello world` and stops.
   If there is a compile error, the log shows the line to fix.

### Add a library

1. Add its name to the list in `planning/docker/Dockerfile`, on its own line ending with ` \`.
2. `./scripts/build.sh planning`, then `./scripts/restart.sh planning`.

### What to run after a change

| You changed... | Run |
|---|---|
| code in `<part>/src/` or `<part>/docker/compose.yaml` | `./scripts/restart.sh <part>` |
| `<part>/docker/Dockerfile` | `./scripts/build.sh <part>`, then `./scripts/restart.sh <part>` |
| `common/docker/Dockerfile` | `./scripts/stop.sh`, `./scripts/build.sh`, then start again |
| `.env` | `./scripts/stop.sh`, then start again |

---

## 6. Topics: how the parts talk

Both simulators publish the same topics, so the same code runs on both.

| Topic | Type | Meaning |
|---|---|---|
| `/carla/ego_vehicle/odometry` | `nav_msgs/Odometry` | our car: position and speed (exact) |
| `/carla/ego_vehicle/waypoints` | `nav_msgs/Path` | centre line of our lane, ahead of the car |
| `/carla/ego_vehicle/objects` | `derived_object_msgs/ObjectArray` | the other cars (exact) |
| `/webdrivesim/ego_vehicle/lane_state` | `std_msgs/Float32MultiArray` | lane info, 12 numbers (below) |
| `/carla/ego_vehicle/imu`, `gnss`, `radar_front`, `lidar` | `sensor_msgs/...` | sensors, with noise |
| `/carla/ego_vehicle/vehicle_control_cmd` | `carla_msgs/CarlaEgoVehicleControl` | **to the simulator**: throttle 0..1, brake 0..1, steer -1..1 (+1 = full right) |

```
lane_state
[0] offset from lane centre (m, + left)   [1] heading error (rad)          [2] curvature (1/m)
[3] lane width (m)                        [4] lane number from the right (1 = rightmost)
[5] left marking   [6] right marking (0 none, 1 broken, 2 solid)
[7] lanes on the left, same direction     [8] lanes on the right           [9] distance along the road (m)
[10] speed limit (km/h)                   [11] oncoming lanes
```

**One rule:** only one part (normally `control`) publishes `vehicle_control_cmd`. Two parts driving at once would fight.

The full list of topics is at the top of [`webdrivesim/web/src/ros.js`](webdrivesim/web/src/ros.js).
RViz already shows `/planning/path` (green) and `/planning/markers` when planning publishes them.

To look at the data, open `./scripts/shell.sh`, then:

| Goal | Command |
|---|---|
| list the topics | `ros2 topic list` |
| print one | `ros2 topic echo /carla/ego_vehicle/odometry` |
| plot values over time | `ros2 run plotjuggler plotjuggler` → *Streaming: ROS 2 Topic Subscriber* |
| record a run | `ros2 bag record -s mcap -a` (`Ctrl+C` to stop) |

---

## 7. Settings: the `.env` file

All settings are in [`.env`](.env). The most useful one is the graphics of CARLA:

| `GRAPHICS=` | What CARLA does | For |
|---|---|---|
| `low` | draws nothing; watch the car in RViz | every PC (default) |
| `medium` | small window, low quality | a quick look |
| `high` | full quality and cameras | NVIDIA card |

The single settings under `GRAPHICS` are commented (`#CARLA_WINDOW=...`). Remove the `#` only to force that one value: it wins over `GRAPHICS`.
WebDriveSim settings are in its [guide](docs/WEBDRIVESIM.md#settings-env); the page also has a *Quality* menu at the top.

---

## 8. Folders

| Folder | What it is |
|---|---|
| `control/` | drives the car: speed and steering. Only `docker/` for now |
| `planning/` | decides when and how to overtake. Only `docker/` for now |
| `perception/` | finds the other cars from the sensors. Only `docker/` for now |
| `webdrivesim/` | our simulator and its maps |
| `CARLA/` | connection to CARLA, our car and its sensors |
| `common/` | base Docker image, tool containers, RViz view |
| `scripts/` | the commands |
| `docs/` | the guides of the two simulators |

---

## 9. If something goes wrong

| Problem | What to do |
|---|---|
| `permission denied` when you use Docker | log out and log in again (Setup, Step 2) |
| `Permission denied` when you run a script | `chmod +x scripts/*.sh` |
| `The image ... is missing` | `./scripts/build.sh` (for CARLA: `./scripts/build.sh carla`) |
| the page does not open | `docker compose logs webdrivesim` |
| a part does not start, or stops | `docker compose logs <part>`: compile errors are shown there |
| I changed `GRAPHICS` and nothing happens | put the `#` back in front of the single settings in `.env`, then stop and start |
| CARLA problems | [CARLA guide → If something goes wrong](docs/CARLA.md#if-something-goes-wrong) |
| anything else | `./scripts/stop.sh`, then start again |
