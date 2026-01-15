extends Particles2D

func _ready():
	one_shot = true
	emitting = true
	yield(get_tree().create_timer(lifetime + 0.5), "timeout")
	queue_free()
