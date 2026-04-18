extends CharacterBody2D
class_name PlayerMicro

const SPEED = 400.0

# Joystick virtual
var _joystick_active: bool = false
var _joystick_touch_index: int = -1
var _joystick_origin: Vector2 = Vector2.ZERO
var _joystick_delta: Vector2 = Vector2.ZERO
var _joystick_base: ColorRect
var _joystick_knob: ColorRect

func _ready() -> void:
	if not has_node("Sprite2D"):
		var sprite = Sprite2D.new(); sprite.name = "Sprite2D"
		sprite.texture = load("res://assets/Free Pixel Character Base Pack/character.png")
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.hframes = 7; sprite.vframes = 20; sprite.frame = 0
		sprite.scale = Vector2(4, 4)
		add_child(sprite)

	if not has_node("Camera2D"):
		var camera = Camera2D.new(); camera.name = "Camera2D"
		camera.position_smoothing_enabled = true
		add_child(camera); camera.make_current()

	_setup_joystick()

func _setup_joystick() -> void:
	var canvas = CanvasLayer.new(); add_child(canvas)

	_joystick_base = ColorRect.new()
	_joystick_base.color = Color(1, 1, 1, 0.15)
	_joystick_base.custom_minimum_size = Vector2(200, 200)
	_joystick_base.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 40)
	_joystick_base.visible = false
	canvas.add_child(_joystick_base)

	_joystick_knob = ColorRect.new()
	_joystick_knob.color = Color(1, 1, 1, 0.4)
	_joystick_knob.custom_minimum_size = Vector2(80, 80)
	_joystick_knob.visible = false
	canvas.add_child(_joystick_knob)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not _joystick_active:
			if event.position.x < get_viewport().get_visible_rect().size.x * 0.5:
				_joystick_active = true
				_joystick_touch_index = event.index
				_joystick_origin = event.position
				_joystick_base.position = _joystick_origin - Vector2(100, 100)
				_joystick_knob.position = _joystick_origin - Vector2(40, 40)
				_joystick_base.visible = true
				_joystick_knob.visible = true
		elif not event.pressed and event.index == _joystick_touch_index:
			_joystick_active = false
			_joystick_touch_index = -1
			_joystick_delta = Vector2.ZERO
			_joystick_base.visible = false
			_joystick_knob.visible = false

	elif event is InputEventScreenDrag and event.index == _joystick_touch_index:
		var raw = event.position - _joystick_origin
		_joystick_delta = raw.limit_length(80.0) / 80.0
		_joystick_knob.position = _joystick_origin + (_joystick_delta * 60) - Vector2(40, 40)

func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")

	if direction == Vector2.ZERO:
		if Input.is_key_pressed(KEY_W): direction.y -= 1
		if Input.is_key_pressed(KEY_S): direction.y += 1
		if Input.is_key_pressed(KEY_A): direction.x -= 1
		if Input.is_key_pressed(KEY_D): direction.x += 1

	if _joystick_active and _joystick_delta.length() > 0.1:
		direction = _joystick_delta

	velocity = direction.normalized() * SPEED
	move_and_slide()

	if direction.x != 0 and has_node("Sprite2D"):
		$Sprite2D.flip_h = direction.x < 0
