extends CanvasLayer

func change_scene(target: String) -> void:
	$AnimationPlayer.play("dissolve")
	await $AnimationPlayer.animation_finished
	
	if target == "Restart":
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(target)
	
	#await get_tree().create_timer(0.5).timeout
	
	$AnimationPlayer.play_backwards("dissolve")
