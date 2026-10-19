extends Node2D

@export var base_width = 40.0
@export var base_height = 55.0

var level = 0
var flames = []
var timer = 0.0

func set_level(value):
	level = value
	queue_redraw()

func _process(delta):
	if level <= 0:
		return
	timer += delta
	if timer >= 0.07:
		timer = 0.0
		flames.clear()
		for i in 14:
			flames.append(randf())
		queue_redraw()

func get_aura_color():
	if level >= 999:
		return Color(1.0, 0.3, 0.2)
	elif level >= 600:
		return Color(1.0, 0.85, 0.2)
	elif level >= 300:
		return Color(1.0, 1.0, 0.5)
	return Color(0.5, 0.85, 1.0)

func _draw():
	if level <= 0 or flames.is_empty():
		return
	var color = get_aura_color()
	var size = 1.0 + min(level, 999) / 999.0 * 0.8
	var w = base_width * size
	var h = base_height * size
	draw_circle(Vector2(0, -5), w * 1.1, Color(color, 0.18))
	var n = flames.size()
	for i in n:
		var a0 = TAU * i / n
		var a1 = TAU * (i + 1) / n
		var am = (a0 + a1) / 2.0
		var b0 = Vector2(cos(a0) * w, sin(a0) * h) * 0.8
		var b1 = Vector2(cos(a1) * w, sin(a1) * h) * 0.8
		var up = 1.0 + max(0.0, -sin(am)) * 0.6
		var tip = Vector2(cos(am) * w, sin(am) * h) * (1.2 + flames[i] * 0.5) * up
		draw_colored_polygon(PackedVector2Array([b0, tip, b1]), Color(color, 0.55))
