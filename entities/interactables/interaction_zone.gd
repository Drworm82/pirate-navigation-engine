extends Area2D
class_name InteractionZone

var _player_in_zone: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is PlayerMicro:
		_player_in_zone = true
		print("[InteractionZone] Listo para interactuar. (Presiona Espacio / Enter)")

func _on_body_exited(body: Node2D) -> void:
	if body is PlayerMicro:
		_player_in_zone = false
		print("[InteractionZone] Zona interactiva abandonada.")

func _unhandled_input(event: InputEvent) -> void:
	if _player_in_zone and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_execute_transition()

## Únicamente despacha el evento a la FSM Global. No controla escenas.
func _execute_transition() -> void:
	print("\n[InteractionZone] Disparando evento de transición a MACRO...")
	# Llamada al Autoload (única fuente de verdad)
	GameState.change_state(GameState.State.MACRO)
