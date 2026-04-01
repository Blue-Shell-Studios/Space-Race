extends MediumSpaceship

@export var patrol_area := Rect2(Vector2.ZERO, Vector2(1980, 1020))
@export var scan_time := 3.0

var _scan_left := 0.0

func _ready() -> void:
	super._ready()
	_pick_new_patrol_point()

func _process(delta: float) -> void:
	super._process(delta)
	var hostiles = _get_targets_in_sight(["hostile"])
	if hostiles.size() > 0:
		var target = hostiles[0]
		_lock_on_target(target, delta)
		var dist := global_position.distance_to(target.global_position)
		if dist > engagement_distance:
			target_position = target.global_position
			navigate_to_target(delta)
		attack()
		return
	_clear_target()

	if _scan_left > 0.0:
		_scan_left -= delta
		if _scan_left <= 0.0:
			_pick_new_patrol_point()
		return

	if navigate_to_target(delta):
		_scan_left = scan_time

func _pick_new_patrol_point() -> void:
	var x = randf_range(patrol_area.position.x, patrol_area.position.x + patrol_area.size.x)
	var y = randf_range(patrol_area.position.y, patrol_area.position.y + patrol_area.size.y)
	target_position = Vector2(x, y)
