extends Node2D
class_name WorldSunk

func _ready() -> void:
	var bg = ColorRect.new()
	bg.color = Color(0.0, 0.05, 0.15)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var cam = Camera2D.new(); add_child(cam); cam.make_current()

	var canvas = CanvasLayer.new(); add_child(canvas)
	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	canvas.add_child(vbox)

	var title = Label.new()
	title.text = "💀 TU BARCO SE HA HUNDIDO"
	title.modulate = Color(0.4, 0.7, 1.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var sub = Label.new()
	sub.text = "\nHas perdido todos tus doblones.\nTu barco regresa a la Isla del Despertar\nen estado crítico...\n"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.modulate = Color(0.6, 0.6, 0.8)
	vbox.add_child(sub)

	var ship_status = Label.new()
	ship_status.text = "⚓ Casco: %d%% | ⛵ Velas: %d%%" % [
		int(GameState.player_ship.hull_hp),
		int(GameState.player_ship.sails_hp)
	]
	ship_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ship_status.modulate = Color.RED
	vbox.add_child(ship_status)

	# Auto-regresar al mapa tras 3 segundos
	await get_tree().create_timer(3.0).timeout
	GameState.last_macro_position = GameState.islas_db["inicio"]["pos"]
	GameState.macro_trip_destination = Vector2.INF
	GameState.change_state(GameState.State.MACRO)
