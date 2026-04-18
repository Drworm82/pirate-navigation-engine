extends Node2D
class_name WorldMacro

var ship_visual: Sprite2D
var route_line: Line2D
var nav_controller: NavigationController

# UI Nodes
var _ui_layer: CanvasLayer
var _label_debug: Label
var _label_eta: Label
var _label_hint: Label # 🟢 Instrucciones para el jugador
var _btn_cancel: Button
var _btn_land: Button
var _menu_locked: bool = false # 🟢 Evita bucles infinitos al zarpar
var _camera: Camera2D
var _is_panning: bool = false

func _ready() -> void:
	_setup_visuals()
	_setup_ui()
	
	# Posicionar barco al inicio o última posición guardada
	var start_pos = GameState.last_macro_position
	if start_pos == Vector2.ZERO:
		start_pos = GameState.islas_db["inicio"]["pos"]
	
	ship_visual.position = start_pos; GameState.last_macro_position = start_pos
	
	_camera = Camera2D.new()
	_camera.zoom = Vector2(0.15, 0.15)
	_camera.position = start_pos
	_camera.position_smoothing_enabled = true
	add_child(_camera)
	_camera.make_current()
	
	# 🟢 AUTO-INICIO: Si ya tenemos un destino (de la Bitácora), empezamos a navegar
	if GameState.macro_trip_destination != Vector2.INF:
		print("[GPS] Reanudando viaje desde Bitácora hacia: ", GameState.macro_trip_destination)
		_start_visual_navigation(GameState.macro_trip_destination)

func _start_visual_navigation(dest: Vector2) -> void:
	nav_controller.start_travel(ship_visual.position, dest)
	route_line.clear_points()
	route_line.add_point(ship_visual.position)
	route_line.add_point(dest)
	_btn_cancel.visible = true
	_label_hint.visible = false

func _setup_visuals() -> void:
	# Mar de fondo (infinito)
	var sea = ColorRect.new(); sea.color = Color(0.05, 0.1, 0.2); sea.size = Vector2(50000, 50000); sea.position = Vector2(-25000, -25000); sea.z_index = -100; add_child(sea)
	
	# Dibujar islas descubiertas
	for id in GameState.islas_db:
		var isla = GameState.islas_db[id]
		var s = Sprite2D.new(); s.texture = load("res://icon.svg")
		s.position = isla["pos"]; s.scale = Vector2(2, 2)
		# Diferenciar por color si es inicio o safe zone
		if id == "inicio": s.modulate = Color.GREEN_YELLOW
		elif id == "safe_zone": s.modulate = Color.DEEP_SKY_BLUE
		else: s.modulate = Color.WEB_GREEN
		
		if not id in GameState.discovered_islands: s.modulate.a = 0.2 # Niebla de guerra
		add_child(s)
		
		var l = Label.new(); l.text = isla["nombre"]; l.position = Vector2(-50, 60); s.add_child(l)
	
	ship_visual = Sprite2D.new(); ship_visual.texture = load("res://icon.svg")
	ship_visual.modulate = Color.GOLD; ship_visual.z_index = 10; add_child(ship_visual)
	
	route_line = Line2D.new(); route_line.default_color = Color.YELLOW; route_line.width = 10.0; add_child(route_line)
	nav_controller = NavigationController.new(); add_child(nav_controller)

