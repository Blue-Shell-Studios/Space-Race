class_name ScrapManager
extends Node2D

const SCRAP_SCENE = preload("uid://63ng60st04d2")

@export var scatter_radius := 30.0

func _ready() -> void:
	randomize()
	SignalBus.spawn_scraps.connect(_on_spawn_scraps)

func _on_spawn_scraps(amount: int, position: Vector2) -> void:
	for i in amount:
		var scrap = SCRAP_SCENE.instantiate()
		add_child(scrap)

		var offset := Vector2(
			randf_range(-scatter_radius, scatter_radius),
			randf_range(-scatter_radius, scatter_radius)
		)
		scrap.global_position = position + offset
