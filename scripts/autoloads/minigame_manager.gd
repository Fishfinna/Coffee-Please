extends Node

signal minigame_started(game_name: StringName)
signal minigame_finished(game_name: StringName, result: Dictionary)

const GAMES := {
	&"slider": preload("uid://d0kimncnegeqv"),
}

const BASE_SCENE: PackedScene = preload("uid://bxuvuy8cnlk12")

var is_playing := false

func play(game_name: StringName, anchor: Node2D, offset := Vector2(0, -80)) -> Dictionary:
	if is_playing or not GAMES.has(game_name):
		return {"started": false}

	var base := _find_instance(get_tree().root, BASE_SCENE.resource_path)
	if base == null:
		push_warning("No instance of %s in the tree" % BASE_SCENE.resource_path)
		return {"started": false}

	is_playing = true
	var game: Node2D = GAMES[game_name].instantiate()
	base.add_child(game)
	game.global_position = anchor.global_position + offset
	game.z_index = 100

	var outcome := {}
	game.finished.connect(func(r: Dictionary): outcome["result"] = r)
	minigame_started.emit(game_name)

	while not outcome.has("result") and is_instance_valid(game) and game.is_inside_tree():
		await get_tree().process_frame

	var result: Dictionary = outcome.get("result", {"cancelled": true})
	result["started"] = true

	is_playing = false
	minigame_finished.emit(game_name, result)
	return result

func kill():
	is_playing = false
	var result = {"cancelled": true}
	minigame_finished.emit("", result)
	return result
	
func _find_instance(node: Node, scene_path: String) -> Node:
	if node.scene_file_path == scene_path:
		return node
	for child in node.get_children():
		var found := _find_instance(child, scene_path)
		if found:
			return found
	return null
