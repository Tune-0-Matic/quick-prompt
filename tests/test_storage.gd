extends SceneTree
## godot --headless --path . -s res://tests/test_storage.gd
## Uses its own file, never the real user://prompts.json.

var failed := 0
var checks := 0


func check(ok: bool) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("test_storage: check #%d failed" % checks)


func _init() -> void:
	var s = load("res://scripts/storage_manager.gd").new()
	s.path = "user://test_prompts.json"
	DirAccess.remove_absolute(s.path)
	s.load_prompts()
	check(s.prompts.is_empty())

	check(s.upsert("", "Hello", "QA", "line1\nline2"))
	check(s.upsert("", "Custom one", "My Cat", "x"))
	var id: String = s.prompts[0].id
	check(s.upsert(id, "Hello 2", "QA", "changed"))
	check(s.prompts.size() == 2 and s.find(id).title == "Hello 2" and s.find(id).created_at != "")
	check("My Cat" in s.categories() and s.categories().count("QA") == 1)

	s.load_prompts()  # round-trip through disk
	check(s.prompts.size() == 2 and s.find(id).content == "changed")
	check(s.remove(id))
	s.load_prompts()
	check(s.prompts.size() == 1 and s.find(id).is_empty())
	check(not FileAccess.file_exists(s.path + ".tmp"))

	# corrupt file is moved aside, not overwritten
	var f := FileAccess.open(s.path, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	s.load_prompts()
	check(s.prompts.is_empty() and not FileAccess.file_exists(s.path))
	for name in DirAccess.get_files_at("user://"):
		if name.begins_with("test_prompts.json"):
			DirAccess.remove_absolute("user://" + name)
	s.free()
	print("test_storage: FAILED" if failed else "test_storage: OK (%d checks)" % checks)
	quit(1 if failed else 0)
