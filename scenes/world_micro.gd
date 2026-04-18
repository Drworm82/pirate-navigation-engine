extends Node2D
class_name WorldMicro

var player: PlayerMicro
var boat: Sprite2D
var npc_salitre: Sprite2D
var quest_chest: Sprite2D
var loot_chest: Sprite2D
var map_table: Sprite2D
var shore_viewpoint: Sprite2D # 🟢 Nuevo: Para avistar islas cercanas
var island_points: PackedVector2Array
var current_island_id: String = ""

# UI contextual
var _ui_layer: CanvasLayer
var _btn_interact: Button
var _label_nearby: Label
var _nearby_object: String = "" # ID del objeto cercano actual

const INTERACT_RADIUS = 120.0

func _ready() -> void:
	# 🟢 Identificar isla actual
	current_island_id = _get_current_island()
	_generate_island_terrain()
	_setup_entities()
	_setup_interact_ui()
	
	# Debug Telemetría
	print("[WorldMicro] Iniciando en: ", current_island_id)

func _setup_entities() -> void:
	# El bote SIEMPRE está en la orilla (punto 0 de la costa)
	var shore_pos = island_points[0]
	
	# Bote
	boat = Sprite2D.new(); boat.texture = load("res://icon.svg"); boat.modulate = Color.GOLD; 
	boat.position = shore_pos; add_child(boat)

	# Jugador
	player = PlayerMicro.new(); add_child(player)
	if current_island_id == "inicio":
		# En el tutorial, empiezas en el centro de la isla
		player.position = Vector2(2000, 2000)
	else:
		# En el resto, apareces junto a tu bote en la orilla
		player.position = shore_pos + Vector2(100, 100)
	
	# NPC Salitre (SOLO en Inicio)
	if current_island_id == "inicio":
		npc_salitre = Sprite2D.new(); npc_salitre.texture = load("res://icon.svg"); npc_salitre.modulate = Color.AQUA
		npc_salitre.position = island_points[8] + Vector2(150, 0); add_child(npc_salitre)
		var label = Label.new(); label.text = "Viejo Salitre"; label.position = Vector2(-50, -100); npc_salitre.add_child(label)

	# Cofre de Quest (SOLO en Inicio)
	if current_island_id == "inicio":
		quest_chest = Sprite2D.new(); quest_chest.texture = load("res://icon.svg"); quest_chest.modulate = Color.SADDLE_BROWN
		quest_chest.position = Vector2(2000, 2000) + Vector2(100, 100); add_child(quest_chest)
	
	# Mesa de Mapas (SOLO en Zona Segura)
	if current_island_id == "safe_zone":
		map_table = Sprite2D.new(); map_table.texture = load("res://icon.svg"); map_table.modulate = Color.ORANGE
		map_table.position = island_points[4] - Vector2(200, 200); add_child(map_table)
		var l_map = Label.new(); l_map.text = "Mesa de Mapas"; l_map.position = Vector2(-50, -100); map_table.add_child(l_map)
	
	# Mirador en la Orilla (SOLO en Inicio)
	if current_island_id == "inicio":
		shore_viewpoint = Sprite2D.new(); shore_viewpoint.texture = load("res://icon.svg"); shore_viewpoint.modulate = Color.CORNFLOWER_BLUE
		shore_viewpoint.position = island_points[18] + Vector2(100, 100); add_child(shore_viewpoint)
		var l_view = Label.new(); l_view.text = "Mirador (Horizonte)"; l_view.position = Vector2(-80, -100); shore_viewpoint.add_child(l_view)

func _setup_interact_ui() -> void:
	_ui_layer = CanvasLayer.new(); add_child(_ui_layer)

	_label_nearby = Label.new()
	_label_nearby.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 100)
	_ui_layer.add_child(_label_nearby)

	_btn_interact = Button.new()
	_btn_interact.text = "[ INTERACTUAR ]"
	_btn_interact.custom_minimum_size = Vector2(300, 100)
	_btn_interact.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 100)
	_btn_interact.visible = false
	_btn_interact.pressed.connect(_on_interact)
	_ui_layer.add_child(_btn_interact)

func _process(_delta: float) -> void:
	_update_proximity()

