extends Node2D

var playing = false
var mouseInStart = false
var slinging = false
var slingHoldPoint: Vector2

func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	# Camera follows player
	if playing:
		$Camera2D.global_position = lerp($Camera2D.global_position, $Player.global_position + Vector2(400, 0), 0.1)
	
	
	# Move ground
	if $Ground1.global_position.x - $Camera2D.global_position.x < -1600:
		$Ground1.global_position.x += 3200
	if $Ground2.global_position.x - $Camera2D.global_position.x < -1600:
		$Ground2.global_position.x += 3200
	
	# Distance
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
		$Player.apply_impulse(($Slingshot/StartArea.global_position - $Player.global_position)*10 + Vector2(100, 0))
	
	if $Player.global_position.x > 10:
		playing = true


func _on_start_area_mouse_entered() -> void:
	mouseInStart = true


func _on_start_area_mouse_exited() -> void:
	mouseInStart = false
