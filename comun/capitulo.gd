extends CanvasLayer

# La cortinilla detiene el reloj y no consume tiempo de juego.
static func mostrar(padre: Node, numero: int, titulo: String, hora: String) -> void:
	var capa = CanvasLayer.new()
	capa.layer = 80
	capa.process_mode = Node.PROCESS_MODE_ALWAYS
	padre.add_child(capa)
	var fondo = ColorRect.new()
	fondo.color = Color("#20241e")
	capa.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var columna = VBoxContainer.new()
	columna.position = Vector2(120,210)
	columna.size = Vector2(912,225)
	columna.add_theme_constant_override("separation",18)
	fondo.add_child(columna)
	for datos in [["CAPÍTULO %s" % ["I","II","III"][numero-1],24],[titulo,42],[hora+" · QUITO, ECUADOR",20]]:
		var texto = Label.new()
		texto.text = datos[0]
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto.add_theme_font_size_override("font_size",datos[1])
		texto.add_theme_color_override("font_color",Color("#f0d49c"))
		columna.add_child(texto)
	padre.get_tree().set_meta("cortinilla_capitulo",true)
	padre.get_tree().paused = true
	var t = capa.create_tween()
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_interval(1.65)
	t.tween_property(fondo,"modulate:a",0.0,0.55)
	t.tween_callback(func():
		if is_instance_valid(padre):
			padre.get_tree().set_meta("cortinilla_capitulo",false)
			padre.get_tree().paused = false
		capa.queue_free())

static func destello(padre: Node) -> void:
	var capa = CanvasLayer.new()
	capa.layer = 75
	padre.add_child(capa)
	var fondo = ColorRect.new()
	fondo.color = Color(1.0,0.94,0.82,1.0)
	fondo.modulate.a = 0.0
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var entrada = capa.create_tween()
	entrada.tween_property(fondo,"modulate:a",1.0,0.18).set_trans(Tween.TRANS_SINE)
	await entrada.finished
	var t = capa.create_tween()
	t.tween_interval(0.28)
	t.tween_property(fondo,"modulate:a",0.0,1.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(capa.queue_free)