func _setup_ui() -> void:
	_ui_layer = CanvasLayer.new(); add_child(_ui_layer)
	
	_label_debug = Label.new()
	_label_debug.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 20)
	_ui_layer.add_child(_label_debug)
	
	# 🚢 HUD de estado del barco (esquina superior izquierda)
	var ship_hud = Label.new()
	ship_hud.name = "ShipHUD"
	ship_hud.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 15)
	ship_hud.offset_top = 180 # Debajo de la telemetría si está activa, o ajustado
	ship_hud.modulate = Color(0.8, 1.0, 0.8)
	_ui_layer.add_child(ship_hud)
	
	_label_hint = Label.new()
	_label_hint.text = "🧭 HAZ CLIC EN CUALQUIER ISLA PARA ZARPAR"
	_label_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 50)
	_ui_layer.add_child(_label_hint)
	
	# ⚓ BOTÓN DE EXPLORACIÓN (Elegante y centrado abajo)
	_btn_land = Button.new()
	_btn_land.text = "⚓ EXPLORAR PUERTO"
	_btn_land.custom_minimum_size = Vector2(400, 80)
	_btn_land.modulate = Color.GREEN_YELLOW
	_btn_land.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 60)
	_btn_land.visible = false
	_ui_layer.add_child(_btn_land)
	_btn_land.pressed.connect(_show_arrival_menu)
	
	var vbox = VBoxContainer.new(); vbox.set_anchors_preset(Control.PRESET_TOP_RIGHT); vbox.offset_left = -300; vbox.offset_top = 20; vbox.offset_right = -20; _ui_layer.add_child(vbox)
	_label_eta = Label.new(); vbox.add_child(_label_eta)
	_btn_cancel = Button.new(); _btn_cancel.text = "❌ CANCELAR VIAJE"; _btn_cancel.visible = false; vbox.add_child(_btn_cancel)
	_btn_cancel.pressed.connect(_on_cancel_trip)
	
	# 📜 BOTÓN DE BITÁCORA (Acceso rápido en alta mar)
	var btn_hub = Button.new()
	btn_hub.text = "📜 BITÁCORA / DESTINOS"
	btn_hub.custom_minimum_size = Vector2(0, 60)
	vbox.add_child(btn_hub)
	btn_hub.pressed.connect(func(): GameState.change_state(GameState.State.HUB))
	
	# 🔴 BOTÓN DE RESET (Debug)
	var btn_reset = Button.new()
	btn_reset.text = "💀 BORRAR DATOS (RESET)"
	btn_reset.modulate = Color.RED
	vbox.add_child(btn_reset)
	btn_reset.pressed.connect(func():
		var supa = GameState.get_api()
		if supa: supa.delete_player_data()
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				var map_pos = get_global_mouse_position()
				# 1. Verificar si clicamos en una isla
				for id in GameState.discovered_islands:
					var isla_pos = GameState.islas_db[id]["pos"]
					if map_pos.distance_to(isla_pos) < 600:
						if not nav_controller.is_navigating:
							_on_island_clicked(id)
							return
				# 2. Si no es isla, activamos pan
				_is_panning = true
			else:
				_is_panning = false
	
	if event is InputEventMouseMotion and _is_panning:
		_camera.position -= event.relative / _camera.zoom.x

func _on_island_clicked(island_id: String) -> void:
	var dest = GameState.islas_db[island_id]["pos"]
	if ship_visual.position.distance_to(dest) < 100:
		print("[GPS] Ya estás en esta isla.")
		return
		
	GameState.macro_trip_origin = ship_visual.position
	GameState.macro_trip_destination = dest
	
	_start_visual_navigation(dest)
	
	# Al zarpar, reseteamos el bloqueo de menú
	GameState.set_meta("just_departed", false)

func _on_cancel_trip() -> void:
	nav_controller.is_navigating = false
	GameState.macro_trip_destination = Vector2.INF
	route_line.clear_points(); _btn_cancel.visible = false; _label_eta.text = ""; _label_hint.visible = true

func _process(_delta: float) -> void:
	# 🚢 Actualizar HUD del barco
	var ship = GameState.player_ship
	var hud = _ui_layer.get_node_or_null("ShipHUD")
	if hud:
		var hull_color = "🟢" if ship.hull_hp > 60 else ("🟡" if ship.hull_hp > 30 else "🔴")
		hud.text = "%s Casco:%d%% ⛵Velas:%d%% 💰%d D" % [hull_color, int(ship.hull_hp), int(ship.sails_hp), GameState.dobloons_onboard]

	var dist_to_nearest = 99999.0
	var nearest_id = "Ninguna"
	for id in GameState.discovered_islands:
		var d = ship_visual.position.distance_to(GameState.islas_db[id]["pos"])
		if d < dist_to_nearest: dist_to_nearest = d; nearest_id = id
	
	# ⚓ ACTUALIZAR BOTÓN DE EXPLORACIÓN E INSTRUCCIONES
	var can_land = dist_to_nearest < 300 and not nav_controller.is_navigating
	_btn_land.visible = can_land
	if can_land:
		_btn_land.text = "⚓ EXPLORAR: %s" % GameState.islas_db[nearest_id]["nombre"].to_upper()
		
	# 🧭 Actualizar instrucciones según tutorial
	if not GameState.tutorial_done:
		_label_hint.text = "🧭 EXPLORA LA ISLA PARA CONSEGUIR TU PRIMER BOTE"
		_label_hint.modulate = Color.YELLOW
	else:
		_label_hint.text = "🧭 HAZ CLIC EN CUALQUIER ISLA PARA ZARPAR"
		_label_hint.modulate = Color.WHITE
	
	# 🟢 DEBUG PRO: Telemetría en tiempo real
	_label_debug.text = "[TELEMETRÍA GPS]\n"
	_label_debug.text += "Barco: (%.1f, %.1f)\n" % [ship_visual.position.x, ship_visual.position.y]
	_label_debug.text += "Isla más cercana: %s (a %d m)\n" % [nearest_id, int(dist_to_nearest)]
	_label_debug.text += "Navegando: %s\n" % str(nav_controller.is_navigating)
	_label_debug.text += "Tutorial Completado: %s\n" % str(GameState.tutorial_done)
	_label_debug.text += "Bloqueo Zarpe: %s\n" % ("ACTIVO" if not GameState.tutorial_done else "DESACTIVADO")
	
	# 🟢 AUTO-LIMPIEZA: Solo si llegamos al DESTINO y el sistema se queda pillado
	if nav_controller.is_navigating and ship_visual.position.distance_to(GameState.macro_trip_destination) < 10:
		print("[GPS] Destino alcanzado. Limpiando estado.")
		_on_cancel_trip()
	
	if nav_controller.is_navigating:
		ship_visual.position = nav_controller.current_position
		GameState.last_macro_position = ship_visual.position
		route_line.set_point_position(0, ship_visual.position)
		_label_eta.text = "ETA: %d min" % int(ship_visual.position.distance_to(GameState.macro_trip_destination) / 500)
	
	# 🟢 La cámara sigue al barco si no estamos haciendo PAN
	if not _is_panning:
		_camera.position = _camera.position.lerp(ship_visual.position, 0.1)

func _show_arrival_menu() -> void:
	# Crear un panel temporal de arribo
	var panel = Panel.new(); panel.custom_minimum_size = Vector2(500, 400); _ui_layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	
	var vbox = VBoxContainer.new(); vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20); panel.add_child(vbox)
	
	var title = Label.new(); title.text = "⚓ ARRIBO A PUERTO"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(title)
	vbox.add_child(HSeparator.new())
	
	var btn_land = Button.new(); btn_land.text = "🏃 BAJARSE A EXPLORAR"; btn_land.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_land)
	btn_land.pressed.connect(func(): GameState.change_state(GameState.State.MICRO))
	
	var btn_dest = Button.new(); btn_dest.text = "📜 ELEGIR NUEVO DESTINO"; btn_dest.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_dest)
	btn_dest.pressed.connect(func(): GameState.change_state(GameState.State.HUB))
	
	var btn_stay = Button.new(); btn_stay.text = "⛵ QUEDARSE EN EL BOTE"; btn_stay.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_stay)
	btn_stay.pressed.connect(func(): panel.queue_free())
