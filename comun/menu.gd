extends Control

const NIVEL1 = "res://nivel_1/escenas/nivel_1.tscn"
var opciones: VBoxContainer
var detalle: Label
var volver: Button
var musica: AudioStreamPlayer
var ajustes: VBoxContainer
var selector: VBoxContainer
var registro: VBoxContainer

func _ready() -> void:
	get_tree().paused = false
	var fondo = TextureRect.new()
	fondo.texture = preload("res://comun/portada.png")
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sombra = ColorRect.new()
	sombra.color = Color(0.06,0.07,0.12,0.40)
	add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = PanelContainer.new()
	panel.position = Vector2(45,37)
	panel.size = Vector2(438,574)
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color(0.12,0.13,0.10,0.94)
	estilo.border_color = Color("#b89457")
	estilo.set_border_width_all(2)
	estilo.content_margin_left = 30
	estilo.content_margin_right = 30
	estilo.content_margin_top = 24
	estilo.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel",estilo)
	add_child(panel)
	var columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation",12)
	panel.add_child(columna)
	var nombre = Label.new()
	nombre.text = "CANTUÑA"
	nombre.set_script(preload("res://nivel_1/scripts/rotulo_pixel.gd"))
	nombre.set("escala_pixel",6)
	nombre.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	nombre.custom_minimum_size.y = 72
	nombre.add_theme_color_override("font_color",Color.TRANSPARENT)
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(nombre)
	var subtitulo = Label.new()
	subtitulo.text = "EL PACTO DE MEDIANOCHE\nUna leyenda de Quito · Ecuador"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size",19)
	columna.add_child(subtitulo)
	columna.add_child(HSeparator.new())
	opciones = VBoxContainer.new()
	opciones.add_theme_constant_override("separation",8)
	columna.add_child(opciones)
	crear_boton(opciones,"NUEVA PARTIDA",mostrar_dificultades)
	crear_boton(opciones,"CONTROLES",mostrar_controles)
	crear_boton(opciones,"CONFIGURACIÓN",mostrar_configuracion)
	crear_boton(opciones,"LA LEYENDA",mostrar_leyenda)
	crear_boton(opciones,"DESENLACES",mostrar_desenlaces)
	crear_boton(opciones,"CRÉDITOS",mostrar_creditos)
	ajustes = VBoxContainer.new()
	ajustes.add_theme_constant_override("separation", 9)
	columna.add_child(ajustes)
	ajustes.hide()
	selector = VBoxContainer.new()
	selector.add_theme_constant_override("separation", 7)
	columna.add_child(selector)
	selector.hide()
	registro = VBoxContainer.new()
	registro.add_theme_constant_override("separation", 9)
	columna.add_child(registro)
	registro.hide()
	detalle = Label.new()
	detalle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalle.add_theme_font_size_override("font_size",16)
	detalle.custom_minimum_size = Vector2(365,245)
	columna.add_child(detalle)
	detalle.hide()
	volver = crear_boton(columna,"VOLVER",mostrar_menu)
	volver.hide()
	var pie = Label.new()
	pie.text = "ESPOL · PyWeekend XIX · 2026"
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pie.add_theme_color_override("font_color",Color("#bea982"))
	columna.add_child(pie)
	musica = AudioStreamPlayer.new()
	musica.bus = "Musica"
	var pista = preload("res://nivel_1/assets/audio/pack/05_musica/pacto_medianoche_loop.wav").duplicate() as AudioStreamWAV
	pista.loop_mode = AudioStreamWAV.LOOP_FORWARD
	pista.loop_end = roundi(pista.get_length()*pista.mix_rate)
	musica.stream = pista
	musica.volume_db = -19
	add_child(musica)
	musica.play()

func crear_boton(padre: Control, texto: String, accion: Callable) -> Button:
	var b = Button.new()
	b.text = texto
	b.custom_minimum_size.y = 44
	b.add_theme_font_size_override("font_size",17)
	for estado in ["normal","hover","pressed","focus"]:
		var s = StyleBoxFlat.new()
		s.bg_color = Color("#493827") if estado in ["hover","pressed","focus"] else Color("#30281e")
		s.border_color = Color("#e4bc78") if estado != "normal" else Color("#8f7045")
		s.set_border_width_all(1)
		b.add_theme_stylebox_override(estado,s)
	b.pressed.connect(accion)
	padre.add_child(b)
	return b

