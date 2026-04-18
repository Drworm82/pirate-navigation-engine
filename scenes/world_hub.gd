extends Node2D
class_name WorldHub

func _ready() -> void:
	var canvas = CanvasLayer.new(); add_child(canvas)
	
	# Contenedor Maestro de Centrado (Ocupa toda la pantalla)
	var screen_center = CenterContainer.new()
	screen_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(screen_center)
	
	# Panel Central
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(600, 550)
	screen_center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)
	
	# Botón de Salida (Arriba)
	var btn_exit = Button.new(); btn_exit.text = "⚓ VOLVER A NAVEGAR"; btn_exit.modulate = Color.SKY_BLUE
	btn_exit.pressed.connect(func(): GameState.change_state(GameState.State.MACRO))
	vbox.add_child(btn_exit)
	
	vbox.add_child(HSeparator.new())
	
	var title = Label.new(); title.text = "📜 BITÁCORA Y ESTADO DEL BARCO\n"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(title)
	
	# Grid de Stats
	var grid = GridContainer.new(); grid.columns = 2; vbox.add_child(grid)
	
	var stats = [
		{"n": "🚢 CASCO", "v": GameState.player_ship.hull_hp},
		{"n": "⛵ VELAS", "v": GameState.player_ship.sails_hp},
		{"n": "🧱 ESTRUC", "v": GameState.player_ship.structure_hp},
		{"n": "💣 ARMAS", "v": GameState.player_ship.weapons_hp}
	]
	
	for s in stats:
		var l = Label.new(); l.text = " %s: %d%% |" % [s["n"], int(s["v"])]; grid.add_child(l)
	
	vbox.add_child(HSeparator.new())
	
	# Lista de Islas Descubiertas
	var scroll = ScrollContainer.new(); scroll.custom_minimum_size = Vector2(0, 250); vbox.add_child(scroll)
	var list_vbox = VBoxContainer.new(); list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL; scroll.add_child(list_vbox)
	
	for id in GameState.islas_db:
		var data = GameState.islas_db[id]
		var dist = int(GameState.last_macro_position.distance_to(data["pos"]) / 1000)
		var btn = Button.new()
		btn.text = "%s (A %d km)" % [data["nombre"], dist]
		if not id in GameState.discovered_islands:
			btn.text = "??? (Mapa no comprado)"
			btn.disabled = true
		else:
			# 🟢 Conectar el botón para viajar a esa isla
			btn.pressed.connect(func():
				GameState.macro_trip_origin = GameState.last_macro_position
				GameState.macro_trip_destination = data["pos"]
				GameState.change_state(GameState.State.MACRO)
			)
			
		list_vbox.add_child(btn)
