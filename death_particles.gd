extends  CPUParticles2D

func _ready():
	await get_tree().create_timer(lifetime + 0.2).timeout
	queue_free()