func iniciar() -> void:
	Progreso.reiniciar()
	get_tree().change_scene_to_file(NIVEL1)

func mostrar_texto(texto: String) -> void:
	opciones.hide()
	detalle.text = texto
	detalle.show()
	volver.show()

func mostrar_controles() -> void:
	mostrar_texto("WASD / flechas: movimiento\nSHIFT: dash (consume energía)\nE: interactuar o atacar\nESPACIO: diálogo y fabricación\n1 / 2 / 3: pico, hacha, espada\n4: comer pan\nF: linterna · T: defensa (nivel 3)\nESC: pausa")

func mostrar_leyenda() -> void:
	mostrar_texto("LA LEYENDA DE CANTUÑA\n\nEn el Quito colonial, Cantuña recibió el encargo de construir el atrio de San Francisco. Al ver que no llegaría a tiempo, aceptó la ayuda del diablo a cambio de su alma. Antes del amanecer ocultó una piedra: al quedar la obra incompleta, el pacto no pudo cumplirse y Cantuña conservó su alma.\n\nNuestro juego reimagina esta tradición oral con dos decisiones, personajes propios y una batalla final.\nFuente: Ministerio de Turismo del Ecuador.")

func mostrar_creditos() -> void:
	mostrar_texto("DESARROLLO\n• Julian Ricardo Quizhpi Macias\n• Katheryn Giuliana Vargas Yepez\n• Steven Paul Flores Farias\n• Johstyn Hans Figueroa Valarezo\n\nInspirado en la tradición oral quiteña de Cantuña, de autor anónimo.\nGodot Engine · licencia MIT.\nDesarrollo con asistencia de IA.")

func mostrar_desenlaces() -> void:
	opciones.hide()
	ajustes.hide()
	selector.hide()
	detalle.hide()
	limpiar_panel(registro)
	registro.show()
	volver.show()
	titulo_panel(registro, "CRÓNICAS DE CANTUÑA")
	var cantidad = 0
	for id in Progreso.DESENLACES:
		if Progreso.dificultad_desenlace(id) >= 0:
			cantidad += 1
	titulo_panel(registro, "%d / 3 DESENLACES DESCUBIERTOS" % cantidad)
	var nombres = ["El ingenio de Cantuña", "La voluntad del pueblo", "El precio de la derrota"]
	var descripciones = ["Victoria aceptando el pacto", "Victoria rechazando el pacto", "Lucifer se apodera de su alma"]
	for i in range(Progreso.DESENLACES.size()):
		var dificultad_final = Progreso.dificultad_desenlace(Progreso.DESENLACES[i])
		var desbloqueado = dificultad_final >= 0
		var tarjeta = PanelContainer.new()
		var estilo = StyleBoxFlat.new()
		estilo.bg_color = Color("#3b3022") if desbloqueado else Color("#272a24")
		estilo.border_color = Color("#b89457") if desbloqueado else Color("#56574c")
		estilo.set_border_width_all(1)
		estilo.content_margin_left = 12
		estilo.content_margin_right = 12
		estilo.content_margin_top = 6
		estilo.content_margin_bottom = 6
		tarjeta.add_theme_stylebox_override("panel", estilo)
		registro.add_child(tarjeta)
		var contenido = VBoxContainer.new()
		tarjeta.add_child(contenido)
		var titulo = Label.new()
		titulo.text = nombres[i] if desbloqueado else "DESENLACE %d · BLOQUEADO" % (i + 1)
		titulo.add_theme_font_size_override("font_size", 16)
		titulo.add_theme_color_override("font_color", Color("#f0d49c") if desbloqueado else Color("#9b9d90"))
		contenido.add_child(titulo)
		var nota = Label.new()
		nota.text = descripciones[i] if desbloqueado else "Aún por descubrir"
		nota.add_theme_font_size_override("font_size", 13)
		contenido.add_child(nota)
		if desbloqueado:
			var logro = Label.new()
			logro.text = "Mayor dificultad: " + Progreso.NOMBRES_DIFICULTAD[dificultad_final]
			logro.add_theme_font_size_override("font_size", 13)
			logro.add_theme_color_override("font_color", Color("#a8c991"))
			contenido.add_child(logro)
	var pie_registro = Label.new()
	pie_registro.text = "Tus desenlaces se guardan entre partidas."
	pie_registro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pie_registro.add_theme_font_size_override("font_size", 13)
	registro.add_child(pie_registro)

