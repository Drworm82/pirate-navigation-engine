extends Node2D
class_name WorldShop

func _ready() -> void:
	var canvas = CanvasLayer.new(); add_child(canvas)
	
	# Contenedor de Centrado
	var center = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(center)
	
	var panel = Panel.new(); panel.custom_minimum_size = Vector2(600, 450); center.add_child(panel)
	var vbox = VBoxContainer.new(); vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 20); panel.add_child(vbox)
	
	var title = Label.new(); title.text = "💰 MERCADO DE CARTOGRAFÍA"; title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(title)
	
	var saldo = Label.new(); saldo.text = "Saldo: %d Doblones" % GameState.dobloons_onboard; saldo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; vbox.add_child(saldo)
	vbox.add_child(HSeparator.new())

	var items = {
		"cercana_1": {"n": "Mapa: Arrecife de Coral", "p": 50},
		"cercana_2": {"n": "Mapa: Isla de los Loros", "p": 75},
		"cercana_3": {"n": "Mapa: Cayo Calavera", "p": 150},
		"lejana_1": {"n": "Mapa: Isla Volcánica", "p": 500}
	}

	for id in items:
		var data = items[id]
		var hbox = HBoxContainer.new(); vbox.add_child(hbox)
		var l = Label.new(); l.text = "%s (%d D) " % [data["n"], data["p"]]; hbox.add_child(l)
		
		if id in GameState.discovered_islands:
			var bought = Label.new(); bought.text = "[ COMPRADO ]"; bought.modulate = Color.GREEN; hbox.add_child(bought)
		else:
			var btn = Button.new(); btn.text = "Comprar"; hbox.add_child(btn)
			btn.disabled = GameState.dobloons_onboard < data["p"]
			btn.pressed.connect(func():
				if GameState.comprar_mapa(id, data["p"]):
					GameState.change_state(GameState.State.SHOP) # Recargar
			)

	vbox.add_child(HSeparator.new())
	var btn_back = Button.new(); btn_back.text = "Volver al Puerto"; btn_back.pressed.connect(func(): GameState.change_state(GameState.State.LANDING)); vbox.add_child(btn_back)
