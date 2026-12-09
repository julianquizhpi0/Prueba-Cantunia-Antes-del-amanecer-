extends CanvasLayer

# La pausa es global: congela reloj, enemigos, escudo, animaciones y audio.
var menu: Control
var foco_anterior: Control
var controles_audio: Array[HSlider] = []
var etiquetas_audio: Array[Label] = []
var aviso_salida: ConfirmationDialog

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100
	menu = Control.new()
	add_child(menu)
	menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sombra = ColorRect.new()
	sombra.color = Color(0.06, 0.08, 0.06, 0.76)
	menu.add_child(sombra)
	sombra.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var centro = CenterContainer.new()
	menu.add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(430, 0)
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = Color("#30251b")
	estilo.border_color = Color("#c6a36a")
	estilo.set_border_width_all(2)
	estilo.content_margin_left = 26
	estilo.content_margin_right = 26
	estilo.content_margin_top = 24
	estilo.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", estilo)
	centro.add_child(panel)
	var columna = VBoxContainer.new()
	columna.add_theme_constant_override("separation", 12)
	panel.add_child(columna)
	var titulo = Label.new()
	titulo.text = "PARTIDA EN PAUSA"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 25)
	titulo.add_theme_color_override("font_color", Color("#f0d49c"))
	columna.add_child(titulo)
	var nota = Label.new()
	nota.text = "El tiempo y el combate están detenidos."
	nota.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	columna.add_child(nota)
	columna.add_child(HSeparator.new())
	var titulo_audio = Label.new()
	titulo_audio.text = "CONFIGURACIÓN DE AUDIO"
	titulo_audio.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo_audio.add_theme_color_override("font_color", Color("#f0d49c"))
	columna.add_child(titulo_audio)
	crear_control_audio(columna, "MÚSICA", true)
	crear_control_audio(columna, "EFECTOS Y AMBIENTE", false)
	var restablecer = Button.new()
	restablecer.text = "RESTABLECER AUDIO"
	restablecer.custom_minimum_size.y = 34
	restablecer.pressed.connect(restaurar_audio)
	columna.add_child(restablecer)
	columna.add_child(HSeparator.new())
	var seguir = Button.new()
	seguir.text = "ESC · CONTINUAR"
	seguir.custom_minimum_size.y = 46
	seguir.focus_mode = Control.FOCUS_NONE
	seguir.pressed.connect(reanudar)
	columna.add_child(seguir)
	var salir = Button.new()
	salir.text = "VOLVER AL MENÚ PRINCIPAL"
	salir.custom_minimum_size.y = 42
	salir.pressed.connect(confirmar_salida)
	columna.add_child(salir)
	menu.hide()

func crear_control_audio(padre: VBoxContainer, nombre: String, es_musica: bool) -> void:
	var etiqueta = Label.new()
	etiqueta.add_theme_font_size_override("font_size", 15)
	padre.add_child(etiqueta)
	etiquetas_audio.append(etiqueta)
	var control = HSlider.new()
	control.min_value = 0.0
	control.max_value = 100.0
	control.step = 5.0
	control.custom_minimum_size.y = 24
	padre.add_child(control)
	controles_audio.append(control)
	control.value_changed.connect(cambiar_volumen.bind(es_musica, etiqueta, nombre))
	actualizar_audio()

# Lee las preferencias actuales cada vez que se abre la pausa.
func actualizar_audio() -> void:
	var valores = [Progreso.volumen_musica, Progreso.volumen_efectos]
	var nombres = ["MÚSICA", "EFECTOS Y AMBIENTE"]
	for i in range(controles_audio.size()):
		var porcentaje = float(valores[i]) * 100.0
		controles_audio[i].set_value_no_signal(porcentaje)
		etiquetas_audio[i].text = "%s · %d%%" % [nombres[i], roundi(porcentaje)]

func cambiar_volumen(valor: float, es_musica: bool, etiqueta: Label, nombre: String) -> void:
	if es_musica:
		Progreso.volumen_musica = valor / 100.0
	else:
		Progreso.volumen_efectos = valor / 100.0
	etiqueta.text = "%s · %d%%" % [nombre, roundi(valor)]
	Progreso.aplicar_audio()
	Progreso.guardar_preferencias()

func restaurar_audio() -> void:
	Progreso.volumen_musica = 1.0
	Progreso.volumen_efectos = 1.0
	Progreso.aplicar_audio()
	Progreso.guardar_preferencias()
	actualizar_audio()

func confirmar_salida() -> void:
	if is_instance_valid(aviso_salida):
		return
	var aviso = ConfirmationDialog.new()
	aviso_salida = aviso
	aviso.title = "Volver al menú"
	aviso.dialog_text = "Perderás el progreso de la partida actual. ¿Continuar?"
	aviso.ok_button_text = "Salir"
	aviso.cancel_button_text = "Seguir jugando"
	add_child(aviso)
	aviso.confirmed.connect(volver_menu)
	aviso.confirmed.connect(aviso.queue_free)
	aviso.canceled.connect(aviso.queue_free)
	aviso.popup_centered()

func volver_menu() -> void:
	menu.hide()
	get_tree().paused = false
	Progreso.reiniciar()
	get_tree().change_scene_to_file("res://comun/menu.tscn")

func _input(event: InputEvent) -> void:
	if is_instance_valid(aviso_salida) and aviso_salida.visible:
		return
	if get_tree().get_meta("cortinilla_capitulo",false):
		return
	if get_tree().current_scene == null or get_tree().current_scene.name == "MenuPrincipal":
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if menu.visible:
			reanudar()
		else:
			foco_anterior = get_viewport().gui_get_focus_owner()
			if is_instance_valid(foco_anterior):
				foco_anterior.release_focus()
			get_tree().paused = true
			actualizar_audio()
			menu.show()

func reanudar() -> void:
	var foco = get_viewport().gui_get_focus_owner()
	if is_instance_valid(foco):
		foco.release_focus()
	menu.hide()
	get_tree().paused = false
	if is_instance_valid(foco_anterior):
		foco_anterior.grab_focus()
