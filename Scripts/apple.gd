extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	# Pick what apple type it is. 4/5 chance for normal apple, 1/5 chance for a green apple
	$AnimatedSprite2D.frame = RandomNumberGenerator.new().rand_weighted([4, 1])


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_apple_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		queue_free()
		# Give 1 apple if its a normal apple, 5 if its a green apple
		Global.apples += 1 + 4*$AnimatedSprite2D.frame
		AudioManager.get_node("Eat").play()
