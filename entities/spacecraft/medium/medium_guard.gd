extends MediumSpaceship

@export var orbit_radius := 140.0
@export var orbit_speed := 0.6

var _planet: Node2D
var _orbit_angle := 0.0

func _ready() -> void:
	super._ready()
	_planet = _find_closest_planet()
	_orbit_angle = randf() * TAU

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

	if _planet == null or not is_instance_valid(_planet):
		_planet = _find_closest_planet()
		if _planet == null:
			return

	_orbit_angle += orbit_speed * delta
	target_position = _planet.global_position + Vector2(cos(_orbit_angle), sin(_orbit_angle)) * orbit_radius
	navigate_to_target(delta)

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
