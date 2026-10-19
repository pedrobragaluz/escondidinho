extends CharacterBody2D

@export var speed: float = 300.0
var bullet_scene = preload("res://bullet.tscn")
@export var health = 3
var damage = 1 
@onready var sprite = $AnimatedSpritePlayer2D
var action_anim = ""

func _physics_process(delta):
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if direction != Vector2.ZERO:
		$ArrowPivot.rotation = direction.angle()
		#if direction.x != 0:
			#sprite.flip_h = direction.x < 0
	if action_anim == "":
		if direction != Vector2.ZERO:
			sprite.play("correr")
		else:
			sprite.play("parado")
	velocity = direction * speed
	move_and_slide()
	global_position = global_position.clamp(Vector2(-2900, -2900), Vector2(2900, 2900))


func _on_timer_timeout():
	var target = get_nearest_enemy()
	if target == null:
		return
	if global_position.distance_to(target.global_position) > 500:
		return
	var bullet = bullet_scene.instantiate()
	bullet.direction = (target.global_position - global_position).normalized()
	bullet.damage = damage 
	get_parent().add_child(bullet)
	bullet.global_position = global_position
	$ShootSound.pitch_scale = randf_range(0.9, 1.1)
	$ShootSound.play()
	play_action("atirar")

func get_nearest_enemy():
	var nearest = null
	var best = INF
	for enemy in get_tree().get_nodes_in_group("enemy"):
		var d = global_position.distance_to(enemy.global_position)
		if d < best:
			best = d
			nearest = enemy
	return nearest


func _on_hurtbox_body_entered(body):
	if body.is_in_group("enemy") and not body.is_in_group("boss"):
		body.queue_free()
		take_hit()

func flash():
	var sprite = $AnimatedSpritePlayer2D
	sprite.modulate = Color(1, 0.3, 0.3)
	var tween = create_tween()
	tween.tween_property(sprite, "modulate", Color.WHITE, 0.25)
	
func shake_camera():
	var cam = $Camera2D
	var tween = create_tween()
	for i in 4:
		var jitter = Vector2(randf_range(-8, 8), randf_range(-8, 8))
		tween.tween_property(cam, "offset", jitter, 0.04)
	tween.tween_property(cam, "offset", Vector2.ZERO, 0.04)
	
func _ready():
	$ArrowPivot/Arrow.polygon = PackedVector2Array([Vector2(55, -10), Vector2(80, 0), Vector2(55, 10)])
	sprite.animation_finished.connect(_on_action_finished)
	
func play_action(anim_name):
	print("play_action chamado com: ", anim_name)
	if action_anim == "ferir" and anim_name != "ferir":
		return
	action_anim = anim_name
	sprite.play(anim_name)

func _on_action_finished():
	action_anim = ""
	
func take_hit():
	health -= 1
	flash()
	shake_camera()
	$HurtSound.play()
	play_action("ferir")
	if health <= 0:
		get_parent().game_over()
