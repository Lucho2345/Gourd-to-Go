extends RigidBody2D

var slam_cooldown: float = 1


func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	slam_cooldown -= delta
	
	# Slam when theres no cooldown and the player presses slam
	if slam_cooldown < 0 and Input.is_action_just_pressed("slam") and owner.playing:
		apply_impulse(Vector2(300, 1000)) # Launch the pumpkin diagonally down/right
		slam_cooldown = 1 # Reset slam cooldown
	
	# If the player stops, reset the game
	if (linear_velocity.length() < 1 and owner.playing) or global_position.y > 0:
		get_tree().reload_current_scene()
