extends RigidBody2D

var slam_cooldown: float = 0
var slam_cooldown_max: float = 1500

var x_last = 0
var last_speed = 0

var lost = false

var time_since_last_move: float = 0.0

func _ready() -> void:
	get_parent().get_node("UI/SlamCooldownBar").max_value = slam_cooldown_max
	physics_material_override.bounce = Global.bounce_strength


func _process(delta: float) -> void:
	# Limit velocity to 2500
	if linear_velocity.x > 2500:
		linear_velocity.x = 2500
	
	# Limit height kinda
	if global_position.y > 2000:
		linear_velocity.y *= 0.95
	
	slam_cooldown -= clamp(global_position.x - x_last, 0, 20)
	x_last = global_position.x
	get_parent().get_node("UI/SlamCooldownBar").value = slam_cooldown_max - slam_cooldown
	
	# Slam when theres no cooldown and the player presses slam
	if slam_cooldown < 0 and Input.is_action_just_pressed("slam") and owner.playing:
		linear_velocity.y = 1000*Global.slam_strength # Launch the pumpkin down
		linear_velocity.x += 300*Global.slam_strength # Launch the pumpkin right
		slam_cooldown = slam_cooldown_max # Reset slam cooldown
		
		AudioManager.get_node("Slam").play()
	
	if linear_velocity.length() < 15 and !get_parent().slinging:
		time_since_last_move += delta
	else:
		time_since_last_move = 0.0
	
	if global_position.x < -200:
		global_position = Vector2(0, -130)
		linear_velocity = Vector2.ZERO
		freeze = true
		rotation = 0
	
	# If the player stops, reset the game and save game
	if  ((time_since_last_move > 0.2 and !get_parent().slinging and global_position != Vector2(0, -130)) or global_position.y > 100) and !lost:
		lost = true
		SceneTransition.change_scene("Restart")
		if owner.playing:
			Global.runs += 1
		
		SaveManager.data["runs"] = Global.runs
		SaveManager.data["high_score"] = Global.high_score
		SaveManager.data["apples"] = Global.apples
		SaveManager.save_game()

func _physics_process(_delta: float) -> void:
	last_speed = linear_velocity.length()

func _on_body_entered(body: Node) -> void:
	if last_speed > 200.0:
		AudioManager.get_node("Thud").volume_db = clamp((last_speed-100)/100, -10, 20) - 20
		AudioManager.get_node("Thud").play()
	
	if body.has_meta("hay") and linear_velocity.length() > 100:
		linear_velocity *= 0.5
