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
 a.position = Vector2(80, 300)
 b.position = a.position
 for i in range(120):
  a._separate_neighbors(1.0)
  b._separate_neighbors(1.0)
 assert(a.position.distance_to(b.position) >= 29.0)
 a.position = Vector2(70, 300)
 b.position = Vector2(130, 300)
 for i in range(240):
  a._move_toward(Vector2(180, 300), 0.6)
  b._move_toward(Vector2(30, 300), 0.6)
 assert(a.position.x > b.position.x)
 b.free()
 a.position = Vector2(288, 399)
 for i in range(1800):
  a._move_toward(Vector2(288, 180), 0.6)
 assert(a.position.distance_to(Vector2(288, 180)) < 16.0)
 print("Godot kid crowd tests passed")
 quit()

