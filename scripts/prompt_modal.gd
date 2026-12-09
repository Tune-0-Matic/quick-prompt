extends Control
## Create / edit overlay. Writes through Storage; main refreshes on Storage.changed.

const CUSTOM := "Custom…"

var _id := ""


func _ready() -> void:
	%Category.item_selected.connect(_on_category)
	%Save.pressed.connect(_save)
	%Cancel.pressed.connect(hide)
	%Delete.pressed.connect(_delete)


## Pass {} for a new prompt, or a stored prompt to edit it.
func open(p: Dictionary) -> void:
	_id = p.get("id", "")
	%Heading.text = "Edit Prompt" if _id else "New Prompt"
	%Title.text = p.get("title", "")
	%Body.text = p.get("content", "")
	%Category.clear()
	for c in Storage.categories():
		%Category.add_item(c)
	%Category.add_item(CUSTOM)
	%Category.select(maxi(0, Storage.categories().find(p.get("category", ""))))
	%Custom.text = ""
	%Custom.hide()
	%Delete.visible = _id != ""
	%Delete.text = "Delete"
	%Save.text = "Save"
	show()
	%Title.grab_focus()


func _on_category(i: int) -> void:
	%Custom.visible = %Category.get_item_text(i) == CUSTOM
	if %Custom.visible:
		%Custom.grab_focus()


func _save() -> void:
	var title: String = %Title.text.strip_edges()
	var category: String = %Custom.text.strip_edges() if %Custom.visible else %Category.get_item_text(%Category.selected)
	if title == "":
		%Title.grab_focus()
		return
	if category == "":
		%Custom.grab_focus()
		return
	if Storage.upsert(_id, title, category, %Body.text):
		hide()
	else:
		%Save.text = "Save failed"


func _delete() -> void:
	if %Delete.text == "Delete":
		%Delete.text = "Confirm delete?"
	elif Storage.remove(_id):
		hide()
	else:
		%Delete.text = "Delete failed"
