extends Area2D

# Bubble type constants
const BUBBLE_TYPES = {
	"good": {
		"normal_color": Color.blue,
		"hover_color": Color.yellow,
		"growth_time": 5.0,
		"wait_time": 2.0,
		"base_point_value": 100,  # Renamed from point_value
		"spawn_weight": 70
	},
	"bad": {
		"normal_color": Color.red,
		"hover_color": Color.orange,
		"growth_time": 3.0,
		"wait_time": 1.0,
		"base_point_value": -50,
		"spawn_weight": 25
	},
	"bonus": {
		"normal_color": Color.gold,
		"hover_color": Color.yellowgreen,
		"growth_time": 2.0,
		"wait_time": 0.5,
		"base_point_value": 500,
		"spawn_weight": 5
	}
}

# Bubble properties
var type = "good"
var type_data = {}
var normal_color = Color.blue
var hover_color = Color.yellow
var outline_color = Color.white
var radius = 30  # Start smaller
var radial_increment = 0.1
var max_radius = 60  # Maximum size
var is_hovered = false
var pos = Vector2.ZERO  # Center relative to node
var bubble_position = Vector2.ZERO
var growth_time = 5
var wait_time = 2
var max_size_reached = false
var base_point_value = 100  # Store base value separately
var self_popped = false
var is_mobile = false

onready var animation_player = $AnimationPlayer
signal popped(type, actual_points, self_popped, bubble_position)

func _ready():
	# Detect if we're on mobile
	is_mobile = OS.has_touchscreen_ui_hint()
	
	# Set random type
	set_random_type()
	
	# Set position to center
	pos = Vector2.ZERO
	
	# Setup collision shape
	var shape = CircleShape2D.new()
	shape.radius = radius
	$CollisionShape2D.shape = shape
	$CollisionShape2D.position = pos
	
	# Setup timer
	$Timer.wait_time = growth_time
	$Timer.start()
	
	# Connect signals if not mobile
	if not is_mobile:
		connect("mouse_entered", self, "_on_Bubble_mouse_entered")
		connect("mouse_exited", self, "_on_Bubble_mouse_exited")
	
	bubble_position = global_position
	update()

func set_random_type():
	# Calculate total weight
	var total_weight = 0
	for type_name in BUBBLE_TYPES:
		total_weight += BUBBLE_TYPES[type_name]["spawn_weight"]
	
	# Random selection
	var random_value = randi() % total_weight
	var cumulative_weight = 0
	
	for type_name in BUBBLE_TYPES:
		cumulative_weight += BUBBLE_TYPES[type_name]["spawn_weight"]
		if random_value < cumulative_weight:
			type = type_name
			type_data = BUBBLE_TYPES[type_name]
			break
	
	# Apply type properties
	normal_color = type_data["normal_color"]
	hover_color = type_data["hover_color"]
	growth_time = type_data["growth_time"]
	wait_time = type_data["wait_time"]
	base_point_value = type_data["base_point_value"]

func _draw():
	var draw_color = hover_color if is_hovered else normal_color
	
	#Main bubble
	draw_circle(pos, radius, draw_color)
	
	#Glow effect
	for i in range(5):
		var glow_color = draw_color
		glow_color.a = 0.1 * (5 - i)
		draw_circle(pos, radius + i * 3, glow_color)
	
	#Highlight effect (shiny look)
	var highlight_color = draw_color.lightened(0.4)
	draw_circle(pos, radius, highlight_color)
	
	#Outline (thicker when hovered)
	var outline_width = 4.0 if is_hovered else 2.0
	draw_arc(pos, radius, 0, TAU, 32, outline_color, outline_width, true)

func _process(delta):
	if not max_size_reached:
		radius += radial_increment
		$CollisionShape2D.shape.radius += radial_increment
		update()

func _on_Bubble_mouse_exited():
#	if not is_mobile:
		is_hovered = false
		update()
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)

func _on_Bubble_mouse_entered():
#	if not is_mobile:
		is_hovered = true
		update()
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)

func _on_Bubble_input_event(_viewport, event, _shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == BUTTON_LEFT and event.pressed:
			handle_pop_interaction()
			
	elif event is InputEventScreenTouch:
		if event.pressed:
			handle_pop_interaction()

func handle_pop_interaction():
	# Visual feedback
	scale *= 0.9
	yield(get_tree().create_timer(0.05), "timeout")
	
	# Calculate size-based points
	# Minimum 0.5 ratio (at starting size), maximum 1.0 (at full size)
	var size_ratio = (radius - 30) / (max_radius - 30)
	size_ratio = clamp(size_ratio, 0.5, 1.0)
	
	# Calculate actual points based on size
	var actual_points = int(base_point_value * size_ratio)
	
	# For bonus bubbles, add a bonus multiplier when they're large
	if type == "bonus" and size_ratio > 0.9:
		actual_points = int(actual_points * 1.5)  # 50% bonus for popping at max size
	
	emit_signal("popped", type, actual_points, false, global_position)
	queue_free()

func _on_Timer_timeout():
	if not max_size_reached:
		max_size_reached = true
		start_wiggle_effect()
		$Timer.wait_time = wait_time
		$Timer.start()
	else:
		self_popped = true
		# When bubble pops itself, no points are awarded
		emit_signal("popped", self.type, 0, self.self_popped, global_position)
		queue_free()

# Add to Bubble.gd
func pop_no_points():
	# Just play animation and disappear without emitting points signal
	# You could add a special visual effect here
	scale *= 0.8
	var tween = get_tree().create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.tween_callback(self, "queue_free")

func start_wiggle_effect():
	if animation_player:
		animation_player.play("Wiggle")

func stop_wiggle_effect():
	if animation_player:
		animation_player.stop()
		animation_player.seek(0, true)  # Reset to start
	scale = Vector2(1, 1)  # Ensure scale is reset
