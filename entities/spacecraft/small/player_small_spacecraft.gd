extends Spaceship

const PLASMA_BOLT = preload("uid://557qvhfwg6ph")

@export var engine_force := 300.0
@export var weight: float = 6.0
@export var rotation_speed := 10.0
@export var stop_distance := 8.0
@export var slow_down_distance := 140.0
@export var tractor_pull_time := 0.35
@export var projectile_speed := 650.0
@export var attack_cooldown := 0.25
@export var dash_speed := 520.0
@export var dash_cooldown := 0.8

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var tractor_area: Area2D = $Tractor

var velocity := Vector2.ZERO
var stored_scrap := 0
var _attack_cd_left := 0.0
var _dash_cd_left := 0.0

func _ready() -> void:
	super._ready()
	damage_visual = $Sprite2D
	tractor_area.area_entered.connect(_on_tractor_area_entered)

func _process(delta: float) -> void:
	_attack_cd_left = max(0.0, _attack_cd_left - delta)
	_dash_cd_left = max(0.0, _dash_cd_left - delta)

	if Input.is_action_just_pressed("attack"):
		_attack()
	if Input.is_action_just_pressed("dash"):
		_dash()

	var mouse_global := get_global_mouse_position()
	var distance := global_position.distance_to(mouse_global)
	if distance <= stop_distance:
		velocity = velocity.move_toward(Vector2.ZERO, engine_force * delta)
		_try_tractor_pull()
		return

	var direction := global_position.direction_to(mouse_global)
	var speed_scale : float = clamp(distance / slow_down_distance, 0.0, 1.0)
	var target_velocity := direction * engine_force * speed_scale
	velocity = velocity.lerp(target_velocity, delta * weight)

	if velocity.length() > 0.1:
		rotation = lerp_angle(rotation, velocity.angle(), delta * rotation_speed)

	global_position += velocity * delta
	_try_tractor_pull()

func _on_tractor_area_entered(area: Area2D) -> void:
	if not Input.is_action_just_pressed("attract"):
		return
	if area is Scrap:
		if area.is_gathering():
			return
		area.gather(self, tractor_pull_time)
		stored_scrap += 1

func _try_tractor_pull() -> void:
	if not Input.is_action_just_pressed("attract"):
		return
	var areas := tractor_area.get_overlapping_areas()
	for area in areas:
		if area is Scrap:
			if area.is_gathering():
				continue
			area.gather(self, tractor_pull_time)
			stored_scrap += 1

func _attack() -> void:
	if _attack_cd_left > 0.0:
		return
	_attack_cd_left = attack_cooldown

	var projectile: Node2D = PLASMA_BOLT.instantiate()
	var origin := global_position + Vector2.from_angle(rotation) * (sprite_2d.texture.get_size().y / 2) * sprite_2d.scale
	var projectile_velocity := Vector2.from_angle(rotation) * projectile_speed
	projectile.set_meta("owner", self)
	SignalBus.fire_projectile.emit(projectile, origin, projectile_velocity)

func _dash() -> void:
	if _dash_cd_left > 0.0:
		return
	_dash_cd_left = dash_cooldown
	var dash_dir := Vector2.from_angle(rotation)
	velocity = dash_dir * dash_speed
