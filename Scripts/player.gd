extends RigidBody2D

var slam_cooldown: float = 0
var slam_cooldown_max: float = 1500

var x_last = 0

var time_since_last_move: float = 0.0

func _ready() -> void:
	get_parent().get_node("UI/SlamCooldownBar").max_value = slam_cooldown_max
	physics_material_override.bounce = Global.bounce_strength


func _process(delta: float) -> void:
	slam_cooldown -= clamp(global_position.x - x_last, 0, 100)
	x_last = global_position.x
	get_parent().get_node("UI/SlamCooldownBar").value = slam_cooldown_max - slam_cooldown
	
	# Slam when theres no cooldown and the player presses slam
	if slam_cooldown < 0 and Input.is_action_just_pressed("slam") and owner.playing:
		linear_velocity.y = 1000*Global.slam_strength # Launch the pumpkin down
		linear_velocity.x += 300*Global.slam_strength # Launch the pumpkin right
		slam_cooldown = slam_cooldown_max # Reset slam cooldown
	
	if linear_velocity.length() < 3 and !get_parent().slinging:
		time_since_last_move += delta
	else:
		time_since_last_move = 0.0
	
	# If the player stops, reset the game
	if global_position.x < -200:
		global_position = Vector2(0, -130)
		linear_velocity = Vector2.ZERO
		freeze = true
		rotation = 0
	if  (time_since_last_move > 0.5 and !get_parent().slinging and global_position != Vector2(0, -130)) or global_position.y > 100:
		get_tree().reload_current_scene()
		if owner.playing:
			Global.runs += 1
