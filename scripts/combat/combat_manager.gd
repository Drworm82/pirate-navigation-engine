extends Node
class_name CombatManager

signal combat_finished(result: String)
signal turn_started(is_player_turn: bool)
signal message_updated(msg: String)

enum Action { ATTACK, DEFEND, FLEE, ITEM }

var player: Ship
var enemy: EnemyShip
var is_player_turn: bool = true
var is_defending: bool = false
var enemy_defending: bool = false

func initiate_battle(p_ship: Ship, e_ship: EnemyShip) -> void:
	player = p_ship
	enemy = e_ship
	
	# Iniciativa por velocidad
	is_player_turn = player.calculate_speed() >= enemy.calculate_speed()
	message_updated.emit("¡Comienza el combate contra %s!" % enemy.enemy_name)
	_start_turn()

func _start_turn() -> void:
	turn_started.emit(is_player_turn)
	if not is_player_turn:
		await get_tree().create_timer(1.5).timeout
		_enemy_ai()

func process_turn(choice: Action) -> void:
	if not is_player_turn: return
	
	match choice:
		Action.ATTACK:
			_execute_attack(player, enemy, enemy_defending)
			enemy_defending = false
		Action.DEFEND:
			is_defending = true
			message_updated.emit("Te pones en guardia...")
		Action.FLEE:
			var p_speed = player.calculate_speed()
			var e_speed = enemy.calculate_speed()
			var flee_chance = p_speed / (p_speed + e_speed)
			
			if randf() < flee_chance:
				message_updated.emit("¡Has logrado escapar!")
				combat_finished.emit("flee")
				return
			else:
				message_updated.emit("¡No pudiste escapar!")
		Action.ITEM:
			player.hull_hp = clamp(player.hull_hp + 20, 0, 100)
			message_updated.emit("¡Reparaciones de emergencia! +20 Casco")
	
	_end_turn()

func _enemy_ai() -> void:
	var choice = randf()
	if choice < 0.7:
		_execute_attack(enemy, player, is_defending)
		is_defending = false
	else:
		enemy_defending = true
		message_updated.emit("%s se pone en guardia..." % enemy.enemy_name)
	
	_end_turn()

func _execute_attack(attacker: Ship, defender: Ship, defending: bool) -> void:
	# Fórmula: (atk - def * 0.5) * RNG, escalado por weapons_hp
	var base_atk = attacker.weapons_hp * 0.2
	var base_def = (defender.structure_hp * 0.1) if defending else 0.0
	
	var damage = (base_atk - (base_def * 0.5)) * randf_range(0.9, 1.1)
	damage = max(damage, 2) # Daño mínimo
	
	defender.hull_hp = clamp(defender.hull_hp - damage, 0, 100)
	
	var name = "Tu barco" if attacker == player else enemy.enemy_name
	message_updated.emit("%s dispara cañones: ¡%d de daño!" % [name, int(damage)])
	
	if defender.hull_hp <= 0:
		_handle_death(defender)

func _end_turn() -> void:
	if player.hull_hp <= 0 or enemy.hull_hp <= 0: return
	is_player_turn = !is_player_turn
	_start_turn()

func _handle_death(dead_ship: Ship) -> void:
	if dead_ship == enemy:
		var reward = randi_range(20, 50)
		GameState.dobloons_onboard += reward
		message_updated.emit("¡Victoria! Has ganado %d doblones." % reward)
		combat_finished.emit("victory")
	else:
		player.ship_sink()
		message_updated.emit("¡Tu barco se ha hundido!")
		combat_finished.emit("defeat")
