extends Area2D

@export var speed = 600.0
var direction = Vector2.RIGHT
var damage = 1 

func _physics_process(delta):
	position += direction * speed * delta
	
func _on_body_entered(body):
	if body.is_in_group("enemy"):
		body.take_damage(damage)
		queue_free()
		
func _ready():
	await get_tree().create_timer(1.0).timeout
	queue_free()
