extends Node

export (PackedScene) var bubble_scene
export var penalty_for_self_popped_good_bubbles = true
export (PackedScene) var floating_score_scene
export (PackedScene) var pop_particles_scene

var score = 0
var lives = 3
var high_score = 0
var game_active = false
onready var viewport_size = get_viewport().get_visible_rect().size

signal game_over

func _ready():
	randomize()
	load_high_score()
	$HUD/HighScoreLabel.text = "HiScr: " + str(high_score)
	$OceanNoise.play()

func new_game():
	score = 0
	lives = 3
	game_active = true
	
	# Clear any existing bubbles first
	clear_all_bubbles()
	
	# Reset HUD state
	$HUD.reset()
	
	spawn_bubble()
	$SpawnTimer.start()
	$HUD.update_score(score)
	$HUD.update_lives(lives)
	
	# Update high score display
	$HUD.update_high_score(high_score)
	
	# Make sure message and button are hidden
	$HUD.get_node("Message").hide()
	$HUD.get_node("StartButton").hide()
	$Music.play()

func clear_all_bubbles():
	# Remove all existing bubbles
	for child in get_children():
		if child is Area2D and child.has_method("pop"):
			child.queue_free()

func spawn_bubble():
	if not game_active:
		return
		
	var bubble = bubble_scene.instance()
	
	# Set random position
	bubble.position = Vector2(
		rand_range(50, viewport_size.x - 50),
		rand_range(50, viewport_size.y - 50)
	)
	
	# Connect to the bubble's popped signal
	bubble.connect("popped", self, "_on_bubble_popped")
	
	add_child(bubble)

func _on_bubble_popped(type, points, self_popped, bubble_position):
	if not game_active:
		return
		
	$PopSound.play()
	
	if pop_particles_scene and not self_popped:
		var particles = pop_particles_scene.instance()
		particles.position = bubble_position
		particles.emitting = true
		add_child(particles)
	if not self_popped:
		# Player clicked the bubble
		score += points
		$HUD.update_score(score)
		
		# Show floating score at bubble position
		show_floating_score(points, type, bubble_position)
		
		# Special effects based on type
		if type == "bad":
			lives -= 1
			$HUD.update_lives(lives)
			if lives <= 0:
				game_over()
		# Good and bonus bubbles don't penalize when clicked
	
	else:
		# Bubble popped by itself (timer expired)
		if type == "good" and penalty_for_self_popped_good_bubbles:
			# Player let a good bubble pop by itself - lose a life
			lives -= 1
			$HUD.update_lives(lives)
			if lives <= 0:
				game_over()
		elif type == "bad":
			# Bad bubble popped by itself - player avoided it, no penalty
			pass
		# For self-popped bonus bubbles, no penalty either

func show_floating_score(points, bubble_type, position):
	if not floating_score_scene:
		return
		
	var floating = floating_score_scene.instance()
	
	# Pass data to floating score - setup will handle positioning
	floating.setup(points, bubble_type, position)
	
	add_child(floating)

func game_over():
	game_active = false
	$SpawnTimer.stop()
	
	# Pop all existing bubbles
	pop_all_bubbles()
	
	# Update high score if needed
	if score > high_score:
		high_score = score
		save_high_score()
	
	# Show game over screen
	$HUD.show_game_over(score, high_score)
	$Music.stop()

func pop_all_bubbles():
	# Make all existing bubbles pop with a visual effect
	for child in get_children():
		if child is Area2D and child.has_method("handle_pop_interaction"):
			# We'll add a method to bubble for forced popping without points
			if child.has_method("pop_no_points"):
				child.pop_no_points()
			else:
				child.queue_free()

func _on_SpawnTimer_timeout():
	spawn_bubble()

func _on_HUD_start_game():
	new_game()

# High score saving/loading
func save_high_score():
	var file = File.new()
	if file.open("user://high_score.save", File.WRITE) == OK:
		file.store_var(high_score)
		file.close()

func load_high_score():
	var file = File.new()
	if file.file_exists("user://high_score.save") and file.open("user://high_score.save", File.READ) == OK:
		high_score = file.get_var()
		file.close()


func _on_HUD_reset_hi_score():
	reset_high_score()

# In Main.gd, add this function:
func reset_high_score():
	high_score = 0
	save_high_score()
	$HUD.update_high_score(high_score)  # Update the display
	
	# Optional: Show a confirmation message
	$HUD.show_message("High Score Reset!", 1.0)
