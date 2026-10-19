extends CharacterBody2D

@export var speed = 70.0
@export var contact_range = 110.0
@export var max_health = 200
var health = 0
var player = null
var hit_cooldown = 0.0
var death_particles = preload("res://death_particles.tscn")

func _ready():
	player = get_tree().get_first_node_in_group("player")
	health = max_health	
	$ProgressBar.max_value = max_health
	$ProgressBar.value = health

func _physics_process(delta):
	if player == null:
		return
	var direction = (player.global_position - global_position).normalized()
	velocity = direction * speed
	move_and_slide()
	hit_cooldown -= delta
	if hit_cooldown <= 0 and global_position.distance_to(player.global_position) < contact_range:
		hit_cooldown = 1.0
		player.take_hit()

func take_damage(amount):
	health -= amount
	$ProgressBar.value = health
	get_parent().play_hit()
	modulate = Color(2, 2, 2)
	create_tween().tween_property(self, "modulate", Color.WHITE, 0.15)
	if health <= 0:
		var p = death_particles.instantiate()
		get_parent().add_child(p)
		p.global_position = global_position
		p.scale = Vector2(3, 3)
		p.emitting = true
		get_parent().add_score(500)
		get_parent().boss_defeated()
		queue_free()
