@tool
extends CanvasLayer

## Force touch controls visible on desktop and inside the Godot editor for layout previewing.
@export var force_show_in_editor: bool = false:
	set(value):
		force_show_in_editor = value
		if is_node_ready():
			_update_visibility()

## Slightly enlarges each circular touch hitbox relative to its visual button radius.
@export_range(0.5, 1.5, 0.05) var hitbox_scale: float = 1.1:
	set(value):
		hitbox_scale = value
		if is_node_ready():
			_sync_all_hitboxes()

const NORMAL_SCALE := Vector2.ONE
const PRESSED_SCALE := Vector2(0.92, 0.92)
const NORMAL_MODULATE := Color(1.0, 1.0, 1.0, 0.85)
const PRESSED_MODULATE := Color(1.0, 1.0, 1.0, 1.0)

@onready var _left_slot: Control = $Root/BottomLeft/LeftSlot
@onready var _right_slot: Control = $Root/BottomLeft/RightSlot
@onready var _jump_slot: Control = $Root/BottomRight/JumpSlot
@onready var _restart_slot: Control = $Root/TopRight/RestartSlot

@onready var _left_btn: TouchScreenButton = $Root/BottomLeft/LeftSlot/TouchButton
@onready var _right_btn: TouchScreenButton = $Root/BottomLeft/RightSlot/TouchButton
@onready var _jump_btn: TouchScreenButton = $Root/BottomRight/JumpSlot/TouchButton
@onready var _restart_btn: TouchScreenButton = $Root/TopRight/RestartSlot/TouchButton

var _button_slots: Dictionary[TouchScreenButton, Control] = {}
var _normal_style: StyleBoxFlat
var _pressed_style: StyleBoxFlat


func _ready() -> void:
	_build_styles()

	_button_slots = {
		_left_btn: _left_slot,
		_right_btn: _right_slot,
		_jump_btn: _jump_slot,
		_restart_btn: _restart_slot,
	}

	for btn: TouchScreenButton in _button_slots:
		var slot: Control = _button_slots[btn]
		slot.resized.connect(_sync_hitbox.bind(slot, btn))
		_set_slot_visual(slot, false)

		if not Engine.is_editor_hint():
			btn.pressed.connect(_on_button_pressed.bind(slot))
			btn.released.connect(_on_button_released.bind(slot))

	if not Engine.is_editor_hint():
		_restart_btn.pressed.connect(_on_restart_pressed)

	_sync_all_hitboxes()
	_update_visibility()


func _build_styles() -> void:
	_normal_style = StyleBoxFlat.new()
	_normal_style.bg_color = Color(0.08, 0.11, 0.18, 0.32)
	_normal_style.border_color = Color(1.0, 1.0, 1.0, 0.58)
	_normal_style.set_border_width_all(3)
	_normal_style.set_corner_radius_all(999)
	_normal_style.anti_aliasing = true

	_pressed_style = StyleBoxFlat.new()
	_pressed_style.bg_color = Color(1.0, 1.0, 1.0, 0.34)
	_pressed_style.border_color = Color(1.0, 1.0, 1.0, 0.94)
	_pressed_style.set_border_width_all(3)
	_pressed_style.set_corner_radius_all(999)
	_pressed_style.anti_aliasing = true


func _should_show_controls() -> bool:
	if Engine.is_editor_hint():
		return force_show_in_editor
	return force_show_in_editor or OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()


func _update_visibility() -> void:
	visible = _should_show_controls()


func _sync_all_hitboxes() -> void:
	for btn: TouchScreenButton in _button_slots:
		var slot: Control = _button_slots[btn]
		_sync_hitbox(slot, btn)


func _sync_hitbox(slot: Control, btn: TouchScreenButton) -> void:
	var half_size: Vector2 = slot.size * 0.5
	slot.pivot_offset = half_size
	btn.position = half_size

	var icon: Polygon2D = slot.get_node_or_null("Icon") as Polygon2D
	if icon != null:
		icon.position = half_size

	var circle: CircleShape2D = btn.shape as CircleShape2D
	if circle == null:
		circle = CircleShape2D.new()
		btn.shape = circle
	circle.radius = maxf(minf(half_size.x, half_size.y) * hitbox_scale, 1.0)


func _set_slot_visual(slot: Control, is_pressed: bool) -> void:
	var bg: Panel = slot.get_node_or_null("Background") as Panel
	if bg != null:
		bg.add_theme_stylebox_override("panel", _pressed_style if is_pressed else _normal_style)
	slot.pivot_offset = slot.size * 0.5
	slot.scale = PRESSED_SCALE if is_pressed else NORMAL_SCALE
	slot.modulate = PRESSED_MODULATE if is_pressed else NORMAL_MODULATE


func _on_button_pressed(slot: Control) -> void:
	_set_slot_visual(slot, true)


func _on_button_released(slot: Control) -> void:
	_set_slot_visual(slot, false)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
