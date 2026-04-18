extends Node
class_name NavigationController

@export var speed_kmh: float = 50.0

var origin_position: Vector2 = Vector2.ZERO
var destination_position: Vector2 = Vector2.ZERO
var current_position: Vector2 = Vector2.ZERO

var progress: float = 0.0 
var total_distance: float = 0.0
var is_navigating: bool = false
var is_paused: bool = false

var _km_accumulator: float = 0.0 # 🟢 Acumulador de distancia para encuentros

func start_travel(origin: Vector2, destination: Vector2) -> void:
	origin_position = origin
	destination_position = destination
	current_position = origin
	progress = 0.0
	total_distance = origin_position.distance_to(destination_position)
	_km_accumulator = 0.0
	
	if total_distance > 0.0:
		is_navigating = true
		is_paused = false
	else:
		progress = 1.0
		is_navigating = false

func _process(delta: float) -> void:
	if not is_navigating or is_paused:
		return
		
	var distance_step = speed_kmh * delta
	var progress_step = distance_step / total_distance
	
	# 🟢 Lógica de Encuentro Aleatorio
	_km_accumulator += distance_step
	if _km_accumulator >= 1000.0: # Cada 1 km (1000 unidades)
		_km_accumulator = 0.0
		if randf() < 0.05: # 5% de probabilidad
			_trigger_encounter()
			return # Detener navegación por ahora
	
	progress += progress_step
	
	if progress >= 1.0:
		progress = 1.0
		current_position = destination_position
		is_navigating = false
	else:
		current_position = origin_position.lerp(destination_position, progress)

func _trigger_encounter() -> void:
	is_navigating = false
	is_paused = true
	
	# 🟢 Crear enemigo aleatorio
	var type = "lancha" if randf() < 0.7 else "mediano"
	GameState.current_enemy = EnemyShip.create_template(type)
	
	print("[Navigation] ¡ENCUENTRO! Aparece: ", GameState.current_enemy.enemy_name)
	GameState.change_state(GameState.State.ENCOUNTER)