func _update_proximity() -> void:
	var dist_boat = player.position.distance_to(boat.position)
	var dist_npc = player.position.distance_to(npc_salitre.position) if is_instance_valid(npc_salitre) else 99999.0
	var dist_quest = player.position.distance_to(quest_chest.position) if is_instance_valid(quest_chest) else 99999.0
	var dist_map = player.position.distance_to(map_table.position) if is_instance_valid(map_table) else 99999.0
	var dist_view = player.position.distance_to(shore_viewpoint.position) if is_instance_valid(shore_viewpoint) else 99999.0
	
	var nearest_dist = INTERACT_RADIUS + 1.0
	_nearby_object = ""
	
	# Prioridad: Bote > NPC > Cofre > Mirador > Mapas
	if dist_boat < INTERACT_RADIUS:
		_nearby_object = "boat"; nearest_dist = dist_boat
		_label_nearby.text = "Tu Bote"
	elif dist_npc < INTERACT_RADIUS:
		_nearby_object = "salitre"; nearest_dist = dist_npc
		_label_nearby.text = "Viejo Salitre"
	elif dist_quest < INTERACT_RADIUS and not GameState.quest_chest_found:
		_nearby_object = "quest_chest"; nearest_dist = dist_quest
		_label_nearby.text = "Cofre Misterioso"
	elif dist_view < INTERACT_RADIUS:
		_nearby_object = "shore_viewpoint"; nearest_dist = dist_view
		_label_nearby.text = "Mirar al Horizonte"
	elif dist_map < INTERACT_RADIUS:
		_nearby_object = "map_table"; nearest_dist = dist_map
		_label_nearby.text = "Mesa de Mapas"
	else:
		_label_nearby.text = ""

	_btn_interact.visible = (_nearby_object != "")

func _on_interact() -> void:
	match _nearby_object:
		"salitre":
			if not GameState.quest_chest_found:
				print("Salitre: ¡Trae mi ron!")
			elif not GameState.quest_reward_claimed:
				print("Salitre: ¡Toma 50 doblones! Ve a la Zona Segura si quieres comprar mejores mapas.")
				GameState.dobloons_onboard += 50
				GameState.quest_reward_claimed = true
				GameState.tiene_bote = true
				GameState.tutorial_done = true
				GameState.save_game()
			else:
				print("Salitre: ¡Ve a la Zona Segura, muchacho!")
		
		"quest_chest":
			print("¡Has encontrado el ron!")
			GameState.quest_chest_found = true
			quest_chest.visible = false
			GameState.save_game()
			
		"boat":
			if GameState.tiene_bote:
				_show_boarding_menu()
			else:
				print("Necesitas permiso de Salitre para usar este bote.")
		
		"map_table":
			GameState.change_state(GameState.State.SHOP) # 🟢 Ahora abre la tienda directamente
		
		"shore_viewpoint":
			print("¡Has avistado islas en el horizonte!")
			GameState.descubrir_isla("cercana_1")
			GameState.descubrir_isla("cercana_2")
			GameState.descubrir_isla("cercana_3")
			GameState.descubrir_isla("safe_zone") # 🟢 Ahora también se ve la zona segura
			GameState.save_game()

func _get_current_island() -> String:
	for id in GameState.islas_db:
		if GameState.last_macro_position.distance_to(GameState.islas_db[id]["pos"]) < 300:
			return id
	return "inicio"

func _generate_island_terrain() -> void:
	# Generar puntos aleatorios para la "costa" de la isla
	island_points = []
	var center = Vector2(2000, 2000)
	var num_points = 24
	for i in range(num_points):
		var angle = (PI * 2 / num_points) * i
		var radius = 1200.0 + randf_range(-400, 400)
		var p = center + Vector2(cos(angle), sin(angle)) * radius
		island_points.append(p)
	
	# Visualización simple (Polígono verde)
	var poly = Polygon2D.new(); poly.polygon = island_points; poly.color = Color(0.2, 0.5, 0.2); add_child(poly)
	var water = ColorRect.new(); water.color = Color(0.1, 0.2, 0.5); water.size = Vector2(10000, 10000); water.position = Vector2(-3000, -3000); water.z_index = -1; add_child(water)

func _show_boarding_menu() -> void:
	# Crear un panel temporal de abordaje
	var panel = Panel.new(); panel.custom_minimum_size = Vector2(500, 400); _ui_layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	
	var vbox = VBoxContainer.new(); vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20); panel.add_child(vbox)
	
	var title = Label.new(); title.text = "⚓ MENÚ DE ABORDAJE"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(title)
	vbox.add_child(HSeparator.new())
	
	var btn_dest = Button.new(); btn_dest.text = "📜 POSIBLES DESTINOS"; btn_dest.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_dest)
	btn_dest.pressed.connect(func(): GameState.change_state(GameState.State.HUB))
	
	var btn_stay = Button.new(); btn_stay.text = "⛵ QUEDARSE EN EL BARCO (GPS)"; btn_stay.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_stay)
	btn_stay.pressed.connect(func(): GameState.change_state(GameState.State.MACRO))
	
	var btn_leave = Button.new(); btn_leave.text = "🏃 VOLVER A LA ISLA"; btn_leave.custom_minimum_size = Vector2(0, 60); vbox.add_child(btn_leave)
	btn_leave.pressed.connect(func(): panel.queue_free())
