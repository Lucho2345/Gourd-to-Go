extends Node2D

const TREE = preload("uid://dmm4swah48bni")
const MUSHROOM = preload("uid://dp0jup6ldv21j")
const CLOUD = preload("uid://bmmrvn5dvjrb3")

var playing: bool = false
@export var difficulty: int = 400

var frame: int = 0

var nextTreePos: int = 1500
var nextMushroomPos: int = 3000
var nextCloudPos: int = 4000

@export var treeRange: Vector2 = Vector2(0, 100)
@export var mushroomRange: Vector2 = Vector2(0, 100)
@export var cloudRange: Vector2 = Vector2(0, 100)

var mouseInStart: bool = false
var slinging: bool = false
var slingHoldPoint: Vector2
var lastSlingPos: Vector2 = Vector2.ZERO


func _ready() -> void:
	$ParallaxBackground.visible = true
	
	if Global.runs > 0:
		$Hint.hide()
	
	SaveManager.load_game()
	Global.runs = SaveManager.data["runs"]
	Global.high_score = SaveManager.data["high_score"]
	Global.apples = SaveManager.data["apples"]
	
	if Global.high_score > 3000:
		$Flag.global_position.x = Global.high_score
		$Flag/Label.text = str(clamp(int(floor(float(Global.high_score)/100)), 0, 99999999999999999)) + "yds"
	
	$Slingshot/RunLabel.text = "Run " + str(Global.runs + 1)
	


