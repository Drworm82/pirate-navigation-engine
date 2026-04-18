extends Ship
class_name EnemyShip

var enemy_name: String = "Barco Pirata"

static func create_template(type: String) -> EnemyShip:
	var enemy = EnemyShip.new()
	match type:
		"lancha":
			enemy.enemy_name = "Lancha de Saqueadores"
			enemy.hull_hp = 60
			enemy.sails_hp = 100
			enemy.base_speed = 400
		"mediano":
			enemy.enemy_name = "Fragata Renegada"
			enemy.hull_hp = 150
			enemy.weapons_hp = 120
			enemy.base_speed = 250
	return enemy
