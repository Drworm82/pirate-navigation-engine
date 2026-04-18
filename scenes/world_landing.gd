extends Node2D
class_name WorldLanding

var current_island_id: String = ""

func _ready() -> void:
	_identify_island()
	
	var canvas = CanvasLayer.new(); add_child(canvas)
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center)
	
	var panel = Panel.new(); panel.custom_minimum_size = Vector2(600, 500); center.add_child(panel)
	var vbox = VBoxContainer.new(); vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 30); panel.add_child(vbox)
	
	var island_name = GameState.islas_db[current_island_id]["nombre"] if current_island_id != "" else "Isla Desconocida"
	var title = Label.new(); title.text = "⚓ %s\n" % island_name.to_upper(); title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(title)
	vbox.add_child(HSeparator.new())
	
	# OPCIÓN 1: BAJARSE A LA ISLA (Siempre disponible)
	var btn_micro = Button.new(); btn_micro.text = "🏃 BAJARSE A LA ISLA"; btn_micro.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_micro)
	btn_micro.pressed.connect(func(): GameState.change_state(GameState.State.MICRO))
	
	vbox.add_child(HSeparator.new())
	
	# GESTIÓN DE SERVICIOS SEGÚN ISLA
	var has_shipyard = (current_island_id == "safe_zone" or current_island_id == "inicio")
	var has_map_shop = (current_island_id == "safe_zone")
	
	if has_shipyard or has_map_shop:
		var h_ship = HBoxContainer.new(); h_ship.alignment = BoxContainer.ALIGNMENT_CENTER; vbox.add_child(h_ship)
		
		if has_shipyard:
			var btn_repair = Button.new(); btn_repair.text = "🔧 ASTILLERO"; btn_repair.custom_minimum_size = Vector2(250, 50); h_ship.add_child(btn_repair)
			btn_repair.pressed.connect(func(): GameState.change_state(GameState.State.REPAIR))
		
		if has_map_shop:
			var btn_shop = Button.new(); btn_shop.text = "🛒 TIENDA"; btn_shop.custom_minimum_size = Vector2(250, 50); h_ship.add_child(btn_shop)
			btn_shop.pressed.connect(func(): GameState.change_state(GameState.State.SHOP))
		
		vbox.add_child(HSeparator.new())
	else:
		var no_service = Label.new(); no_service.text = "(Esta isla no tiene servicios portuarios)"; no_service.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; no_service.modulate = Color.GRAY; vbox.add_child(no_service)
	
	# BITÁCORA
	var btn_hub = Button.new(); btn_hub.text = "📜 BITÁCORA DE VIAJE"; vbox.add_child(btn_hub)
	btn_hub.pressed.connect(func(): GameState.change_state(GameState.State.HUB))

	vbox.add_child(HSeparator.new())
	
	# ZARPAR (Bloqueo solo en inicio si no hay bote)
	var btn_exit = Button.new(); btn_exit.text = "⛵ ZARPAR (Volver al Mar)"
	if current_island_id == "inicio" and not GameState.tutorial_done:
		btn_exit.text = "🔒 ZARPAR (Bloqueado: ¡Encuentra un bote!)"
		btn_exit.disabled = true
	
	btn_exit.modulate = Color.SKY_BLUE; btn_exit.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_exit)
	btn_exit.pressed.connect(func(): 
		# 🟢 IMPORTANTE: Notificar al GPS que NO abra el menú inmediatamente al volver
		GameState.set_meta("just_departed", true)
		GameState.change_state(GameState.State.MACRO)
	)

	vbox.add_child(HSeparator.new())
	
	# 🔴 BOTÓN DE RESET (Debug)
	var btn_reset = Button.new()
	btn_reset.text = "💀 BORRAR TODO (RESET)"
	btn_reset.modulate = Color.RED
	btn_reset.custom_minimum_size = Vector2(0, 40)
	vbox.add_child(btn_reset)
	btn_reset.pressed.connect(func():
		var supa = GameState.get_api()
		if supa: supa.delete_player_data()
	)

func _identify_island() -> void:
	for id in GameState.islas_db:
		if GameState.last_macro_position.distance_to(GameState.islas_db[id]["pos"]) < 300:
			current_island_id = id
			break
