extends PanelContainer

signal edit_requested(id: String)

var prompt: Dictionary


func _ready() -> void:
	%Edit.pressed.connect(func(): edit_requested.emit(prompt.id))
	%Copy.pressed.connect(_copy)


func show_prompt(p: Dictionary) -> void:
	prompt = p
	%Title.text = p.title
	%Preview.text = p.content.left(400)  # only 2 lines show; skip shaping huge bodies
	%Badge.text = p.category
	%Badge.visible = p.category != ""
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color.from_hsv((hash(p.category) % 360) / 360.0, 0.6, 0.55)  # stable colour per category
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	%Badge.add_theme_stylebox_override("normal", sb)


func _copy() -> void:
	DisplayServer.clipboard_set(prompt.content)
	%Copy.text = "Copied!"
	%Copy.theme_type_variation = &"CopiedButton"
	# connect (not await) so a card freed by a list refresh just drops the callback
	get_tree().create_timer(1.5).timeout.connect(_reset_copy)


func _reset_copy() -> void:
	%Copy.text = "Copy"
	%Copy.theme_type_variation = &"PrimaryButton"
