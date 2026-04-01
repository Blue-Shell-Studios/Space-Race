extends Area2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var rotation_speed: float

var max_health: float = 100.0
var current_health: float = max_health
var contained_scraps : int

func _ready() -> void:
	var rand_scale_value := randf()
	
	max_health *= 1 + rand_scale_value
	current_health = max_health
	scale *= 1 + rand_scale_value
	
	rotation_speed = randf_range(-2.0, 2.0)
	contained_scraps = floor(rand_scale_value / 0.2)

func _process(delta: float) -> void:
	sprite.rotation += rotation_speed * delta

func take_damage(amount: float):
	current_health = max(0, current_health - amount)
	
	if current_health <= 0:
		explode()

func explode():
	sprite.play("break")
	await sprite.animation_finished
	
	SignalBus.spawn_scraps.emit(contained_scraps, self.global_position)
	
	queue_free()
