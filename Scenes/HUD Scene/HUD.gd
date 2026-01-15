extends CanvasLayer

signal start_game
signal reset_hi_score

var current_high_score = 0
var game_over_in_progress = false

func _ready():
	print("HUD: Ready function called")
	print("Message node exists:", $Message != null)
	print("StartButton node exists:", $StartButton != null)
	print("MessageTimer node exists:", $MessageTimer != null)

func show_message(text, duration = 2.0):
	print("HUD: Showing message:", text)
	$Message.text = text
	$Message.show()
	$MessageTimer.wait_time = duration
	$MessageTimer.start()
	
func show_game_over(score, high_score):
	print("HUD: show_game_over called with score:", score, " high_score:", high_score)
	
	if game_over_in_progress:
		print("HUD: Game over already in progress, returning")
		return
		
	game_over_in_progress = true
	
	# Update the high score display
	update_high_score(high_score)
	
	# Show game over message with scores
	$Message.text = "Game Over!\nScore: " + str(score) + "\nHigh Score: " + str(high_score)
	$Message.show()
	print("HUD: Game over message shown")
	
	# Wait for message timer (2 seconds)
	print("HUD: Waiting for message timer...")
	$MessageTimer.wait_time = 2.0
	$MessageTimer.start()
	yield($MessageTimer, "timeout")
	print("HUD: Message timer timeout")
	
	# Show final message
	$Message.text = "Bubble Popper\nHigh Score: " + str(high_score)
	$Message.show()
	print("HUD: Final message shown")
	
	# Small delay before showing button
	print("HUD: Waiting 0.5 seconds...")
	yield(get_tree().create_timer(0.5), "timeout")
	print("HUD: Delay complete")
	
#	$StartButton.rect_position.x -= 40
	center_button_horizontally()
	$StartButton.text = "Play Again"
	
	$StartButton.show()
	print("HUD: StartButton should be visible now")
	
	$RstHiScrButton.show()
	
	game_over_in_progress = false
	print("HUD: show_game_over finished")

func update_score(score):
	var score_text = str(score)
	$ScoreLabel.text = "Scr: " + score_text
	
	# Dynamically adjust font size if score is too long
	var font_size = 32
	if len(score_text) > 6:
		font_size = 24
	elif len(score_text) > 8:
		font_size = 20
	
	var font = $ScoreLabel.get_font("font")
	font.size = font_size
	$ScoreLabel.add_font_override("font", font)

func update_lives(lives):
	$LivesLabel.text = "Lives: " + str(lives)
	
func update_high_score(high_score):
	current_high_score = high_score
	$HighScoreLabel.text = "HiScr: " + str(high_score)

func _on_MessageTimer_timeout():
	print("HUD: MessageTimer timeout callback")
	$Message.hide()

func _on_StartButton_pressed():
	print("HUD: StartButton pressed")
	$StartButton.hide()
	$Message.hide()
	$RstHiScrButton.hide()
	emit_signal("start_game")

func reset():
	print("HUD: Reset called")
	game_over_in_progress = false

# Helper function to center the button
func center_button_horizontally():
	# Wait one frame for button to resize with new text
	yield(get_tree(), "idle_frame")
	var viewport_size = get_viewport().get_visible_rect().size
	var button_width = $StartButton.rect_size.x
	$StartButton.rect_position.x = (viewport_size.x - button_width) / 2


func _on_RstHiScrButton_pressed():
	emit_signal("reset_hi_score")
