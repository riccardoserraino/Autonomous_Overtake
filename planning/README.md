← [Main README](../README.md)

# planning

Decides when to overtake and which path to follow: stay behind, change lane, pass, come back.

| | Topic | Meaning |
|---|---|---|
| reads | `/carla/ego_vehicle/odometry` | our car: position and speed |
| reads | `/carla/ego_vehicle/waypoints` | centre line of our lane |
| reads | `/carla/ego_vehicle/objects` | the other cars |
| reads | `/webdrivesim/ego_vehicle/lane_state` | lane information (below) |
| sends | `/planning/path` | the path that `control` will follow |

## Build and run

```bash
./scripts/build.sh planning        # once, or after a change to planning/docker/Dockerfile
./scripts/start.sh planning        # simulator + only planning, then open http://localhost:8080
./scripts/shell.sh planning        # a terminal inside its container
```
In *Drive & test* choose **Manual**: you drive, and check that the path makes sense.

## Test it before writing code

With `planning` running and the page open:
```bash
./scripts/shell.sh planning
ros2 topic hz /carla/ego_vehicle/waypoints
```
If it prints `average rate`, everything is ready. `Ctrl+C` stops it.

## The 12 numbers of `lane_state`

```
[0] offset from lane centre (m, + left)   [1] heading error (rad)          [2] curvature (1/m)
[3] lane width (m)                        [4] lane number from the right (1 = rightmost)
[5] left marking   [6] right marking (0 none, 1 broken, 2 solid)
[7] lanes on the left, same direction     [8] lanes on the right           [9] distance along the road (m)
[10] speed limit (km/h)                   [11] oncoming lanes
```

## Write the code

The code goes in `planning/src/`. How to create, compile and launch it: [docs/DOCKER.md](../docs/DOCKER.md#add-code-to-a-part).
