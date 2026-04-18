extends Node2D

var _ui_layer: CanvasLayer
var _vbox: VBoxContainer

func _ready() -> void:
	_ui_layer = CanvasLayer.new(); add_child(_ui_layer)
	
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui_layer.add_child(center)
	
	var panel = Panel.new(); panel.custom_minimum_size = Vector2(600, 500); center.add_child(panel)
	_vbox = VBoxContainer.new()
	_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20)
	panel.add_child(_vbox)
	
	_refresh_ui()

func _refresh_ui() -> void:
	# Limpiar UI anterior
	for child in _vbox.get_children():
		child.queue_free()
	
	var title = Label.new(); title.text = "🏗️ ASTILLERO REAL\nSaldo: %d Doblones" % GameState.dobloons_onboard
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _vbox.add_child(title)
	
	var btn_exit = Button.new(); btn_exit.text = "❌ SALIR AL PUERTO"; btn_exit.modulate = Color.ORANGE_RED
	btn_exit.pressed.connect(func(): GameState.change_state(GameState.State.LANDING))
	_vbox.add_child(btn_exit)
	_vbox.add_child(HSeparator.new())
	
	var ship = GameState.player_ship
	_add_repair_row("Casco (Hull)", "hull_hp", 10, 20)
	_add_repair_row("Velas (Sails)", "sails_hp", 10, 5)
	_add_repair_row("Cubierta (Structure)", "structure_hp", 10, 10)
	_add_repair_row("Cañones (Weapons)", "weapons_hp", 10, 15)

func _add_repair_row(label: String, property: String, amount: int, cost: int) -> void:
	var h = HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; _vbox.add_child(h)
	var l = Label.new(); l.text = "%s: %d%%  " % [label, GameState.player_ship.get(property)]; h.add_child(l)
	
	if GameState.player_ship.get(property) >= 100:
		var ok = Label.new(); ok.text = "[ PERFECTO ]"; ok.modulate = Color.GREEN; h.add_child(ok)
	else:
		var b = Button.new(); b.text = "Reparar +%d (%d D)" % [amount, cost]; h.add_child(b)
		b.pressed.connect(func(): _on_repair(property, amount, cost))

func _on_repair(prop: String, amt: int, cost: int) -> void:
	if GameState.dobloons_onboard >= cost:
		GameState.dobloons_onboard -= cost
		var current = GameState.player_ship.get(prop)
		GameState.player_ship.set(prop, min(100, current + amt))
		print("[Repair] %s reparado. Saldo actual: %d" % [prop, GameState.dobloons_onboard])
		_refresh_ui() # 🟢 Refrescar al instante
	else:
		print("[Repair] ¡No tienes suficientes doblones!")
