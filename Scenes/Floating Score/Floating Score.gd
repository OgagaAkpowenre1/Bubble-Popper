extends Node2D

var points = 0
var bubble_type = "good"
var tween = null
onready var label = $Label

func _ready():
	# Initialize label and tween here
#	label = Label.new()
#	add_child(label)
	
	tween = Tween.new()
	add_child(tween)
	
	# Configure label
	label.rect_position = Vector2(-50, -20)  # Center it relative to node
	label.rect_size = Vector2(100, 40)
	label.align = Label.ALIGN_CENTER
	label.valign = Label.VALIGN_CENTER
	
	# Set font size
#	var font = label.get_font("font")
#	if font:
#		font.size = 32
#		label.add_font_override("font", font)

func setup(points_value, type, position):
	points = points_value
	bubble_type = type
	global_position = position
	
	# Wait until nodes are ready if called before _ready
	if not label or not tween:
		yield(self, "ready")
	
	# Set text and color based on bubble type
	var text = ""
	var color = Color.white
	
	match type:
		"good":
			color = Color.green if points_value > 0 else Color.red
			text = "+" + str(points_value)
		"bad":
			color = Color.red
			text = str(points_value)
		"bonus":
			color = Color.gold
			text = "+" + str(points_value) + "!"
	
	label.text = text
	label.add_color_override("font_color", color)
	
	# Add outline for visibility
	label.add_color_override("font_outline_modulate", Color.black)
	
	# Start animation
	animate()

func animate():
	# Wait one frame to ensure everything is ready
	yield(get_tree(), "idle_frame")
	
	# Move upward with slight random horizontal movement
	var random_x = rand_range(-20, 20)
	var start_pos = global_position
	
	# Animate y position
	tween.interpolate_property(self, "position:y", 
		start_pos.y, start_pos.y - 100, 1.0, 
		Tween.TRANS_CUBIC, Tween.EASE_OUT)
	
	# Animate x position
	tween.interpolate_property(self, "position:x", 
		start_pos.x, start_pos.x + random_x, 1.0, 
		Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	
	# Fade out
	tween.interpolate_property(label, "modulate:a", 
		1.0, 0.0, 1.0, 
		Tween.TRANS_CUBIC, Tween.EASE_OUT)
	
	# Scale up then down
	tween.interpolate_property(label, "rect_scale", 
		Vector2(1.0, 1.0), Vector2(1.5, 1.5), 0.3, 
		Tween.TRANS_BACK, Tween.EASE_OUT)
	
	tween.interpolate_property(label, "rect_scale", 
		Vector2(1.5, 1.5), Vector2(1.0, 1.0), 0.7, 
		Tween.TRANS_BACK, Tween.EASE_IN, 0.3)
	
	# Start all animations
	tween.start()
	
	# Wait for tween to complete
	yield(tween, "tween_completed")
	queue_free()

# Clean up if exited early
func _exit_tree():
	if tween:
		tween.queue_free()
