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
 # A crowd contact applies a small nudge, then the child can keep moving.
 a.position = Vector2(100, 300)
 b.position = Vector2(100, 300)
 var before_collision: Vector2 = a.position
 a._handle_crowd_collision(b)
 assert(a.position.distance_to(before_collision) > 0.0)
 assert(a.position.distance_to(before_collision) <= Kid.COLLISION_NUDGE)
 assert(b.position == before_collision)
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
 root.add_child(c)
 root.add_child(d)
 await physics_frame
 await physics_frame
 await physics_frame
 assert(c.position.distance_to(d.position) > 0.0)
 assert(c.position.distance_to(d.position) < Kid.SPACING)
 print("Godot kid crowd tests passed")
 quit()

func _reference_path_is_clear(kid: Node2D, start: Vector2, target: Vector2) -> bool:
 var distance := start.distance_to(target)
 for sample in range(1, ceili(distance / 8.0) + 1):
  if kid._blocked(start.lerp(target, minf(1.0, sample * 8.0 / maxf(1.0, distance)))):
   return false
 return true

