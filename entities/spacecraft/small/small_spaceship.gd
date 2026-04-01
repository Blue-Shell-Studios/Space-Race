class_name SmallSpaceship
extends Spaceship

const PLASMA_BOLT = preload("uid://557qvhfwg6ph")

enum State { IDLE, TRAVEL, WORK, FLEE }

@export var engine_force := 250
@export var weight: float = 5.0
@export var rotation_speed := 10.0
@export var stop_distance := 10.0
@export var slow_down_distance := 50.0
@export var work_time_mine := 2.5
@export var work_time_scavenge := 1.5
@export var mining_damage_per_second := 35.0
@export var scrap_absorb_radius := 80.0
@export var projectile_speed := 600.0
@export var hostile_detect_radius := 220.0
@export var flee_time := 3.0
@export var low_health_threshold := 0.35

@onready var task_manager: TaskManager = get_tree().get_first_node_in_group("task_manager") as TaskManager
@onready var sprite_2d: Sprite2D = $Sprite2D

var velocity := Vector2.ZERO
var target_position := Vector2.ZERO
var current_task: Dictionary = {}
var waypoint_index := 0
var work_time_left := 0.0
var state := State.IDLE
var cargo_scrap := 0
var flee_left := 0.0
var flee_from: Node2D

func _ready() -> void:
	super._ready()
	damage_visual = $Sprite2D
	_request_new_task()

func _process(delta: float) -> void:
	_check_flee()
	if state == State.FLEE:
		flee_left -= delta
		if navigate_to_target(delta) or flee_left <= 0.0:
			state = State.IDLE
			flee_from = null
		return

	if current_task.is_empty():
		_request_new_task()
		return

	if work_time_left > 0.0:
		state = State.WORK
		_process_work(delta)
		work_time_left -= delta
		if work_time_left <= 0.0:
			_complete_task()
		return

	state = State.TRAVEL
	if navigate_to_target(delta):
		_on_reached_waypoint()

func _request_new_task() -> void:
	if task_manager == null:
		return

	var preferred_type := ""
	if cargo_scrap > 0:
		preferred_type = TaskManager.TASK_TRANSPORT

	var transport_single := cargo_scrap > 0
	current_task = task_manager.request_task(self, preferred_type, transport_single)
	if current_task.is_empty():
		state = State.IDLE
		return

	waypoint_index = 0
	var waypoints: Array = current_task.get("waypoints", [])
	if waypoints.is_empty():
		current_task = {}
		state = State.IDLE
		return

	target_position = waypoints[0]

func _check_flee() -> void:
	if state == State.FLEE:
		return

	var hostile := _find_nearest_hostile()
	var low_health := current_health > 0.0 and (current_health / max_health) <= low_health_threshold
	if hostile != null or low_health:
		flee_from = hostile
		_start_flee()

func _start_flee() -> void:
	flee_left = flee_time
	state = State.FLEE
	if flee_from != null and is_instance_valid(flee_from):
		var away_dir := (global_position - flee_from.global_position).normalized()
		if away_dir == Vector2.ZERO:
			away_dir = Vector2.RIGHT
		target_position = global_position + away_dir * 280.0
		return

	var planet := _find_closest_planet()
	if planet != null:
		target_position = planet.global_position
		return

	target_position = global_position + Vector2.RIGHT * 240.0

func _find_nearest_hostile() -> Node2D:
	var hostiles := get_tree().get_nodes_in_group("hostile")
	var closest: Node2D = null
	var best_dist := hostile_detect_radius
	for hostile in hostiles:
		if not is_instance_valid(hostile):
			continue
		var dist := global_position.distance_to(hostile.global_position)
		if dist < best_dist:
			best_dist = dist
			closest = hostile
	return closest

func _find_closest_planet() -> Node2D:
	var planets := get_tree().get_nodes_in_group("planet")
	var closest: Node2D = null
	var best_dist := INF
	for planet in planets:
		var dist := global_position.distance_to(planet.global_position)
		if dist < best_dist:
			best_dist = dist
			closest = planet
	return closest

