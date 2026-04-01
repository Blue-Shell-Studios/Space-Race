class_name MediumSpaceship
extends Spaceship

const PLASMA_BOLT = preload("uid://557qvhfwg6ph")

@export var engine_force := 180
@export var weight: float = 4.0
@export var rotation_speed := 6.0
@export var stop_distance := 12.0
@export var slow_down_distance := 90.0
@export var attack_cooldown := 1.2
@export var projectile_speed := 700.0
@export var lock_on_angle := 0.25
@export var engagement_distance := 200.0

@onready var sprite: Node2D = $Body
@onready var sight: Area2D = $Sight

var velocity := Vector2.ZERO
var target_position := Vector2.ZERO
var _attack_cd_left := 0.0
var _attack_target: Node2D

func _process(delta: float) -> void:
	_attack_cd_left = max(0.0, _attack_cd_left - delta)

func _ready() -> void:
	super._ready()
	damage_visual = $Body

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

func attack() -> void:
	if _attack_cd_left > 0.0:
		return
	if _attack_target == null or not is_instance_valid(_attack_target):
		return
	if not _is_locked_on(_attack_target):
		return
	_attack_cd_left = attack_cooldown

	var projectile: Node2D = PLASMA_BOLT.instantiate()
	var origin := global_position + Vector2.from_angle(rotation) * 24.0
	var projectile_velocity := Vector2.from_angle(rotation) * projectile_speed
	projectile.set_meta("owner", self)
	SignalBus.fire_projectile.emit(projectile, origin, projectile_velocity)

func _get_targets_in_sight(groups: Array[String]) -> Array:
	var targets: Array = []
	var areas := sight.get_overlapping_areas()
	for area in areas:
		if area == self:
			continue
		for g in groups:
			if area.is_in_group(g):
				targets.append(area)
				break
	return targets

func _lock_on_target(target: Node2D, delta: float) -> void:
	_attack_target = target
	var desired_angle := (target.global_position - global_position).angle()
	rotation = lerp_angle(rotation, desired_angle, delta * rotation_speed)

func _is_locked_on(target: Node2D) -> bool:
	var desired_angle := (target.global_position - global_position).angle()
	return abs(wrapf(desired_angle - rotation, -PI, PI)) <= lock_on_angle

func _clear_target() -> void:
	_attack_target = null
