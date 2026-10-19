extends Node2D

var enemy_scene = preload("res://enemy.tscn")
const SAVE_PATH = "user://save.cfg"
var high_score = 0
var next_level = 100
var boss_scene = preload("res://boss.tscn")
var boss_spawned = false
var boss_active = false
var score = 0
@onready var high_score_label = %HighScoreLabel

@onready var score_label = %ScoreLabel
@onready var health_label = %HealthLabel

func _ready():
	load_high_score()
	score_label.text = "Pontuação: 0"
	high_score_label.text = "Ranking: " + str(high_score)
	%DamageButton.pressed.connect(_on_upgrade_chosen.bind("damage"))
	%FireButton.pressed.connect(_on_upgrade_chosen.bind("fire"))
	%SpeedButton.pressed.connect(_on_upgrade_chosen.bind("speed"))
	%LifeButton.pressed.connect(_on_upgrade_chosen.bind("life"))
	%RestartButton.pressed.connect(_on_restart_pressed)

func _process(_delta):
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		health_label.text = "Vida: " + str(player.health)

func add_score(points):
	score += points
	score_label.text = "Pontuação: " + str(score)
	if score >= next_level:
		next_level += 100
		get_tree().paused = true
		%UpgradePanel.visible = true
		var aura_level = floori(score / 100.0) * 100
		score_label.text = "Pontuação: " + str(score) + "   Aura: " + str(aura_level)
		var player = get_tree().get_first_node_in_group("player")
		if player != null:
			player.get_node("Aura").set_level(aura_level)
		if aura_level >= 999 and not boss_spawned:
			spawn_boss()
		
func _on_spawn_timer_timeout():
	if boss_active:
		return
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	var enemy = enemy_scene.instantiate()
	var angle = randf() * TAU
	enemy.global_position = player.global_position + Vector2.from_angle(angle) * 600
	add_child(enemy)
	$SpawnTimer.wait_time = max(0.3, $SpawnTimer.wait_time - 0.02)

func load_high_score():
	var config = ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		high_score = config.get_value("game", "high_score", 0)

func save_high_score():
	var config = ConfigFile.new()
	config.set_value("game", "high_score", high_score)
	config.save(SAVE_PATH)

func game_over():
	if score > high_score:
		high_score = score
		save_high_score()
	show_end("GAME OVER", "Pontuação: " + str(score) + "\nRecorde: " + str(high_score))
	
func _on_upgrade_chosen(kind):
	var player = get_tree().get_first_node_in_group("player")
	if kind == "damage":
		player.damage += 1
	elif kind == "fire":
		player.get_node("Timer").wait_time *= 0.95
	elif kind == "speed":
		player.speed += 60
	elif kind == "life":
		player.health += 1
	%UpgradePanel.visible = false
	get_tree().paused = false
	$UpgradeSound.play()
	
func play_hit():
	$HitSound.play()
	
func spawn_boss():
	boss_spawned = true
	boss_active = true
	var player = get_tree().get_first_node_in_group("player")
	var boss = boss_scene.instantiate()
	add_child(boss)
	boss.global_position = player.global_position + Vector2(0, -500)

func boss_defeated():
	boss_active = false
	%UpgradePanel.visible = false
	if score > high_score:
		high_score = score
		save_high_score()
	show_end("VOCÊ GANHOU!", "Você derrotou o chefão! Parabéns você é o mais aurudo \nPontuação final: " + str(score))
func show_end(title, message):
	%EndTitle.text = title
	%EndMessage.text = message
	%EndPanel.visible = true
	get_tree().paused = true

func _on_restart_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
