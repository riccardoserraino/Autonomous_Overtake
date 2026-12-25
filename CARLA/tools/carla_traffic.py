"""
carla_traffic.py — sets up an overtaking test in CARLA.

  * moves the ego vehicle (spawned by the bridge) to a straight road
  * spawns a SLOW car ahead of it in the same lane
  * optionally (--oncoming) uses a two-way road and spawns an oncoming car

Keep the script running: the Traffic Manager that drives the NPCs lives in this
process. Ctrl+C removes the NPCs.

Theory
  Traffic Manager (TM) = CARLA's built-in autopilot for NPC vehicles.
  The ROS bridge runs CARLA in SYNCHRONOUS mode (the bridge calls world.tick()),
  so the TM must be synchronous too, otherwise NPCs move inconsistently.
  This script never ticks the world: the bridge does.

Usage (in ./scripts/shell.sh carla_bridge, while ./scripts/start.sh carla is running):
  python3 /ws/tools/carla_traffic.py                     # multi-lane road, same direction (Town04)
  python3 /ws/tools/carla_traffic.py --oncoming          # two-way road (CARLA_TOWN=Town02 or Town07)
  python3 /ws/tools/carla_traffic.py --lead-speed 40 --lead-distance 60
"""
import argparse
import os
import time

import carla


def find_ego(world, role_name):
    for actor in world.get_actors().filter('vehicle.*'):
        if actor.attributes.get('role_name') == role_name:
            return actor
    return None


def heading_change(wp_a, wp_b):
    """Absolute yaw difference in degrees, wrapped to [0, 180]."""
    return abs((wp_b.transform.rotation.yaw - wp_a.transform.rotation.yaw + 180.0) % 360.0 - 180.0)


def find_start(world_map, oncoming, straight_length):
    """First spawn point whose lane is straight for `straight_length` metres and whose
    left lane is a driving lane in the wanted direction (same or opposite)."""
    for sp in world_map.get_spawn_points():
        wp = world_map.get_waypoint(sp.location)
        left = wp.get_left_lane()
        if wp.is_junction or left is None or left.lane_type != carla.LaneType.Driving:
            continue
        opposite = left.lane_id * wp.lane_id < 0
        if opposite != oncoming:
            continue
        ahead = wp.next(straight_length)
        if ahead and heading_change(wp, ahead[0]) < 5.0:
            return wp
    return None


def spawn_npc(world, tm, transform, speed_kmh, name):
    bp = world.get_blueprint_library().find('vehicle.audi.tt')
    bp.set_attribute('role_name', name)
    transform.location.z += 0.5                     # avoid collision with the ground
    actor = world.try_spawn_actor(bp, transform)
    if actor is None:
        print('could not spawn', name)
        return None
    actor.set_autopilot(True, tm.get_port())
    tm.auto_lane_change(actor, False)               # it stays in its lane
    if hasattr(tm, 'set_desired_speed'):            # CARLA >= 0.9.14
        tm.set_desired_speed(actor, speed_kmh)
    else:                                           # older: % slower than the speed limit
        tm.vehicle_percentage_speed_difference(actor, 100.0 * (1.0 - speed_kmh / 90.0))
    print('spawned %s at %.0f km/h' % (name, speed_kmh))
    return actor


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--host', default=os.environ.get('CARLA_HOST', 'localhost'))
    ap.add_argument('--port', type=int, default=int(os.environ.get('CARLA_PORT', '2000')))
    ap.add_argument('--role-name', default='ego_vehicle')
    ap.add_argument('--lead-distance', type=float, default=50.0, help='m ahead of the ego')
    ap.add_argument('--lead-speed', type=float, default=50.0, help='km/h')
    ap.add_argument('--oncoming', action='store_true', help='two-way road + oncoming car')
    ap.add_argument('--oncoming-distance', type=float, default=400.0, help='m ahead of the ego')
    ap.add_argument('--oncoming-speed', type=float, default=60.0, help='km/h')
    args = ap.parse_args()

    client = carla.Client(args.host, args.port)
    client.set_timeout(20.0)
    world = client.get_world()
    world_map = world.get_map()

    ego = None
    while ego is None:                               # wait for the bridge to spawn it
        ego = find_ego(world, args.role_name)
        if ego is None:
            print('waiting for the ego vehicle (is ./scripts/start.sh carla running?)')
            time.sleep(2.0)

    start = find_start(world_map, args.oncoming, args.lead_distance + 250.0)
    if start is None:
        print('no suitable straight road on map %s; try another TOWN' % world_map.name)
        return

    tm = client.get_trafficmanager(8000)
    tm.set_synchronous_mode(True)

    # 1) teleport the ego and stop it
    tf = start.transform
    tf.location.z += 0.5
    ego.set_transform(tf)
    ego.set_target_velocity(carla.Vector3D(0.0, 0.0, 0.0))

    # 2) slow car ahead in the same lane
    npcs = [spawn_npc(world, tm, start.next(args.lead_distance)[0].transform, args.lead_speed, 'lead')]

    # 3) oncoming car in the opposite lane (its transform already points towards us)
    if args.oncoming:
        far = start.next(args.oncoming_distance)
        if far and far[0].get_left_lane() is not None:
            npcs.append(spawn_npc(world, tm, far[0].get_left_lane().transform,
                                  args.oncoming_speed, 'oncoming'))

    print('scenario ready on %s. Ctrl+C to remove the NPCs.' % world_map.name)
    try:
        while True:
            time.sleep(1.0)
    except KeyboardInterrupt:
        pass
    finally:
        for actor in npcs:
            if actor is not None:
                actor.destroy()
        print('NPCs removed')


if __name__ == '__main__':
    main()
