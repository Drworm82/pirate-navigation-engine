extends Node

signal state_changed(new_state: State)

enum State { MACRO, MICRO, HUB, ENCOUNTER, LANDING, SHOP, REPAIR, SUNK }

var current_state: State = State.MACRO

var islas_db = {
	"inicio": {"pos": Vector2(0,0), "nombre": "Isla del Despertar"},
	"safe_zone": {"pos": Vector2(500, 500), "nombre": "Bahía Segura"},
	"cercana_1": {"pos": Vector2(-800, 200), "nombre": "Arrecife de Coral"},
	"cercana_2": {"pos": Vector2(300, -900), "nombre": "Isla de los Loros"},
	"cercana_3": {"pos": Vector2(-1200, -1200), "nombre": "Cayo Calavera"},
	"lejana_1": {"pos": Vector2(2500, 1500), "nombre": "Isla Volcánica"},
	"lejana_2": {"pos": Vector2(-2000, 2500), "nombre": "Atolón Prohibido"}
}

var discovered_islands: Array = ["inicio"]
var dobloons_onboard: int = 0
var tutorial_done: bool = false
var tiene_bote: bool = false # 🟢 Usada por WorldMicro para el tutorial
var quest_chest_found: bool = false
var quest_reward_claimed: bool = false
var islands_looted: Dictionary = {}
var player_ship: Ship = Ship.new()
var current_enemy: EnemyShip = null
var last_macro_position: Vector2 = Vector2.ZERO
var macro_trip_destination: Vector2 = Vector2.INF # 🟢 Corregido: INF en lugar de ZERO
var macro_trip_origin: Vector2 = Vector2.ZERO
var macro_events_executed: Dictionary = {}

func _ready() -> void:
	# 🟢 Conectar señal de hundimiento del barco
	player_ship.ship_sunk.connect(_on_ship_sunk)

# 🟢 Función auxiliar para obtener la API de forma segura
func get_api() -> Node:
	return get_node_or_null("/root/SupaAPI")
	
func change_state(new_state: State) -> void:
	if current_state == new_state and new_state != State.LANDING: 
		return
		
	current_state = new_state
	state_changed.emit(current_state)
	print("[GameState] Estado cambiado a: ", new_state)
	
	# 🟢 Guardado automático en la nube usando el nodo raíz
	var supa = get_api()
	if supa: supa.save_game()

func descubrir_isla(id: String) -> void:
	if not id in discovered_islands:
		discovered_islands.append(id)
		print("[GameState] Isla descubierta: ", id)
		var supa = get_api()
		if supa: supa.save_game()

func _on_ship_sunk() -> void:
	print("[GameState] Barco hundido. Transicionando a pantalla de derrota.")
	change_state(State.SUNK)

func comprar_mapa(id: String, costo: int) -> bool:
	if dobloons_onboard >= costo and not id in discovered_islands:
		dobloons_onboard -= costo
		descubrir_isla(id)
		return true
	return false

func save_game() -> void:
	var api = get_api()
	if api:
		api.save_game()
	else:
		print("[GameState] Error: API no encontrada.")
