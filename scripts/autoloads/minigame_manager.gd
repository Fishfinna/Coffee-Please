extends Node

signal minigame_started(game_name: StringName)
signal minigame_finished(game_name: StringName, result: Dictionary)

const GAMES := {
	&"slider": preload("uid://d0kimncnegeqv"),
}

var is_playing := false

# TODO: if the day ends the minigame should also be closed (link it and destroy it with the shop)

func play(game_name: StringName, anchor: Node2D, offset := Vector2(0, -80)) -> Dictionary:
	if is_playing or not GAMES.has(game_name):
		return {"started": false}

	is_playing = true
	var game: Node2D = GAMES[game_name].instantiate()
	get_tree().current_scene.add_child(game)
	game.global_position = anchor.global_position + offset
	game.z_index = 100
	minigame_started.emit(game_name)

	var result: Dictionary = await game.finished
	result["started"] = true

	is_playing = false
	minigame_finished.emit(game_name, result)
	return result
