class_name TaskManager
extends Node

const TASK_MINE := "mine"
const TASK_TRANSPORT := "transport"
const TASK_SCAVENGE := "scavenge"

func _ready() -> void:
	randomize()

func request_task(_ship: Node, preferred_type: String = "", transport_single: bool = false) -> Dictionary:
	if preferred_type == TASK_TRANSPORT:
		var transport = _build_transport_task(transport_single)
		if not transport.is_empty():
			return transport
		return {}

	var scraps := get_tree().get_nodes_in_group("scrap")
	if scraps.size() > 0:
		var target = scraps.pick_random()
		return {
			"type": TASK_SCAVENGE,
			"target": target,
			"waypoints": [target.global_position]
		}

	var asteroids := get_tree().get_nodes_in_group("asteroid")
	if asteroids.size() > 0:
		var target = asteroids.pick_random()
		return {
			"type": TASK_MINE,
			"target": target,
			"waypoints": [target.global_position]
		}

	var transport_task = _build_transport_task(false)
	if not transport_task.is_empty():
		return transport_task

	return {}

func _build_transport_task(single_destination: bool) -> Dictionary:
	var planets := get_tree().get_nodes_in_group("planet")
	if planets.size() < 2:
		return {}

	var destination = planets.pick_random()

	if single_destination:
		return {
			"type": TASK_TRANSPORT,
			"destination": destination,
			"waypoints": [destination.global_position]
		}

	var origin = planets.pick_random()
	while destination == origin and planets.size() > 1:
		destination = planets.pick_random()

	return {
		"type": TASK_TRANSPORT,
		"origin": origin,
		"destination": destination,
		"waypoints": [origin.global_position, destination.global_position]
	}
