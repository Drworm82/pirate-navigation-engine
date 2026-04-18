extends Node2D
class_name EncounterBasic

var combat: CombatManager
var _ui: CanvasLayer
var _log_label: Label
var _player_hp_bar: ProgressBar
var _enemy_hp_bar: ProgressBar
var _btn_attack: Button
var _btn_defend: Button
var _btn_flee: Button
var _btn_item: Button
var _timer_bar: ProgressBar
var _turn_timer: Timer
const TURN_SECONDS = 5.0

func _ready() -> void:
	if not GameState.player_ship or not GameState.current_enemy:
		push_error("[Encounter] Faltan referencias. Abortando combate.")
		GameState.change_state(GameState.State.MACRO)
		return
		
	_setup_ui()
	_start_combat()

func _start_combat() -> void:
	combat = CombatManager.new()
	add_child(combat)
	combat.message_updated.connect(_on_message)
	combat.turn_started.connect(_on_turn_started)
	combat.combat_finished.connect(_on_combat_finished)
	
	# Usar player_ship real + enemigo guardado en GameState
	combat.initiate_battle(GameState.player_ship, GameState.current_enemy)

func _setup_ui() -> void:
	# Fondo
	var bg = ColorRect.new(); bg.color = Color(0.1, 0.05, 0.1)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(bg)
	var cam = Camera2D.new(); add_child(cam); cam.make_current()

	_ui = CanvasLayer.new(); add_child(_ui)
	var vbox = VBoxContainer.new()
	vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	vbox.set_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 30)
	_ui.add_child(vbox)

	# Título
	var title = Label.new(); title.text = "⚔️  COMBATE NAVAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.modulate = Color.YELLOW; vbox.add_child(title)

	# Barras de HP
	var hp_row = HBoxContainer.new(); hp_row.alignment = BoxContainer.ALIGNMENT_CENTER; vbox.add_child(hp_row)
	
	var player_col = VBoxContainer.new(); hp_row.add_child(player_col)
	var player_label = Label.new(); player_label.text = "TU BARCO"; player_col.add_child(player_label)
	_player_hp_bar = ProgressBar.new(); _player_hp_bar.max_value = 100
	_player_hp_bar.custom_minimum_size = Vector2(250, 30); player_col.add_child(_player_hp_bar)
	
	var spacer = Control.new(); spacer.custom_minimum_size.x = 60; hp_row.add_child(spacer)
	
	var enemy_col = VBoxContainer.new(); hp_row.add_child(enemy_col)
	var enemy_label = Label.new()
	enemy_label.text = GameState.current_enemy.enemy_name if GameState.current_enemy else "ENEMIGO"
	enemy_col.add_child(enemy_label)
	_enemy_hp_bar = ProgressBar.new(); _enemy_hp_bar.max_value = 100
	_enemy_hp_bar.custom_minimum_size = Vector2(250, 30); enemy_col.add_child(_enemy_hp_bar)

	# Timer bar
	_timer_bar = ProgressBar.new(); _timer_bar.max_value = TURN_SECONDS
	_timer_bar.custom_minimum_size = Vector2(0, 15)
	_timer_bar.modulate = Color.ORANGE; vbox.add_child(_timer_bar)

	# Log de mensajes
	_log_label = Label.new(); _log_label.text = "..."
	_log_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_log_label.custom_minimum_size = Vector2(0, 80); vbox.add_child(_log_label)

	# Botones de acción
	var btn_row = HBoxContainer.new(); btn_row.alignment = BoxContainer.ALIGNMENT_CENTER; vbox.add_child(btn_row)
	_btn_attack = Button.new(); _btn_attack.text = "⚔ ATACAR";  btn_row.add_child(_btn_attack)
	_btn_defend = Button.new(); _btn_defend.text = "🛡 DEFENDER"; btn_row.add_child(_btn_defend)
	_btn_flee   = Button.new(); _btn_flee.text   = "💨 HUIR";    btn_row.add_child(_btn_flee)
	_btn_item   = Button.new(); _btn_item.text   = "🔧 REPARAR"; btn_row.add_child(_btn_item)

	_btn_attack.pressed.connect(func(): _player_action(CombatManager.Action.ATTACK))
	_btn_defend.pressed.connect(func(): _player_action(CombatManager.Action.DEFEND))
	_btn_flee.pressed.connect(  func(): _player_action(CombatManager.Action.FLEE))
	_btn_item.pressed.connect(  func(): _player_action(CombatManager.Action.ITEM))

	# Timer de turno
	_turn_timer = Timer.new(); _turn_timer.wait_time = TURN_SECONDS; _turn_timer.one_shot = true
	_turn_timer.timeout.connect(_on_turn_timeout); add_child(_turn_timer)

	_update_hp_bars()

func _player_action(action: CombatManager.Action) -> void:
	_turn_timer.stop()
	_set_buttons_disabled(true)
	combat.process_turn(action)
	_update_hp_bars()

func _on_turn_started(is_player: bool) -> void:
	_set_buttons_disabled(not is_player)
	if is_player:
		_turn_timer.start()
		_timer_bar.value = TURN_SECONDS

func _on_turn_timeout() -> void:
	_player_action(CombatManager.Action.DEFEND) # Auto-defender si se acaba el tiempo

func _on_message(msg: String) -> void:
	_log_label.text = msg
	_update_hp_bars()

func _on_combat_finished(_result: String) -> void:
	_set_buttons_disabled(true)
	_turn_timer.stop()
	await get_tree().create_timer(2.0).timeout
	GameState.current_enemy = null
	GameState.change_state(GameState.State.MACRO)

func _update_hp_bars() -> void:
	if GameState.player_ship:
		_player_hp_bar.value = GameState.player_ship.hull_hp
	if GameState.current_enemy:
		_enemy_hp_bar.value = GameState.current_enemy.hull_hp

func _set_buttons_disabled(val: bool) -> void:
	_btn_attack.disabled = val
	_btn_defend.disabled = val
	_btn_flee.disabled   = val
	_btn_item.disabled   = val

func _process(_delta: float) -> void:
	# Actualizar timer bar visualmente
	if not _turn_timer.is_stopped():
		_timer_bar.value = _turn_timer.time_left
