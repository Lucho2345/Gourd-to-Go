extends StaticBody2D

var frame: int = 0

func _process(delta: float) -> void:
	frame += 1
	if frame % 10 == 0:
		for object in get_parent().get_children():
			if object.has_meta("mushroom"):
				if abs(object.global_position.x - global_position.x) < 500:
					queue_free()
