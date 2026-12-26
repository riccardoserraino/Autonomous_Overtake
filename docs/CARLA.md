← [Main README](../README.md)

# CARLA

A realistic but heavy simulator, for the final tests. It runs **on your PC, outside Docker**.
Our container `carla_bridge` connects it to ROS. Do the [setup](SETUP.md) first.

## Install (once)

1. Graphics driver:
   ```bash
   sudo apt install vulkan-tools mesa-vulkan-drivers     # Intel or AMD
   sudo ubuntu-drivers install                           # NVIDIA, then reboot
   ```
2. Download **CARLA_0.9.16.tar.gz** (Ubuntu) from the [CARLA releases](https://github.com/carla-simulator/carla/releases)
   and unpack it (about 16 GB):
   ```bash
   mkdir -p ~/carla
   tar -xzf ~/Downloads/CARLA_0.9.16.tar.gz -C ~/carla
   ```
3. Build our connection (about 10 minutes):
   ```bash
   ./scripts/build.sh carla
   ```

## Run it

1. **Terminal 1:** start CARLA, keep the terminal open and wait until it stops printing:
   ```bash
   ./scripts/stop.sh             # never two simulators together
   ./scripts/carla.sh
   ```
2. **Terminal 2:** choose one:
   ```bash
   ./scripts/drive_keyboard.sh carla       # you drive
   ./scripts/start.sh carla                # all our parts
   ./scripts/start.sh carla planning       # only one part
   ```
3. **Stop:** `./scripts/stop.sh` in terminal 2, then `Ctrl+C` in terminal 1.

**With the keyboard:** after about 30 seconds a window opens. Click on it, press `B` to take control,
then drive with `W` `A` `S` `D`.

## Graphics

Set `GRAPHICS` in `.env`, then stop and start CARLA again:

| Value | What you see |
|---|---|
| `low` (default) | no window: the lightest |
| `medium` | small window, low quality |
| `high` | large window, full quality, cameras and radar on our car (NVIDIA card) |

The keyboard window works with every value.

## Towns

We use `Town04_Opt`, a highway. To try another road, change `CARLA_TOWN` in `.env`.
Some towns need the extra package **AdditionalMaps_0.9.16.tar.gz**, from the same download page: unpack it in `~/carla` too.

## Traffic test

With CARLA and `./scripts/start.sh carla` running:
```bash
./scripts/shell.sh carla_bridge
python3 tools/carla_traffic.py               # a slow car ahead of ours
python3 tools/carla_traffic.py --oncoming    # two-way road + a car coming towards us (Town02 or Town07)
```
Keep it running while you test. `Ctrl+C` removes the cars.
