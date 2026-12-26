← [Main README](../README.md)

# perception

Finds the other cars from the sensors: where they are and how fast they go.

| | Topic | Meaning |
|---|---|---|
| reads | `/carla/ego_vehicle/radar_front`, `lidar` | sensors, with noise |
| reads | `/carla/ego_vehicle/odometry` | our car: position and speed |
| compare with | `/carla/ego_vehicle/objects` | the exact cars, given by the simulator |

Until this part exists, `planning` and `control` use the exact cars, so nobody has to wait for it.

## Build and run

```bash
./scripts/build.sh perception        # once, or after a change to perception/docker/Dockerfile
./scripts/start.sh perception        # simulator + only perception, then open http://localhost:8080
./scripts/shell.sh perception        # a terminal inside its container
```
In *Drive & test* choose **Manual**: you drive, and compare your cars with the exact ones.

## Test it before writing code

With `perception` running and the page open:
```bash
./scripts/shell.sh perception
ros2 topic hz /carla/ego_vehicle/radar_front
```
If it prints `average rate`, everything is ready. `Ctrl+C` stops it.

## Write the code

The code goes in `perception/src/`. How to create, compile and launch it: [docs/DOCKER.md](../docs/DOCKER.md#add-code-to-a-part).
