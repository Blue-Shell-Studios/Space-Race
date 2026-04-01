class_name Spaceship
extends Area2D

@export var max_health := 100.0
@export var scrap_drop_min := 1
@export var scrap_drop_max := 3
@export var damage_flash_time := 0.12

var current_health := 0.0
var damage_visual: CanvasItem
var _damage_tween: Tween

func _ready() -> void:
	current_health = max_health

func process(delta: float) -> void:
	pass

func take_damage(amount: float) -> void:
	current_health = max(0.0, current_health - amount)
	_flash_damage()
	if current_health <= 0.0:
		_destroy()

func _flash_damage() -> void:
	if damage_visual == null:
		return
	if _damage_tween != null and _damage_tween.is_valid():
		_damage_tween.kill()
		damage_visual.modulate = Color(1, 1, 1, 1)

	_damage_tween = create_tween()
	_damage_tween.tween_property(damage_visual, "modulate", Color(1, 0.2, 0.2, 1), damage_flash_time)
	_damage_tween.tween_property(damage_visual, "modulate", Color(1, 1, 1, 1), damage_flash_time)

func _destroy() -> void:
	var amount := randi_range(scrap_drop_min, scrap_drop_max)
	SignalBus.spawn_scraps.emit(amount, global_position)
	queue_free()
