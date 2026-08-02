extends Control

@export var teleprompter_bg: ColorRect
@export var teleprompter_margin: MarginContainer
@export var teleprompter_scroll: ScrollContainer
@export var teleprompter_vbox: VBoxContainer
@export var teleprompter_label: RichTextLabel

@export_category("Script controls")
@export var button_hide_scripts: Button
@export var button_show_scripts: Button
@export var vbox_scripts: VBoxContainer

@export_category("Setting controls")
@export var button_hide_settings: Button
@export var button_show_settings: Button
@export var vbox_settings: VBoxContainer
@export var slider_font_size: HSlider
@export var slider_scroll_speed: HSlider
@export var slider_prompt_width: HSlider
@export var hmirror: CheckButton
@export var vmirror: CheckButton

var is_playing: bool = false
var current_scroll: float = 0.0
var active_scroll_speed: float = 0.0
var is_dragging: bool = false
var touch_start_pos: Vector2



func _ready() -> void:
	var _err: int = ScriptHandler.scripts_updated.connect(_update_scripts)
	_err = ScriptHandler.script_received.connect(load_script)
	_update_scripts()

	slider_font_size.value = Settings.font_size
	slider_scroll_speed.value = Settings.scroll_speed
	slider_prompt_width.value = Settings.prompt_width
	hmirror.button_pressed = Settings.h_mirror
	vmirror.button_pressed = Settings.v_mirror

	_update_font_size(Settings.font_size)
	_on_scroll_speed_h_slider_value_changed(Settings.scroll_speed)
	_update_prompt_width(Settings.prompt_width)
	_update_mirror(Settings.h_mirror, Settings.v_mirror)

	hide_settings(true)
	hide_scripts(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("teleprompt_play_pause"):
		is_playing = not is_playing
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("teleprompt_speed_up"):
		_on_scroll_speed_h_slider_value_changed(Settings.scroll_speed + 1.0)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("teleprompt_speed_down"):
		_on_scroll_speed_h_slider_value_changed(Settings.scroll_speed - 1.0)
		get_viewport().set_input_as_handled()
	elif event.is_action("teleprompt_up") or event.is_action("teleprompt_down"):
		get_viewport().set_input_as_handled()

	if event is InputEventScreenTouch:
		var touch_event: InputEventScreenTouch = event
		if touch_event.pressed:
			is_dragging = false
			touch_start_pos = touch_event.position
		else:
			if not is_dragging and touch_start_pos.distance_to(touch_event.position) < 20:
				is_playing = not is_playing
			is_dragging = false
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		var screen_drag_event: InputEventScreenDrag = event
		is_dragging = true
		current_scroll -= screen_drag_event.relative.y
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if Input.is_action_pressed("teleprompt_up"):
		current_scroll = max(0.0, current_scroll - 500.0 * delta)
	if Input.is_action_pressed("teleprompt_down"):
		current_scroll += 500.0 * delta

	if is_playing and not is_dragging:
		current_scroll += active_scroll_speed * 20.0 * delta

	teleprompter_scroll.scroll_vertical = int(current_scroll)
	if teleprompter_scroll.scroll_vertical != int(current_scroll):
		current_scroll = float(teleprompter_scroll.scroll_vertical)


func _update_scripts() -> void:
	for child: Control in vbox_scripts.get_children():
		vbox_scripts.remove_child(child)
		child.queue_free()

	for script_index: int in ScriptHandler.scripts.size():
		var script_data: PackedStringArray = ScriptHandler.scripts[script_index]
		var hbox: HBoxContainer = HBoxContainer.new()
		var button_script: Button = Button.new()
		var button_delete: TextureButton = TextureButton.new()
		hbox.add_child(button_script)
		hbox.add_child(button_delete)

		button_delete.texture_normal = load("uid://dvjebqos5r0hn")
		button_delete.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		button_delete.ignore_texture_size = true
		button_delete.custom_minimum_size = Vector2i(30, 30)
		if button_delete.pressed.connect(ScriptHandler.delete_script.bind(script_index)):
			printerr("Main: Couldn't connect delete button!")

		button_script.text = script_data[0]
		button_script.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if button_script.pressed.connect(load_script.bind(script_index)):
			printerr("Main: Couldn't connect script button!")

		vbox_scripts.add_child(hbox)

	var button_add_clipboard: Button = Button.new()
	var _err: int = button_add_clipboard.pressed.connect(ScriptHandler._add_from_clipboard)

	button_add_clipboard.text = "Add from clipboard"
	vbox_scripts.add_child(HSeparator.new())
	vbox_scripts.add_child(button_add_clipboard)


func load_script(script_index: int) -> void:
	teleprompter_label.text = "[center]" + ScriptHandler.scripts[script_index][1] + "[/center]"
	is_playing = false
	current_scroll = 0.0
	teleprompter_scroll.scroll_vertical = 0
	hide_scripts(true)

	await get_tree().process_frame
	await get_tree().process_frame


# -- Font size setting --

func _on_font_size_h_slider_value_changed(value: float) -> void:
	Settings.font_size = int(value)
	Settings.save_settings()
	_update_font_size(int(value))


func _update_font_size(value: int) -> void:
	teleprompter_label.add_theme_font_size_override("normal_font_size", value)
	teleprompter_label.add_theme_font_size_override("bold_font_size", value)
	teleprompter_label.add_theme_font_size_override("italics_font_size", value)


# -- Scroll speed setting --

func _on_scroll_speed_h_slider_value_changed(value: float) -> void:
	Settings.scroll_speed = int(value)
	Settings.save_settings()
	_update_scroll_speed(int(value))


func _update_scroll_speed(value: int) -> void:
	active_scroll_speed = value


# -- Prompt width setting --

func _on_prompt_width_h_slider_value_changed(value: float) -> void:
	Settings.prompt_width = int(value)
	Settings.save_settings()
	_update_prompt_width(int(value))


func _update_prompt_width(value: int) -> void:
	var margin_px: int = int((get_viewport_rect().size.x * (100 - value) / 100.0) / 2.0)
	teleprompter_margin.add_theme_constant_override("margin_left", margin_px)
	teleprompter_margin.add_theme_constant_override("margin_right", margin_px)


# -- Mirror setting --

func _on_hmirror_check_button_toggled(toggled_on: bool) -> void:
	Settings.h_mirror = toggled_on
	Settings.save_settings()
	_update_mirror(toggled_on, Settings.v_mirror)


func _on_vmirror_check_button_toggled(toggled_on: bool) -> void:
	Settings.v_mirror = toggled_on
	Settings.save_settings()
	_update_mirror(Settings.h_mirror, toggled_on)


func _update_mirror(horizontal: bool, vertical: bool) -> void:
	teleprompter_vbox.offset_transform_scale.x = -1 if horizontal else 1
	teleprompter_vbox.offset_transform_scale.y = -1 if vertical else 1


# -- Visibility --

func hide_settings(value: bool) -> void:
	vbox_settings.visible = !value
	button_show_settings.visible = value
	get_viewport().set_input_as_handled()


func hide_scripts(value: bool) -> void:
	# The vbox_scripts node is the node for adding the script buttons to.
	# We need the parent node to become invisible as that one contains the
	# 'hide scripts' button
	(vbox_scripts.get_parent() as VBoxContainer).visible = !value
	button_show_scripts.visible = value
	get_viewport().set_input_as_handled()
