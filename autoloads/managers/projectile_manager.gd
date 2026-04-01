extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.fire_projectile.connect(_spawn_projectile)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _spawn_projectile(projectile: Node2D, origin: Vector2, velocity: Vector2):
	add_child(projectile)
	projectile.global_position = origin
	projectile.velocity = velocity
	
