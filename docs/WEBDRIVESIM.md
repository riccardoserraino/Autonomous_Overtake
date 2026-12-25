← [Main README](../README.md)

# WebDriveSim guide

Our light simulator. It runs **in your browser**, starts in seconds, and uses the same ROS 2 topics as CARLA,
so our code runs on both unchanged.

```
browser page (3D, traffic, sensors) ◄── port 9090 ──► Docker: webdrivesim ◄── ROS 2 ──► control, planning, perception
        ▲
   http://localhost:8080
```

---

## Browser (once)

Nothing to download besides the [main setup](../README.md#1-setup-once).
Use Chrome or Firefox with **hardware acceleration on** (Chrome: Settings → System).
To check it, open `chrome://gpu`: it must say *WebGL: Hardware accelerated*.
If the page stutters: *Quality: Low* at the top of the page, or a smaller browser window.

---

## Run a session

```bash
./scripts/start.sh webdrivesim      # simulator + our parts
```
Open http://localhost:8080. In step 5 *Drive & test* choose who drives:

| Mode | Who drives |
|---|---|
| **ROS 2 node** (default) | our code |
| **Manual** | you: `W`/`S` throttle/brake · `A`/`D` steer · `Z`/`X` blinkers · `Tab` camera · `R` restart · `H` help |
| **Autopilot** | the simulator's demo driver |

Reloading the page restarts the scenario. Stop with `./scripts/stop.sh`.
To drive by hand with our parts stopped, start with `./scripts/drive_keyboard.sh webdrivesim` instead.

---

## Example worlds

| World | Situation |
|---|---|
| `empty_highway.json` | nobody: lane keeping |
| `superstrada_traffic.json` | slow truck and traffic, same direction |
| `motorway_overtake.json` | slow truck ahead, fast car arriving from behind |
| `rural_overtake.json` | two-way road, cars coming towards you |

They are in [`webdrivesim/maps/`](../webdrivesim/maps/). Choose one with `WEBDRIVESIM_WORLD` in `.env` ([Settings](#settings-env)).

---

## Create your own world

1. Start only the simulator and open http://localhost:8080:
   ```bash
   ./scripts/drive_keyboard.sh webdrivesim
   ```
2. Build the world with the 5 steps at the top of the page:

   | Step | What you set |
   |---|---|
   | 1 Vehicle | our car: compact, sedan, SUV, van |
   | 2 Sensors | radar, camera, lidar, GNSS, IMU: position, range, noise |
   | 3 World & road | a preset (Motorway, Superstrada, Rural) or your own: straight, curve, S-curve, hairpin, hills, speed limits |
   | 4 Traffic & start | where our car starts; other cars (lane, distance, speed); random traffic with a seed |
   | 5 Drive & test | try it: Manual, Autopilot or ROS 2 node |

3. Press **Export world** (top right) and give it a name, e.g. `my_test`.
   You get `my_test.json` (the scenario) and `my_test.xodr` (the road).
4. Move both files into `webdrivesim/maps/`:
   ```bash
   mv ~/Downloads/my_test.json ~/Downloads/my_test.xodr webdrivesim/maps/
   ```
5. Load it, in one of two ways:
   - **At every start:** set `WEBDRIVESIM_WORLD=my_test.json` in `.env`, then `./scripts/stop.sh` and `./scripts/start.sh webdrivesim`.
   - **Right now, without restarting:**
     ```bash
     ./scripts/shell.sh
     ros2 param set /webdrivesim_web_server world my_test.json
     ```
     The open page switches by itself.

No Docker at hand? Open `webdrivesim/web/dist/webdrivesim.html` in a browser: everything works except the link to ROS.

---

## Settings (`.env`)

| Setting | Meaning |
|---|---|
| `WEBDRIVESIM_WORLD` | world loaded at start (files in `webdrivesim/maps/`) |
| `WEBDRIVESIM_SYNC` | `true` = repeatable runs: time advances only when our code answers |
| `WEBDRIVESIM_WEB_PORT` | port of the page (8080) |
| `WEBDRIVESIM_ROS_PORT` | port the page uses to talk to ROS (9090) |

After a change: `./scripts/stop.sh`, `./scripts/start.sh webdrivesim`, then reload the page.

---

## Change the simulator itself

| Path | What it is |
|---|---|
| `web/src/` | source of the page (three.js): `main.js` interface, `sim.js` simulation, `road.js` roads, `ros.js` ROS topics, `world.js` 3D scene, `export.js` world export |
| `src/webdrivesim_bringup/` | ROS 2 package: serves the page (port 8080) and starts rosbridge (port 9090) |
| `web/dist/webdrivesim.html` | the whole page in one file |
| `maps/` | the worlds (`.json` + `.xodr`); `tools/make_worlds.mjs` regenerates the examples |
| `docker/` | its image and container |

To change it (needs Node.js 18+ on your PC):
1. Edit the files in `webdrivesim/web/src/`.
2. Rebuild the page: `./webdrivesim/scripts/build_web.sh`
3. Apply: `./scripts/restart.sh webdrivesim`, then reload the page.
