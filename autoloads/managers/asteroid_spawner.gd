class_name AsteroidSpawner
extends Node2D

const ASTEROID_SCENE = preload("uid://d3dcat7rpsol2")

@export var spawn_area := Rect2(Vector2.ZERO, Vector2(1980, 1020))
@export var min_distance_from_planet := 280.0
@export var max_asteroids := 20
@export var spawn_batch := 3
@export var spawn_interval := 5.0
@export var max_spawn_attempts := 12

var _time_left := 0.0

func _ready() -> void:
	randomize()
	_time_left = spawn_interval

func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left > 0.0:
		return

	_time_left = spawn_interval
	_try_spawn_batch()

func _try_spawn_batch() -> void:
	var existing: int = get_tree().get_nodes_in_group("asteroid").size()
	if existing >= max_asteroids:
		return

	var to_spawn := min(spawn_batch, max_asteroids - existing) as int
	for i in to_spawn:
		if _spawn_one():
			pass

func _spawn_one() -> bool:
	var planets := get_tree().get_nodes_in_group("planet")
	for attempt in max_spawn_attempts:
		var pos := Vector2(
			randf_range(spawn_area.position.x, spawn_area.position.x + spawn_area.size.x),
			randf_range(spawn_area.position.y, spawn_area.position.y + spawn_area.size.y)
		)
		if _is_far_from_planets(pos, planets):
			var asteroid := ASTEROID_SCENE.instantiate()
			add_child(asteroid)
			asteroid.global_position = pos
			return true
	return false

func _is_far_from_planets(pos: Vector2, planets: Array) -> bool:
	for planet in planets:
		if not is_instance_valid(planet):
			continue
			
		if pos.distance_to(planet.global_position) < min_distance_from_planet:
			return false
	return true
