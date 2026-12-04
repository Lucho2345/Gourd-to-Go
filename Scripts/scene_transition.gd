extends CanvasLayer

func change_scene(target: String) -> void:
	$Transition1.play()
	$AnimationPlayer.play("dissolve")
	await $AnimationPlayer.animation_finished
	
	if target == "Restart":
		get_tree().reload_current_scene()
	else:
		get_tree().change_scene_to_file(target)
	
	await get_tree().create_timer(0.3).timeout
	
	$AnimationPlayer.play_backwards("dissolve")
	
	await get_tree().create_timer(0.25).timeout
	$Transition2.play()
