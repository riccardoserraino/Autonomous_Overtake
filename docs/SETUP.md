← [Main README](../README.md)

# Setup

For Ubuntu 22.04 and 24.04. You do this once.

## 1. Install Docker

Install it from the [Docker website](https://docs.docker.com/engine/install/ubuntu/), then
[enable it without `sudo`](https://docs.docker.com/engine/install/linux-postinstall/).

## 2. Download and build

```bash
cd ~/Desktop
git clone https://github.com/riccardoserraino/Autonomous_Overtake.git TakeOver
cd TakeOver
./scripts/build.sh
```
It takes about 10 minutes and ends with `Done.`

From now on, run every command from the `TakeOver` folder.

## 3. Test the environment

Drive the car with the keyboard:
```bash
./scripts/drive_keyboard.sh
```
1. Open http://localhost:8080. After a few seconds the top of the page says **ROS connected**.
2. On the left, in *Drive & test*, choose **Manual** and click on the road.
3. Drive: `W` throttle, `S` brake, `A` / `D` steer.

If the car moves, Docker, ROS and the simulator work. Stop everything with:
```bash
./scripts/stop.sh
```

## Next

- Understand the containers: [DOCKER.md](DOCKER.md)
- Use the simulators: [WEBDRIVESIM.md](WEBDRIVESIM.md), [CARLA.md](CARLA.md) (optional, heavy)
