# TakeOver: autonomous overtaking

**Goal:** a car that drives by itself on a highway and overtakes slower cars safely.
The software uses ROS 2 and is tested in two simulators. Everything runs in Docker.

**Start here: [docs/SETUP.md](docs/SETUP.md)** (install, build and test the environment).

## The parts

| Part | What it does | Guide |
|---|---|---|
| `control` | drives the car: speed and steering | [control/README.md](control/README.md) |
| `planning` | decides when and how to overtake | [planning/README.md](planning/README.md) |
| `perception` | finds the other cars from the sensors | [perception/README.md](perception/README.md) |

Each part has its own container, so it can be built and run alone. Example with `planning`:
```bash
./scripts/build.sh planning      # build only this part
./scripts/start.sh planning      # run the simulator + only this part
```
The containers are ready. The code of the three parts is still to be written.

## The guides

| Guide | What it is for |
|---|---|
| [docs/SETUP.md](docs/SETUP.md) | prepare your PC and check that everything works |
| [docs/DOCKER.md](docs/DOCKER.md) | how the containers work, what each script turns on, add code and libraries |
| [docs/WEBDRIVESIM.md](docs/WEBDRIVESIM.md) | our light simulator, for every day, and how to create maps |
| [docs/CARLA.md](docs/CARLA.md) | the realistic simulator, for the final tests |
| [scripts/README.md](scripts/README.md) | list of all the commands |

## Repository

```
TakeOver/
├── control/        speed and steering
├── planning/       overtaking decisions and path
├── perception/     detection of the other cars
├── webdrivesim/    our simulator and its maps
├── CARLA/          connection to CARLA
├── common/         base Docker image, shared by all the parts
├── scripts/        the commands
├── docs/           the guides
├── compose.yaml    puts all the containers together
└── .env            all the settings
```
