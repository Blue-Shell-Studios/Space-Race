class_name Scrap
extends Area2D

@export var gather_duration := 0.4

var _gathering := false

func is_gathering() -> bool:
	return _gathering

func gather(target: Node2D, duration: float = -1.0) -> void:
	if _gathering:
		return
	_gathering = true
	remove_from_group("scrap")

	var final_duration := gather_duration if duration <= 0.0 else duration
	var start_pos := global_position
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_method(
		func(t): global_position = start_pos.lerp(target.global_position, t),
		0.0,
		1.0,
		final_duration
	).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "scale", Vector2.ZERO, final_duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "modulate:a", 0.0, final_duration)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.set_parallel(false)
	tween.tween_callback(queue_free)