func _on_reached_waypoint() -> void:
	var waypoints: Array = current_task.get("waypoints", [])
	if waypoint_index < waypoints.size() - 1:
		waypoint_index += 1
		target_position = waypoints[waypoint_index]
		return

	var task_type: String = current_task.get("type", "")
	if task_type == TaskManager.TASK_MINE:
		work_time_left = work_time_mine
		return
	if task_type == TaskManager.TASK_SCAVENGE:
		work_time_left = work_time_scavenge
		return

	_complete_task()

func _complete_task() -> void:
	var task_type: String = current_task.get("type", "")
	if task_type == TaskManager.TASK_SCAVENGE:
		var target = current_task.get("target", null)
		if target != null and is_instance_valid(target):
			if target is Scrap:
				target.gather(self)
			else:
				target.queue_free()
			cargo_scrap += 1
		_absorb_nearby_scrap()

	if task_type == TaskManager.TASK_MINE:
		var absorbed := _absorb_nearby_scrap()
		if absorbed == 0:
			cargo_scrap += 1

	if task_type == TaskManager.TASK_TRANSPORT:
		cargo_scrap = 0

	current_task = {}
	target_position = Vector2.ZERO
	state = State.IDLE

func navigate_to_target(delta: float) -> bool:
	if target_position == Vector2.ZERO:
		return false

	var target_dir := global_position.direction_to(target_position)
	var distance := global_position.distance_to(target_position)
	var final_direction = target_dir.normalized()
	var target_velocity = final_direction * engine_force

	if distance <= stop_distance:
		velocity = velocity.move_toward(Vector2.ZERO, engine_force * delta)
	elif distance <= slow_down_distance:
		var slow_speed = engine_force * (distance / slow_down_distance)
		velocity = velocity.lerp(final_direction * slow_speed, delta * weight)
	else:
		velocity = velocity.lerp(target_velocity, delta * weight)

	if velocity.length() > 0.1:
		rotation = lerp_angle(rotation, velocity.angle(), delta * rotation_speed)

	global_position += velocity * delta

	return distance <= stop_distance

func _process_work(delta: float) -> void:
	var task_type: String = current_task.get("type", "")
	if task_type != TaskManager.TASK_MINE:
		return

	var target = current_task.get("target", null)
	if target == null or not is_instance_valid(target):
		return

	var asteroid_body := _get_asteroid_body(target)
	if asteroid_body == null:
		return

	asteroid_body.take_damage(mining_damage_per_second * delta)

func _get_asteroid_body(target: Node) -> Node:
	if target.has_method("take_damage"):
		return target
	if target.has_node("Body"):
		var body = target.get_node("Body")
		if body != null and body.has_method("take_damage"):
			return body
	return null

func _absorb_nearby_scrap() -> int:
	var absorbed := 0
	var scraps := get_tree().get_nodes_in_group("scrap")
	for scrap in scraps:
		if not is_instance_valid(scrap):
			continue
		if scrap is Scrap and scrap.is_gathering():
			continue
		if global_position.distance_to(scrap.global_position) <= scrap_absorb_radius:
			if scrap is Scrap:
				scrap.gather(self)
			else:
				scrap.queue_free()
			cargo_scrap += 1
			absorbed += 1
	return absorbed

func attack() -> void:
	var projectile: Node2D = PLASMA_BOLT.instantiate()
	var origin := global_position + Vector2.from_angle(rotation) * (sprite_2d.texture.get_size().y / 2) * sprite_2d.scale
	var projectile_velocity := Vector2.from_angle(rotation) * projectile_speed
	projectile.set_meta("owner", self)

	SignalBus.fire_projectile.emit(projectile, origin, projectile_velocity)

func _on_timer_timeout() -> void:
	if current_task.get("type", "") != TaskManager.TASK_MINE:
		return
	if work_time_left <= 0.0:
		return
	attack()
