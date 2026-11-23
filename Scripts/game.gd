extends Node2D

const TREE = preload("uid://dmm4swah48bni")

var playing = false

var nextTreePos: int = 3000

var mouseInStart = false
var slinging = false
var slingHoldPoint: Vector2


func _process(delta: float) -> void:
	# Camera scales
	var vertical_gap = maxf(100 - $Player.global_position.y + 100, 1.0)
	var viewport_height = get_viewport_rect().size.y
	var target_zoom_factor := clampf(viewport_height / vertical_gap, 0.2, 1)
	
	#$Camera2D.zoom = lerp($Camera2D.zoom, Vector2.ONE * target_zoom_factor, 3 * delta)
	$Camera2D.zoom = Vector2.ONE * target_zoom_factor
	
	var midpoint_y = clamp(($Player.global_position.y + 100) * 0.5, -500, -230)
	$Camera2D.global_position = Vector2($Player.global_position.x + 400/target_zoom_factor, midpoint_y)
	
	
	# Move ground
	if $Ground1.global_position.x - $Camera2D.global_position.x < -1600:
		$Ground1.global_position.x += 3200
	if $Ground2.global_position.x - $Camera2D.global_position.x < -1600:
		$Ground2.global_position.x += 3200
	if $Ground3.global_position.x - $Camera2D.global_position.x < -1600:
		$Ground3.global_position.x += 3200
	
	# Tree spawning
	if $Player.global_position.x + 2000 > nextTreePos:
		var newTree = TREE.instantiate()
		
		# Random color
		newTree.get_node("Leaves").modulate.h = randf_range(0, 0.15)
		newTree.get_node("Leaves").modulate.s = randf_range(0.6, 0.8)
		newTree.get_node("Leaves").modulate.v = randf_range(0.6, 0.8)
		
		newTree.global_position = Vector2(nextTreePos, randi_range(0, 50))
		
		newTree.z_index = -5
		
		add_child(newTree)
		
		nextTreePos += randi_range(500, 2000)
	
	# Distance label
	$UI/DistanceLabel.text = str(clamp(int(floor($Player.global_position.x/100)), 0, 99999999999999999)) + "yds" # Sets label to distance in yards (100px = 1yd)
	
	# Slingshot
	if slinging:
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
		
		$Slingshot/Line2D.set_point_position(1, $Player.global_position)
	else:
		$Slingshot/Line2D.set_point_position(1, lerp($Slingshot/Line2D.get_point_position(1), Vector2(0, -130), 0.2))
	
	if mouseInStart and Input.is_action_just_pressed("click"):
		slinging = true
		slingHoldPoint = $Player.global_position - get_global_mouse_position()
	
	if slinging and Input.is_action_just_released("click") and $Player.global_position.x > -10 and $Player.global_position.y < -120:
		slinging = false
		$Player.global_position = Vector2(0, -130)
	
	if slinging and Input.is_action_just_released("click"):
		slinging = false
		$Player.freeze = false
		$Player.apply_impulse(($Slingshot/StartArea.global_position - $Player.global_position)*20 + Vector2(100, 0))
	
	if $Player.global_position.x > 10:
		playing = true


func _on_start_area_mouse_entered() -> void:
	mouseInStart = true


func _on_start_area_mouse_exited() -> void:
	mouseInStart = false
