extends SceneTree
## godot --path . -s res://tests/test_ui.gd [--write-movie out/f.png --fixed-fps 10]
## Drives main.tscn with in-memory prompts pointed at a throwaway file.

var main: Control
var frame := 0
var failed := false
var clipboard := DisplayServer.clipboard_get()  # the Copy check overwrites it


func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)


func _load_samples() -> void:
	var storage = root.get_node("Storage")
	storage.path = "user://test_ui_prompts.json"
	storage.prompts.assign([
		{"id": "1", "title": "Godot project kickoff", "category": "Basic Startup", "content": "Create a Godot 4.7 project with GL Compatibility.\nUse code-built scenes and add a headless smoke test.", "created_at": "", "updated_at": "2026-12-01"},
		{"id": "2", "title": "Push to GitHub", "category": "GitHub", "content": "git init, commit, gh repo create --private --push", "created_at": "", "updated_at": "2026-12-03"},
		{"id": "3", "title": "QA sweep", "category": "QA", "content": "Run every test, then click through the UI and report anything odd.", "created_at": "", "updated_at": "2026-12-02"},
	])
	storage.changed.emit()


func check(ok: bool, what: String) -> void:
	if not ok:
		printerr("test_ui FAILED at frame %d: %s" % [frame, what])
		failed = true


func _process(_delta: float) -> bool:
	frame += 1
	var list: Node = main.get_node("%List")
	match frame:
		2:
			_load_samples()
		5:
			check(list.get_child_count() == 3 and list.get_child(0).prompt.id == "2", "3 cards, newest first")
			main.get_node("%Search").text = "github"
			main.get_node("%Search").text_changed.emit("github")
		10:
			check(list.get_children().filter(func(c): return c.visible).size() == 1, "search filters to 1")
			main.get_node("%Search").text = ""
			main.get_node("%Search").text_changed.emit("")
			list.get_child(0).get_node("%Copy").pressed.emit()
		12:
			check(list.get_child(0).get_node("%Copy").text == "Copied!", "copy shows Copied!")
		15:
			list.get_child(1).get_node("%Edit").pressed.emit()
		20:
			var modal: Control = main.get_node("%Modal")
			check(modal.visible and modal.get_node("%Title").text == "QA sweep" and modal.get_node("%Delete").visible, "edit opens prefilled modal")
		25:
			main.get_node("%Modal").get_node("%Cancel").pressed.emit()
			root.get_node("Storage").prompts.clear()
			root.get_node("Storage").changed.emit()
		30:
			check(main.get_node("%Empty").visible, "empty state shown")
			check(not FileAccess.file_exists("user://test_ui_prompts.json"), "test never wrote to disk")
			DisplayServer.clipboard_set(clipboard)
			print("test_ui: FAILED" if failed else "test_ui: OK")
			quit(1 if failed else 0)
	return false
