← [Main README](../README.md)

# CARLA guide

CARLA is a realistic simulator (full physics, cameras, radar, lidar). It runs **on your PC, outside Docker**;
our containers connect to it on port 2000.

```
your PC:  CARLA 0.9.16 (./scripts/carla.sh)  ◄── port 2000 ──►  Docker: carla_bridge + control + planning + perception
```

Develop in [WebDriveSim](WEBDRIVESIM.md) and use CARLA to validate: the topics are the same, so the code doesn't change.
Before you start, the [main setup](../README.md#1-setup-once) must be done.

---

## Setup (once)

### Step 1: Install the GPU driver

Pick **your** case.

**A) NVIDIA card**
```bash
sudo apt update
sudo ubuntu-drivers install
sudo apt install vulkan-tools
sudo reboot
```
After the reboot, check:
```bash
nvidia-smi                 # must show your card
vulkaninfo --summary       # must list your NVIDIA GPU
```

**B) Integrated GPU (Intel Iris/UHD, AMD Radeon in a Ryzen)**
```bash
sudo apt update
sudo apt install mesa-vulkan-drivers vulkan-tools
vulkaninfo --summary       # must list your GPU (not only "llvmpipe")
```

### Step 2: Download and unpack CARLA 0.9.16

Download **CARLA_0.9.16.tar.gz [Ubuntu]** from the [CARLA releases](https://github.com/carla-simulator/carla/releases)
(about 16 GB unpacked). It must be **0.9.16**, the same version as the client in our Docker image.
```bash
mkdir -p ~/carla
tar -xzf ~/Downloads/CARLA_0.9.16.tar.gz -C ~/carla
```
Using another folder? Set `CARLA_ROOT=/path/to/carla` in `.env`.

### Step 3: Build our connection to CARLA (about 10 minutes)

```bash
./scripts/build.sh carla
```

### Step 4: First test

```bash
./scripts/carla.sh
```
Wait until it stops printing (the first time it takes a few minutes). With `GRAPHICS=low` no window opens: that is normal.
`Ctrl+C` closes it.

---

## Run a session

Never run the two simulators together: run `./scripts/stop.sh` first.

1. **Terminal 1:** start CARLA, keep the terminal open and wait until it stops printing:
   ```bash
   ./scripts/carla.sh
   ```
   Laptop with Intel + NVIDIA? Force the NVIDIA card:
   ```bash
   __NV_PRIME_RENDER_OFFLOAD=1 __VK_LAYER_NV_optimus=NVIDIA_only ./scripts/carla.sh
   ```
2. **Terminal 2:** start our side (it refuses to start if CARLA is not running yet):
   ```bash
   ./scripts/start.sh carla
   ```
3. Check that our car is in the world: look for *Created EgoVehicle* (`Ctrl+C` stops watching):
   ```bash
   docker compose logs -f carla_bridge
   ```
4. Stop: `./scripts/stop.sh` in terminal 2, then `Ctrl+C` in terminal 1. Errors printed by CARLA while it closes are normal.

### Restart CARLA

Needed when it freezes, or after changing `GRAPHICS` or `CARLA_TOWN` in `.env`:
```bash
./scripts/stop.sh            # terminal 2
                             # Ctrl+C in terminal 1, then:
./scripts/carla.sh           # terminal 1: wait until it stops printing
./scripts/start.sh carla     # terminal 2
```

---

## Drive with the keyboard

1. **Terminal 1:** `./scripts/carla.sh`
2. **Terminal 2:** `./scripts/drive_keyboard.sh carla`. After about 30 seconds a window opens.
3. Click on the window, press **`B`** to take control, then drive with `W` `A` `S` `D` (`H` = help).
4. Stop: close the window, `./scripts/stop.sh` in terminal 2, `Ctrl+C` in terminal 1.

The script stops `control` and `planning` (our code must not drive while you do) and turns cameras and drawing on,
whatever `GRAPHICS` says. Window size: `KEYBOARD_WINDOW_SIZE` in `.env` (smaller = faster, e.g. `640x360`).

---

## Graphics

Set `GRAPHICS` in `.env`, then [restart CARLA](#restart-carla):

| `GRAPHICS=` | Window | Quality | Drawing | Cameras on our car |
|---|---|---|---|---|
| `low` (default) | no | Low | **off**: the GPU rests, physics and our code still run | no |
| `medium` | 960x540 | Low | on | no |
| `high` | 1280x720 | Epic | on | yes |

With `low`, watch the car in RViz (`./scripts/rviz.sh`). Cameras need drawing: with `low` their images would be empty.

---

## Our car and its sensors

Our car is described in a JSON file in [`CARLA/src/carla_bringup/config/`](../CARLA/src/carla_bringup/config).
You add a sensor with one line, **no new node**: the bridge creates it and publishes `/carla/ego_vehicle/<id>`.

| File | Used when |
|---|---|
| `carla_ego_light.json` | cameras off (`low`, `medium`): GNSS, IMU, collision, exact data |
| `carla_ego.json` | cameras on (`high`): the same + 2 cameras + front radar |

Example: a radar looking behind on the left (x forward, y left, z up, in m; angles in degrees):
```json
{"type": "sensor.other.radar", "id": "radar_rear_left",
 "horizontal_fov": 120.0, "vertical_fov": 4.0, "range": 120.0, "points_per_second": 30000,
 "spawn_point": {"x": -2.3, "y": 0.8, "z": 0.7, "roll": 0.0, "pitch": 0.0, "yaw": 150.0}},
```
Apply with `./scripts/restart.sh carla_bridge`. The `sensor.pseudo.*` lines give exact data from the simulator (`objects`, `odometry`, ...).

---

## Traffic for tests

With CARLA and our side running:
```bash
./scripts/shell.sh carla_bridge
python3 tools/carla_traffic.py               # a slow car 50 m ahead of ours
python3 tools/carla_traffic.py --oncoming    # two-way road + an oncoming car (Town02 or Town07)
```
Keep it running while you test. `Ctrl+C` removes the cars.

---

## Towns

Set the town in `.env` (e.g. `CARLA_TOWN=Town04_Opt`), then [restart CARLA](#restart-carla).

| Town | Road | Needs AdditionalMaps |
|---|---|---|
| `Town04` / `Town04_Opt` | highway loop, several lanes (`_Opt` = lighter) | no |
| `Town06` | long multi-lane roads | yes |
| `Town02` | two-way roads, dashed and solid lines | no |
| `Town07` | two-way rural roads | yes |

**AdditionalMaps:** download **AdditionalMaps_0.9.16.tar.gz** from the same release page, then:
```bash
tar -xzf ~/Downloads/AdditionalMaps_0.9.16.tar.gz -C ~/carla
```

---

## CARLA in Docker (NVIDIA cards only)

Docker downloads CARLA for you, so you can skip Step 2. You need the NVIDIA driver (Step 1 A) and the
[NVIDIA Container Toolkit](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html), then once:
```bash
sudo nvidia-ctk runtime configure --runtime=docker
sudo systemctl restart docker
```
Then start CARLA with `./scripts/carla.sh --docker` instead of `./scripts/carla.sh`. Everything else is the same.
With an integrated GPU use CARLA on your PC: this container has no drivers for it.

---

## If something goes wrong

| Problem | What to do |
|---|---|
| `CARLA not found` | check Step 2 and `CARLA_ROOT` in `.env` |
| `start.sh carla` refuses to start | CARLA is not up yet: wait until `carla.sh` stops printing |
| the keyboard window is black or does not open | CARLA was still loading: wait, then run `drive_keyboard.sh carla` again |
| CARLA opened another town | `start.sh carla` loads `CARLA_TOWN` by itself: it can take minutes |
| slow or freezing | `GRAPHICS=low` in `.env`. On a laptop: charger in, `powerprofilesctl set performance` (back: `balanced`), close the browser |
