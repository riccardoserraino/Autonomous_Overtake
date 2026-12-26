← [Main README](../README.md)

# control

Drives the car: it follows a path at the right speed and keeps a safe distance.

| | Topic | Meaning |
|---|---|---|
| reads | `/carla/ego_vehicle/odometry` | our car: position and speed |
| reads | `/carla/ego_vehicle/waypoints` | centre line of our lane |
| reads | `/carla/ego_vehicle/objects` | the other cars |
| sends | `/carla/ego_vehicle/vehicle_control_cmd` | throttle 0..1, brake 0..1, steer -1..1 (+1 = full right) |

Only `control` sends commands to the car.

## Build and run

```bash
./scripts/build.sh control        # once, or after a change to control/docker/Dockerfile
./scripts/start.sh control        # simulator + only control, then open http://localhost:8080
./scripts/shell.sh control        # a terminal inside its container
```
In *Drive & test* leave **ROS 2 node**: your code drives.

## Test it before writing code

With `control` running and the page open:
```bash
./scripts/shell.sh control
ros2 topic pub -r 20 /carla/ego_vehicle/vehicle_control_cmd carla_msgs/msg/CarlaEgoVehicleControl '{throttle: 0.5}'
```
If the car accelerates, everything is ready. `Ctrl+C` stops it.

## Write the code

The code goes in `control/src/`. How to create, compile and launch it: [docs/DOCKER.md](../docs/DOCKER.md#add-code-to-a-part).