func limpiar_panel(p: VBoxContainer) -> void:
	for hijo in p.get_children():
		p.remove_child(hijo)
		hijo.queue_free()

func titulo_panel(p: VBoxContainer, texto: String) -> void:
	var l = Label.new()
	l.text = texto
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", Color("#f0d49c"))
	p.add_child(l)

func mostrar_dificultades() -> void:
	opciones.hide()
	ajustes.hide()
	detalle.hide()
	limpiar_panel(selector)
	selector.show()
	volver.show()
	titulo_panel(selector, "ELIGE TU DIFICULTAD")
	var descripciones = ["FÁCIL · Explora la leyenda", "MEDIO · Desafío equilibrado", "DIFÍCIL · Mayor exigencia", "DEMON MODE · Máximo desafío"]
	for i in range(4):
		var b = crear_boton(selector, descripciones[i], elegir_dificultad.bind(i))
		b.custom_minimum_size.y = 42
		b.add_theme_font_size_override("font_size", 15)

func elegir_dificultad(indice: int) -> void:
	Progreso.dificultad = indice
	Progreso.guardar_preferencias()
	iniciar()

func mostrar_configuracion() -> void:
	opciones.hide()
	selector.hide()
	detalle.hide()
	limpiar_panel(ajustes)
	ajustes.show()
	volver.show()
	titulo_panel(ajustes, "CONFIGURACIÓN DE AUDIO")
	crear_control_audio("MÚSICA", true)
	crear_control_audio("EFECTOS Y AMBIENTE", false)
	var nota = Label.new()
	nota.text = "F11 · Pantalla completa (escritorio)"
	nota.add_theme_font_size_override("font_size", 13)
	ajustes.add_child(nota)
	crear_boton(ajustes, "RESTABLECER AUDIO", restaurar_audio)

func crear_control_audio(nombre: String, es_musica: bool) -> void:
	var l = Label.new()
	var valor = Progreso.volumen_musica if es_musica else Progreso.volumen_efectos
	l.text = "%s · %d%%" % [nombre, roundi(valor*100.0)]
	ajustes.add_child(l)
	var control = HSlider.new()
	control.min_value = 0.0
	control.max_value = 100.0
	control.step = 5.0
	control.value = valor*100.0
	control.custom_minimum_size.y = 24
	ajustes.add_child(control)
	control.value_changed.connect(cambiar_volumen.bind(es_musica, l, nombre))

func cambiar_volumen(valor: float, es_musica: bool, l: Label, nombre: String) -> void:
	if es_musica:
		Progreso.volumen_musica = valor/100.0
	else:
		Progreso.volumen_efectos = valor/100.0
	l.text = "%s · %d%%" % [nombre, roundi(valor)]
	Progreso.aplicar_audio()
	Progreso.guardar_preferencias()

func restaurar_audio() -> void:
	Progreso.volumen_musica = 1.0
	Progreso.volumen_efectos = 1.0
	Progreso.aplicar_audio()
	Progreso.guardar_preferencias()
	mostrar_configuracion()

func mostrar_menu() -> void:
	registro.hide()
	detalle.hide()
	ajustes.hide()
	selector.hide()
	volver.hide()
	opciones.show()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11 and not OS.has_feature("web"):
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif event.keycode == KEY_ESCAPE and (detalle.visible or ajustes.visible or selector.visible or registro.visible):
			mostrar_menu()
