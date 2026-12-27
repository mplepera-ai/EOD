extends Control
## Android-only benchmark selector. It writes only the requested harness profile
## under user:// and then enters the unchanged benchmark scene.
const PROFILE_PATH := "user://benchmark_profile.txt"
func _ready() -> void:
	for profile: String in ["A", "B", "C", "D"]:
		var button := Button.new()
		button.text = "Run Profile " + profile
		button.custom_minimum_size = Vector2(420, 72)
		button.pressed.connect(_run.bind(profile))
		$Margin/VBox.add_child(button)
	var note := Label.new()
	note.text = "Results are saved in user://benchmark/\nUse the device file export procedure after each run."
	$Margin/VBox.add_child(note)
func _run(profile: String) -> void:
	var file := FileAccess.open(PROFILE_PATH, FileAccess.WRITE)
	file.store_string(profile); file.close()
	get_tree().change_scene_to_file("res://performance/benchmark.tscn")
