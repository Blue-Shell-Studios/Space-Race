extends MediumSpaceship

@export var roam_area := Rect2(Vector2.ZERO, Vector2(1980, 1020))
@export var pursue_distance := 320.0
@export var scan_interval := 0.6
var _scan_left := 0.0
var _target: Node2D

func _ready() -> void:
	super._ready()
	_pick_new_roam_point()

func _process(delta: float) -> void:
	super._process(delta)
	_scan_left -= delta
	if _scan_left <= 0.0:
		_scan_left = scan_interval
		_acquire_target()

	if _target != null and is_instance_valid(_target):
		var dist = global_position.distance_to(_target.global_position)
		if dist <= pursue_distance:
			_lock_on_target(_target, delta)
			if dist > engagement_distance:
				target_position = _target.global_position
				navigate_to_target(delta)
			attack()
			return
		else:
			_target = null
			_clear_target()

	if navigate_to_target(delta):
		_pick_new_roam_point()

func _acquire_target() -> void:
	var targets = _get_targets_in_sight(["friendly", "passive"])
	if targets.size() == 0:
		return
	_target = targets.pick_random()

func _pick_new_roam_point() -> void:
	var x = randf_range(roam_area.position.x, roam_area.position.x + roam_area.size.x)
	var y = randf_range(roam_area.position.y, roam_area.position.y + roam_area.size.y)
	target_position = Vector2(x, y)
