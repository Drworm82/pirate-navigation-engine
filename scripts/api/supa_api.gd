extends Node

# ⚠️ REEMPLAZAR CON TUS DATOS DE SUPABASE
const SUPA_URL = "https://lpefivvdkuuvaphfxixu.supabase.co"
const SUPA_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxwZWZpdnZka3V1dmFwaGZ4aXh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ4OTY1OTYsImV4cCI6MjA5MDQ3MjU5Nn0.YOpjUyVUGZDD8fg0YzWek0L4oovZsgw15ofGfaiUPek"
const SAVE_PATH = "user://auth_token.dat"
var player_id: String = ""

signal game_loaded # 🟢 Nueva señal

func _ready() -> void:
	_load_auth_id()
	# Cargar partida al arrancar (GameState ya existe porque va antes en Autoload)
	await get_tree().process_frame # Esperar un frame para que GameState._ready() termine
	load_game()

# 🟢 ELIMINAR DATOS (Hard Reset)
func delete_player_data() -> void:
	print("[SupaAPI] Solicitando borrado de datos para: ", player_id)
	var url = SUPA_URL + "/rest/v1/player_data?id=eq." + player_id
	var headers = [
		"apikey: " + SUPA_KEY,
		"Authorization: Bearer " + SUPA_KEY
	]
	
	var http = HTTPRequest.new(); add_child(http)
	http.request(url, headers, HTTPClient.METHOD_DELETE)
	http.request_completed.connect(func(_res, code, _h, _b):
		if code == 200 or code == 204:
			print("[SupaAPI] DATOS BORRADOS CON ÉXITO. Reinicia el juego.")
		else:
			print("[SupaAPI] Error al borrar: ", code)
		http.queue_free()
	)

# Cargar o crear un ID único para el jugador
func _load_auth_id() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		player_id = file.get_as_text()
	else:
		player_id = "pirata_" + str(Time.get_unix_time_from_system()) + "_" + str(randi() % 1000)
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_string(player_id)
	print("[SupaAPI] ID de Jugador: ", player_id)

# GUARDAR DATOS
func save_game() -> void:
	if player_id == "": return
	var ship = GameState.player_ship
	
	var data = {
		"id": player_id,
		"dobloons": GameState.dobloons_onboard,
		"hull_hp": ship.hull_hp,
		"sails_hp": ship.sails_hp,
		"structure_hp": ship.structure_hp,
		"weapons_hp": ship.weapons_hp,
		"discovered": GameState.discovered_islands,
		"pos_x": GameState.last_macro_position.x,
		"pos_y": GameState.last_macro_position.y,
		"tiene_bote": GameState.tiene_bote,
		"tutorial_done": GameState.tutorial_done,
		"quest_chest_found": GameState.quest_chest_found,
		"quest_reward_claimed": GameState.quest_reward_claimed,
		"islands_looted": GameState.islands_looted,
		"updated_at": Time.get_datetime_string_from_system()
	}
	
	print("[SupaAPI] Guardando datos de: ", player_id)
	var url = SUPA_URL + "/rest/v1/player_data?id=eq." + player_id
	var headers = ["apikey: " + SUPA_KEY, "Authorization: Bearer " + SUPA_KEY, "Content-Type: application/json", "Prefer: resolution=merge-duplicates"]
	
	var http = HTTPRequest.new(); add_child(http)
	http.request(url, headers, HTTPClient.METHOD_POST, JSON.stringify(data))
	http.request_completed.connect(func(_res, _code, _h, _b): http.queue_free())

func load_game() -> void:
	if player_id == "": 
		game_loaded.emit()
		return
	print("[SupaAPI] Cargando datos para: ", player_id)
	
	var url = SUPA_URL + "/rest/v1/player_data?id=eq." + player_id + "&select=*"
	var headers = ["apikey: " + SUPA_KEY, "Authorization: Bearer " + SUPA_KEY]
	
	var http = HTTPRequest.new(); add_child(http)
	http.request(url, headers, HTTPClient.METHOD_GET)
	http.request_completed.connect(func(_res, code, _h, body):
		if code == 200:
			var json = JSON.parse_string(body.get_string_from_utf8())
			if json and json is Array and json.size() > 0:
				var d = json[0]
				GameState.dobloons_onboard = int(d.get("dobloons", 0))
				GameState.player_ship.hull_hp = float(d.get("hull_hp", 100))
				GameState.player_ship.sails_hp = float(d.get("sails_hp", 100))
				GameState.player_ship.structure_hp = float(d.get("structure_hp", 100))
				GameState.player_ship.weapons_hp = float(d.get("weapons_hp", 100))
				GameState.discovered_islands = d.get("discovered", ["inicio"])
				GameState.last_macro_position = Vector2(d.get("pos_x", 0), d.get("pos_y", 0))
				if d.has("tiene_bote"):          GameState.tiene_bote = bool(d["tiene_bote"])
				if d.has("tutorial_done"):       GameState.tutorial_done = bool(d["tutorial_done"])
				if d.has("quest_chest_found"):   GameState.quest_chest_found = bool(d["quest_chest_found"])
				if d.has("quest_reward_claimed"): GameState.quest_reward_claimed = bool(d["quest_reward_claimed"])
				if d.has("islands_looted"):      GameState.islands_looted = d["islands_looted"]
				print("[SupaAPI] Datos cargados con éxito.")
			else:
				print("[SupaAPI] No hay datos previos. Partida nueva.")
		else:
			print("[SupaAPI] Error HTTP al cargar: ", code)
		
		http.queue_free()
		game_loaded.emit() # 🟢 Emitir AQUÍ, cuando la respuesta ya llegó
	)
