extends Area2D

var velocity := Vector2.ZERO
@export var damage := 20.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	global_position += velocity * delta

func _on_area_entered(area: Area2D) -> void:
	if area == self:
		return
	var owner = get_meta("owner", null)
	if owner != null:
		if area == owner:
			return
		if owner is Node and (owner.is_ancestor_of(area) or area.is_ancestor_of(owner)):
			return
		if area.get_parent() == owner:
			return
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()

func _on_lifetime_timeout() -> void:
	queue_free()
