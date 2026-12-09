extends Node
## Autoload "Storage": owns the prompt list and its JSON file.

signal changed

const DEFAULT_CATEGORIES: Array[String] = ["Basic Startup", "QA", "Scanner", "Design", "Parameters", "Commands", "GitHub"]

var path := "user://prompts.json"  # tests point this elsewhere
var prompts: Array[Dictionary] = []


func _ready() -> void:
	load_prompts()


func load_prompts() -> void:
	prompts.clear()
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is not Array:
		# Keep the unreadable file instead of overwriting it on the next save.
		DirAccess.rename_absolute(path, path + ".bad-%d" % Time.get_unix_time_from_system())
		push_error("prompts.json was unreadable; moved aside to %s.bad-*" % path)
		return
	for p in data:
		if p is Dictionary:  # hand-edited files may miss keys
			p.merge({"id": str(randi()), "title": "", "category": "", "content": "", "created_at": "", "updated_at": ""})
			prompts.append(p)


## Writes to a temp file then renames over the real one, so a crash never leaves half a file.
func save() -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("Cannot write %s: %s" % [tmp, error_string(FileAccess.get_open_error())])
		return false
	f.store_string(JSON.stringify(prompts, "\t", false))
	f.close()
	var err := DirAccess.rename_absolute(tmp, path)
	if err != OK:
		push_error("Cannot replace %s: %s" % [path, error_string(err)])
		return false
	changed.emit()
	return true


## Creates (empty id) or updates a prompt. Returns false if the disk write failed.
func upsert(id: String, title: String, category: String, content: String) -> bool:
	var now := Time.get_datetime_string_from_system(true)
	var p := find(id)
	if p.is_empty():
		p = {"id": "%d-%d" % [Time.get_unix_time_from_system() * 1000, randi() % 100000], "created_at": now}
		prompts.append(p)
	p.merge({"title": title, "category": category, "content": content, "updated_at": now}, true)
	return save()


func remove(id: String) -> bool:
	prompts.assign(prompts.filter(func(p): return p.id != id))
	return save()


func find(id: String) -> Dictionary:
	for p in prompts:
		if p.id == id:
			return p
	return {}


func categories() -> Array[String]:
	var out: Array[String] = DEFAULT_CATEGORIES.duplicate()
	for p in prompts:
		if p.category != "" and p.category not in out:
			out.append(p.category)
	return out
