extends CharacterBody2D
class_name PlayerMicro

const SPEED = 400.0

func _ready() -> void:
	if not has_node("Sprite2D"):
		var sprite = Sprite2D.new(); sprite.name = "Sprite2D"
		sprite.texture = load("res://assets/Free Pixel Character Base Pack/character.png")
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST 
		sprite.hframes = 7; sprite.vframes = 20 
		sprite.frame = 0 
		sprite.scale = Vector2(4, 4)
		add_child(sprite)
	
	if not has_node("Camera2D"):
		var camera = Camera2D.new(); camera.name = "Camera2D"
		camera.position_smoothing_enabled = true; add_child(camera); camera.make_current()

func _physics_process(_delta: float) -> void:
	var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	if direction == Vector2.ZERO:
		if Input.is_key_pressed(KEY_W): direction.y -= 1
		if Input.is_key_pressed(KEY_S): direction.y += 1
		if Input.is_key_pressed(KEY_A): direction.x -= 1
		if Input.is_key_pressed(KEY_D): direction.x += 1
	
	velocity = direction.normalized() * SPEED
	move_and_slide()
	
	if direction.x != 0:
		$Sprite2D.flip_h = direction.x < 0
