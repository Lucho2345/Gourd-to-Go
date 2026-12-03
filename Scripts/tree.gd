extends Node2D

const APPLE = preload("uid://cjmjug2st1epe")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for appleSpawn in $AppleSpawns.get_children():
		if randf() < 0.5:
			var newApple = APPLE.instantiate()
			newApple.position = appleSpawn.position + Vector2(randi_range(-20, 20), randi_range(-20, 20))
			add_child(newApple)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
