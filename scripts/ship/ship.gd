extends Node
class_name Ship

signal ship_sunk # 🟢 Notificar que el barco se ha hundido

# Constantes de tipos de barco (HP base)
const HP_LANCHA = 80
const HP_PEQUENO = 140
const HP_MEDIANO = 200
const HP_GRANDE = 350

# Variables de salud (0-100%)
var hull_hp: float = 100.0
var sails_hp: float = 100.0
var structure_hp: float = 100.0
var weapons_hp: float = 100.0

var base_speed: float = 300.0 # Velocidad máxima teórica

# Aplicar desgaste por viaje
func apply_travel_wear(distance_km: float) -> void:
	# El desgaste es proporcional a la distancia (ej: 1% cada 100km)
	var wear = distance_km / 100.0
	
	hull_hp = clamp(hull_hp - (wear * 0.5), 0, 100)
	sails_hp = clamp(sails_hp - (wear * 1.5), 0, 100) # Las velas sufren más
	structure_hp = clamp(structure_hp - (wear * 0.8), 0, 100)
	weapons_hp = clamp(weapons_hp - (wear * 0.2), 0, 100)
	
	print("[Ship] Desgaste aplicado por %d km. Casco: %d%%, Velas: %d%%" % [distance_km, hull_hp, sails_hp])

# Calcular velocidad actual basada en el estado de las velas
func calculate_speed() -> float:
	var multiplier = sails_hp / 100.0
	return base_speed * multiplier

# Lógica de hundimiento
func ship_sink() -> void:
	print("[Ship] ¡EL BARCO SE HA HUNDIDO!")
	# Resetear HP a un estado crítico (10-20%)
	hull_hp = randf_range(10, 20)
	sails_hp = randf_range(10, 20)
	structure_hp = randf_range(10, 20)
	weapons_hp = randf_range(10, 20)
	
	# Penalización económica
	GameState.dobloons_onboard = 0
	print("[Ship] Se han perdido todos los doblones.")
	
	ship_sunk.emit() # 🟢 ¡AVISAR AL SISTEMA!
