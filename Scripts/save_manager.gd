extends Node

const SAVE_PATH := "user://savegame.save"

var data := {
	"runs": 0,
	"high_score": 0,
	"apples": 0
}

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var json_text := file.get_as_text()
	file.close()
	
	var parsed = JSON.parse_string(json_text)
	if parsed is Dictionary:
		for key in parsed:
			data[key] = parsed[key]
