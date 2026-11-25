extends Node2D

func _process(delta: float) -> void:
	pass


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		body.linear_velocity.y = -1300
		body.linear_velocity.x += 800
		
		AudioManager.get_node("Boing").play()
		
		var tween = create_tween()
		tween.set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(self, "scale", Vector2(1, 0.8), 0.1)
		tween.tween_property(self, "scale", Vector2(1, 1.2), 0.1)
		tween.tween_property(self, "scale", Vector2(1, 1), 0.1)
