extends CharacterBody2D

@export var speed = 120.0
var player = null
var health = 3
var base_color = Color.WHITE
var death_particles =  preload("res://death_particles.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	base_color = $AnimatedSprite2D.modulate
	
	
func _physics_process(delta):
	if player == null:
		return
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()
	
func take_damage(amount):
	health -= amount
	flash()
	get_parent().play_hit()
	if health <= 0:
		var p = death_particles.instantiate()
		get_parent().add_child(p)
		p.global_position = global_position
		p.emitting = true
		get_parent().add_score(10)
		queue_free()

func flash():
	var sprite = $AnimatedSprite2D5
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", base_color, 0.15)		
