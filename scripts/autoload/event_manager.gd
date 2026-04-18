extends Node
## Manager central de eventos con lógica de negocio desacoplada.

# Tipos de eventos tipados para evitar errores de strings
enum EventType { ENEMY, ISLAND, STORM }

func process_travel_event(type: EventType, controller: NavigationController = null) -> void:
	match type:
		EventType.ENEMY:
			print("[EventManager] Encuentro hostil. Interrumpiendo viaje.")
			GameState.change_state(GameState.State.ENCOUNTER)
			
		EventType.ISLAND:
			print("[EventManager] Isla detectada. Cambiando a exploración local.")
			GameState.change_state(GameState.State.MICRO)
			
		EventType.STORM:
			if controller:
				var old_speed = controller.speed_kmh
				controller.speed_kmh *= 0.5
				print("[EventManager] ¡Tormenta! Velocidad reducida: ", old_speed, " -> ", controller.speed_kmh)
