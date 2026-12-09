extends Control

const CARD := preload("res://scenes/prompt_card.tscn")
const SLEEP_FOCUSED := 33000
const SLEEP_UNFOCUSED := 100000


func _ready() -> void:
	get_window().min_size = Vector2i(380, 420)
	%NewButton.pressed.connect(_open_modal.bind({}))
	%CreateFirst.pressed.connect(_open_modal.bind({}))
	%Search.text_changed.connect(_filter.unbind(1))
	%Filter.item_selected.connect(_filter.unbind(1))
	Storage.changed.connect(_rebuild)
	_rebuild()


func _rebuild() -> void:
	var picked: String = %Filter.get_item_text(%Filter.selected) if %Filter.selected > 0 else ""
	%Filter.clear()
	%Filter.add_item("All")
	for c in Storage.categories():
		%Filter.add_item(c)
		if c == picked:
			%Filter.select(%Filter.item_count - 1)
	for card in %List.get_children():
		%List.remove_child(card)
		card.queue_free()
	var newest_first := Storage.prompts.duplicate()
	newest_first.sort_custom(func(a, b): return a.updated_at > b.updated_at)
	for p in newest_first:
		var card := CARD.instantiate()
		%List.add_child(card)
		card.show_prompt(p)
		card.edit_requested.connect(func(id): _open_modal(Storage.find(id)))
	%Empty.visible = Storage.prompts.is_empty()
	%Scroll.visible = not %Empty.visible
	_filter()


func _filter() -> void:
	var q: String = %Search.text.strip_edges().to_lower()
	var cat: String = %Filter.get_item_text(%Filter.selected)
	for card in %List.get_children():
		var p: Dictionary = card.prompt
		card.visible = (%Filter.selected == 0 or p.category == cat) \
			and (q == "" or q in ("%s\n%s\n%s" % [p.title, p.category, p.content]).to_lower())


func _open_modal(p: Dictionary) -> void:
	%Modal.open(p)


func _shortcut_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo and event.is_command_or_control_pressed()):
		return
	if %Modal.visible:
		return
	if event.keycode == KEY_N:
		_open_modal({})
	elif event.keycode == KEY_F:
		%Search.grab_focus()
		%Search.select_all()
	else:
		return
	get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	# Low-processor mode already skips redraws; sleeping longer while unfocused cuts idle wakeups ~3x.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		OS.low_processor_usage_mode_sleep_usec = SLEEP_UNFOCUSED
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		OS.low_processor_usage_mode_sleep_usec = SLEEP_FOCUSED
