extends SceneTree
const Kid = preload("res://scripts/trick_or_treater.gd")
func _initialize() -> void:
 var city = CityWorld.new()
 root.add_child(city)
 await process_frame
 var a = Kid.new()
 var b = Kid.new()
 root.add_child(a)
 root.add_child(b)
 a.city_world = city
 b.city_world = city
 # A head-on crowd contact assigns the kids opposite sidesteps without pushing them instantly.
 a.position = Vector2(100, 300)
 b.position = Vector2(100, 300)
 a.waiting_at_house = false
 b.waiting_at_house = false
 var a_before_collision: Vector2 = a.position
 var b_before_collision: Vector2 = b.position
 a._handle_crowd_collision(b)
 b._handle_crowd_collision(a)
 assert(a.position == a_before_collision)
 assert(b.position == b_before_collision)
 assert(a.crowd_sidestep_direction == -b.crowd_sidestep_direction)
 assert(a.crowd_sidestep_remaining == Kid.CROWD_SIDESTEP_DISTANCE)
 assert(b.crowd_sidestep_remaining == Kid.CROWD_SIDESTEP_DISTANCE)
 assert(a._advance_crowd_sidestep(0.2))
 assert(b._advance_crowd_sidestep(0.2))
 assert((a.position - a_before_collision).dot(b.position - b_before_collision) < 0.0)
 assert(a._advance_crowd_sidestep(1.0))
 assert(b._advance_crowd_sidestep(1.0))
 assert(a.crowd_sidestep_remaining == 0.0)
 assert(b.crowd_sidestep_remaining == 0.0)
 a.waiting_at_house = true
 a._handle_crowd_collision(b)
 assert(a.crowd_sidestep_remaining == 0.0)
 a.waiting_at_house = false
 var route_target := Vector2(160, 300)
 var distance_before_route: float = a.position.distance_to(route_target)
 a._move_toward(route_target, 1.0)
 assert(a.position.distance_to(route_target) < distance_before_route)
 # Compare the optimized path check with the original eight-unit samples.
 var rng := RandomNumberGenerator.new()
 rng.seed = 42
 for i in range(1200):
  var start := Vector2(rng.randf_range(0, 5120), rng.randf_range(0, 3840))
  var target := start + Vector2(rng.randf_range(-750, 750), rng.randf_range(-750, 750))
  assert(a._direct_path_is_clear(start, target) == _reference_path_is_clear(a, start, target))
 for target in [Vector2(288, 180), Vector2(70, 300), Vector2(208, 221), Vector2(80, 300)]:
  assert(a._direct_path_is_clear(Vector2(80, 300), target) == _reference_path_is_clear(a, Vector2(80, 300), target))
 assert(not a._direct_path_is_clear(Vector2(288, 399), Vector2(288, 180)))
 assert(a.path_blocked_sample > 0)
 assert(not a._direct_path_is_clear(Vector2(287, 399), Vector2(288, 180)))
 assert(a._direct_path_is_clear(Vector2(80, 399), Vector2(80, 180)))
 var grid: AStarGrid2D = a._build_navigation()
 for y in range(grid.region.size.y):
  for x in range(grid.region.size.x):
   var cell := Vector2i(x, y)
   assert(grid.is_point_solid(cell) == a._blocked(grid.get_point_position(cell)), str(cell))
 a.position = Vector2(70, 300)
 b.position = Vector2(130, 300)
 for i in range(240):
  a._move_toward(Vector2(180, 300), 0.6)
  b._move_toward(Vector2(30, 300), 0.6)
 assert(a.position.distance_to(Vector2(180, 300)) < 1.0)
 assert(b.position.distance_to(Vector2(30, 300)) < 1.0)
 b.free()
 a.position = Vector2(288, 399)
 for i in range(1800):
  a._move_toward(Vector2(288, 180), 0.6)
 assert(a.position.distance_to(Vector2(288, 180)) < 16.0)
 var c = Kid.new()
 var d = Kid.new()
 c.position = Vector2(1000, 1000)
 d.position = c.position
 c.waiting_at_house = false
 d.waiting_at_house = false
 root.add_child(c)
 root.add_child(d)
 await physics_frame
 await physics_frame
 await physics_frame
 assert(c.crowd_sidestep_remaining > 0.0)
 assert(c.crowd_sidestep_direction == -d.crowd_sidestep_direction)
 c._advance_crowd_sidestep(0.2)
 d._advance_crowd_sidestep(0.2)
 assert(c.position.distance_to(d.position) > 0.0)
 assert(c.position.distance_to(d.position) < Kid.SPACING)
 var e = Kid.new()
 var f = Kid.new()
 e.city_world = city
 f.city_world = city
 root.add_child(e)
 root.add_child(f)
 e.position = Vector2(1400, 1000)
 f.position = e.position
 e.waiting_at_house = true
 f.waiting_at_house = true
 e._handle_crowd_collision(f)
 f._handle_crowd_collision(e)
 assert(e.crowd_sidestep_remaining > 0.0, "Overlapping kids at a door should separate while waiting")
 assert(f.crowd_sidestep_remaining > 0.0, "Both waiting kids should take opposite sidesteps")
 e._advance_crowd_sidestep(1.0)
 f._advance_crowd_sidestep(1.0)
 assert(e.position.distance_to(f.position) > 0.0, "Waiting kids should no longer share the same sprite position")
 print("Godot kid crowd tests passed")
 quit()

func _reference_path_is_clear(kid: Node2D, start: Vector2, target: Vector2) -> bool:
 var distance := start.distance_to(target)
 for sample in range(1, ceili(distance / 8.0) + 1):
  if kid._blocked(start.lerp(target, minf(1.0, sample * 8.0 / maxf(1.0, distance)))):
   return false
 return true

