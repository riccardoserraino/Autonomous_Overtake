← [Main README](../README.md)

# WebDriveSim

Our light simulator. It runs in the browser and uses the same ROS 2 topics as CARLA, so the same code runs on both.
Do the [setup](SETUP.md) first.

## Run it

```bash
./scripts/start.sh               # simulator + all our parts (only one: ./scripts/start.sh planning)
```
Open http://localhost:8080. In *Drive & test* choose who drives:

| Mode | Who drives |
|---|---|
| **ROS 2 node** (default) | our code, once you launch it ([how](DOCKER.md#add-code-to-a-part)) |
| **Manual** | you: `W` / `S` throttle, brake · `A` / `D` steer · `R` restart · `H` help |
| **Autopilot** | the simulator's demo driver |

- Drive by hand, without our code: `./scripts/drive_keyboard.sh`
- Stop: `./scripts/stop.sh`
- Slow PC: choose *Quality: Low* at the top of the page.

## Choose a map

| Map | Situation |
|---|---|
| `empty_highway.json` | nobody else on the road |
| `superstrada_traffic.json` | slow truck and traffic, same direction |
| `motorway_overtake.json` | slow truck ahead, fast car coming from behind |
| `rural_overtake.json` | two-way road, cars coming towards you |

The maps are in [`webdrivesim/maps/`](../webdrivesim/maps). Two ways to load one:

- **At every start:** set `WEBDRIVESIM_WORLD=superstrada_traffic.json` in `.env`, then stop and start again.
- **Right now**, while the simulator runs (the open page changes by itself):
  ```bash
  ./scripts/shell.sh
  ros2 param set /webdrivesim_web_server world superstrada_traffic.json
  ```

## Create your own map

1. Start only the simulator and open http://localhost:8080:
   ```bash
   ./scripts/drive_keyboard.sh
   ```
2. Follow the 5 steps at the top of the page:

   | Step | What you set |
   |---|---|
   | 1 Vehicle | our car: compact, sedan, SUV, van |
   | 2 Sensors | leave the default values |
   | 3 World & road | a ready road (Motorway, Superstrada, Rural) or your own: straights, curves, hills, speed limits |
   | 4 Traffic & start | where our car starts, and the other cars: lane, distance, speed |
   | 5 Drive & test | try it |

3. Press **Export world** (top right) and give it a name, for example `my_test`.
   You get two files: `my_test.json` (the traffic) and `my_test.xodr` (the road).
4. Move both into the maps folder:
   ```bash
   mv ~/Downloads/my_test.json ~/Downloads/my_test.xodr webdrivesim/maps/
   ```
5. Load `my_test.json` as in [Choose a map](#choose-a-map).
