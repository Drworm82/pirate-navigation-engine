extends Node2D

var _current_environment: Node = null
var _last_transition_time: int = 0

func _ready() -> void:
	# 🟢 AUTO-DETECCIÓN DE ERROR DE CONFIGURACIÓN
	if get_tree().get_root().has_node("Main") and name != "Main":
		print("[Main] ADVERTENCIA: Se detectó un duplicado de Main. Auto-eliminando...")
		queue_free()
		return

	GameState.state_changed.connect(_on_game_state_changed)
	
	# 🟢 Esperar a que SupaAPI termine load_game() antes de mostrar nada
	print("[Main] Esperando datos de Supabase...")
	var supa = get_node_or_null("/root/SupaAPI")
	if supa: await supa.game_loaded
	
	call_deferred("_on_game_state_changed", GameState.State.MACRO)

func _on_game_state_changed(new_state: GameState.State) -> void:
	# 🟢 SEGURO DE VIDA: Evitar doble ejecución en el mismo frame
	var now = Time.get_ticks_msec()
	if now == _last_transition_time: 
		return
	_last_transition_time = now
	
	print("[Main] Transición Única a: ", new_state)
	
	# 1. Limpieza total de hijos
	for child in get_children():
		remove_child(child)
		child.queue_free()
	
	_current_environment = null
	
	# 2. Carga de nueva escena
	var script_path = ""
	match new_state:
		GameState.State.MACRO: script_path = "res://scenes/world_macro.gd"
		GameState.State.MICRO: script_path = "res://scenes/world_micro.gd"
		GameState.State.HUB: script_path = "res://scenes/world_hub.gd"
		GameState.State.LANDING: script_path = "res://scenes/world_landing.gd"
		GameState.State.SHOP: script_path = "res://scenes/world_shop.gd"
		GameState.State.REPAIR: script_path = "res://scenes/world_repair.gd"
		GameState.State.SUNK: script_path = "res://scenes/world_sunk.gd" # 🟢 Añadido
	
	if script_path != "":
		var script = load(script_path)
		if script:
			_current_environment = script.new()
			add_child(_current_environment)
		else:
			print("[Main] Error cargando: ", script_path)