func _process(_delta: float) -> void:
	frame += 1
	
	if !playing:
		$Player.slam_cooldown = 1500
	
	# Apple counter update
	$UI/AppleBasket/AppleCount.text = str(Global.apples)
	
	# High score
	if $Player.global_position.x > Global.high_score:
		Global.high_score = floor($Player.global_position.x)
	$UI/HighScoreLabel.text = "High Score: " + str(clamp(int(floor(Global.high_score/100.0)), 0, 99999999999999999)) + "yds"
	
	# Tree spawning
	if $Player.global_position.x + 6000 > nextTreePos:
		var newTree = TREE.instantiate()
		
		# Random color
		newTree.get_node("Leaves").modulate.h = randf_range(0, 0.12)
		newTree.get_node("Leaves").modulate.s = randf_range(0.6, 0.8)
		newTree.get_node("Leaves").modulate.v = randf_range(0.6, 0.8)
		
		newTree.global_position = Vector2(nextTreePos, randi_range(0, 50))
		
		newTree.z_index = -5
		
		add_child(newTree)
		
		nextTreePos += randi_range(int(treeRange.x), int(treeRange.y))
	
	# Mushroom spawning
	if $Player.global_position.x + 6000 > nextMushroomPos:
		var newMushroom = MUSHROOM.instantiate()
		newMushroom.global_position = Vector2(nextMushroomPos, 0)
		add_child(newMushroom)
		
		nextMushroomPos += randi_range(mushroomRange.x + mushroomRange.x*$Player.global_position.x/100/difficulty, mushroomRange.y + mushroomRange.y*$Player.global_position.x/100/difficulty)
	
	# Cloud spawning
	if $Player.global_position.x + 6000 > nextCloudPos:
		var newCloud = CLOUD.instantiate()
		newCloud.global_position = Vector2(nextCloudPos, randi_range(-1200, -500))
		add_child(newCloud)
		
		nextCloudPos += randi_range(cloudRange.x + cloudRange.x*$Player.global_position.x/100/difficulty, cloudRange.y + cloudRange.y*$Player.global_position.x/100/difficulty)
	
	# Camera scales
	if playing:
		var vertical_gap = maxf(100 - $Player.global_position.y + 100, 1.0)
		var viewport_height = get_viewport_rect().size.y
		var target_zoom_factor := clampf(viewport_height / vertical_gap, 0.2, 1)
		
		#$Camera2D.zoom = lerp($Camera2D.zoom, Vector2.ONE * target_zoom_factor, 3 * delta)
		$Camera2D.zoom = Vector2.ONE * target_zoom_factor
		
		var midpoint_y = clamp(($Player.global_position.y + 100) * 0.5, -500, -230)
		$Camera2D.global_position = Vector2($Player.global_position.x + 400/target_zoom_factor, midpoint_y)
	
	# Move ground
	if $Ground1.global_position.x - $Camera2D.global_position.x < -2400:
		$Ground1.global_position.x += 4000
	if $Ground2.global_position.x - $Camera2D.global_position.x < -2400:
		$Ground2.global_position.x += 4000
	if $Ground3.global_position.x - $Camera2D.global_position.x < -2400:
		$Ground3.global_position.x += 4000
	
	# Distance label
	$UI/DistanceLabel.text = str(clamp(int(floor($Player.global_position.x/100)), 0, 99999999999999999)) + "yds" # Sets label to distance in yards (100px = 1yd)
	
	#   ---------------   #
	# ---- Slingshot ---- #
	#   ---------------   #
	if slinging:
		if (lastSlingPos - $Player.global_position).length() > 1 and frame % 3 == 0:
			AudioManager.get_node("Pull").volume_db = clamp(($Slingshot/StartArea.global_position - $Player.global_position).length(), 0, 10) - 20
			AudioManager.get_node("Pull").pitch_scale = clamp(($Slingshot/StartArea.global_position - $Player.global_position).length()/20, 0, 0.6) + 0.4
			AudioManager.get_node("Pull").play()
		lastSlingPos = $Player.global_position
		
		# Move player to where the mouse is
		$Player.global_position = get_global_mouse_position() + slingHoldPoint
		
		# Make sure player is within bounds
		$Player.global_position.x = clamp($Player.global_position.x, -100, 0)
		$Player.global_position.y = clamp($Player.global_position.y, -130, -30)
		
		# If the player is more than 100px away from start area, make it 100px away
		if $Slingshot/StartArea.global_position.distance_to($Player.global_position) > 100:
			$Player.global_position = $Slingshot/StartArea.global_position.direction_to($Player.global_position)*100 + Vector2(0, -130)
		
		if $Slingshot/StartArea.global_position.distance_to($Player.global_position) > 5:
			$Player.rotation = $Slingshot/StartArea.global_position.angle_to_point($Player.global_position) - PI/2
		else:
			$Player.rotation_degrees = 22.5
		
		if ($Slingshot/StartArea.global_position - $Player.global_position).length() > 10:
			# Make the line look pretty
			var sling_vect: Vector2 = ($Player.global_position - $Slingshot/StartArea.global_position).normalized()
			$Slingshot/Line2D.set_point_position(1, $Player.global_position + sling_vect * 30 - sling_vect.orthogonal() * 20)
			$Slingshot/Line2D.set_point_position(2, $Player.global_position + sling_vect * 30 + sling_vect.orthogonal() * 20)
		else:
			$Slingshot/Line2D.set_point_position(1, lerp($Slingshot/Line2D.get_point_position(1), Vector2(-12, -107), 0.2))
			$Slingshot/Line2D.set_point_position(2, lerp($Slingshot/Line2D.get_point_position(1), Vector2(-11, -107), 0.2))
	else:
		$Slingshot/Line2D.set_point_position(1, lerp($Slingshot/Line2D.get_point_position(1), Vector2(-12, -107), 0.2))
		$Slingshot/Line2D.set_point_position(2, lerp($Slingshot/Line2D.get_point_position(1), Vector2(-11, -107), 0.2))
	
	if mouseInStart and Input.is_action_just_pressed("click"):
		slinging = true
		slingHoldPoint = $Player.global_position - get_global_mouse_position()
	
	if slinging and Input.is_action_just_released("click") and $Player.global_position.x > -10 and $Player.global_position.x < 10 and $Player.global_position.y < -120:
		slinging = false
		$Player.global_position = Vector2(0, -130)
		$Player.rotation_degrees = 22.5
	
	# Launch
	if slinging and Input.is_action_just_released("click"):
		slinging = false
		$Player.freeze = false
		
		# Set angular velocity to a value dependant on launch speed
		$Player.angular_velocity = ($Slingshot/StartArea.global_position - $Player.global_position).length()/10
		
		# Launch
		$Player.apply_impulse(($Slingshot/StartArea.global_position - $Player.global_position)*Global.slingshot_strength)
		
		AudioManager.get_node("Launch").play()
	if $Player.global_position.x > 10:
		playing = true
	
	# Delete all apples, trees, mushrooms that are behind the player
	for object in get_node("Objects").get_children():
		if object.global_position.x < global_position.x - 1000:
			object.queue_free()
	
	
	# Shop
	if Global.runs == 0:
		$UI/SlamCooldownBar.show()
	if playing:
		$UI/SlamCooldownBar.show()


func _on_start_area_mouse_entered() -> void:
	mouseInStart = true


func _on_start_area_mouse_exited() -> void:
	mouseInStart = false
