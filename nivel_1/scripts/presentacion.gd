extends Node

# Presentación visual del nivel 1: reloj, cielo, faroles, inventario y sonido.
const RUTA_OBJETOS = "res://nivel_1/assets/objetos/"
const RUTA_AUDIO = "res://nivel_1/assets/audio/"

const HORA_INICIO = 18 * 60
const HORA_FIN = 22 * 60
const DURACION_NIVEL_REAL = 300.0
# La noche llega más tarde: primero se aprovecha la tarde para recolectar,
# fabricar y practicar. El reloj sigue avanzando de 18:00 a 22:00.
const HORA_MINIMA_NOCHE = 21 * 60
const DURACION_TRANSICION_NOCHE = 48.0

const COLOR_DIURNO = Color(1.0, 0.97, 0.9)
const COLOR_NOCTURNO = Color(0.30, 0.37, 0.58)

var iconos = {}
var ranuras = {}
var efectos = {}
var variantes_audio = {}
var ambientes_audio = {}
var audio_iniciado = false
var tiempo_nivel = 0.0
var hora_actual = HORA_INICIO
var aviso_noche = false
var noche_activada = false
var fase = 0.0

var camara: Camera2D
var ambiente: CanvasModulate
var linterna: PointLight2D
var indicador: Label
var estrellas: Label
var reloj: Label
var luces_faroles: Array[PointLight2D] = []

func preparar(mapa: Node2D, interfaz: Control):
	camara = mapa.get_node("Cantuna/Camara") as Camera2D
	ambiente = CanvasModulate.new()
	mapa.add_child(ambiente)
	ambiente.color = COLOR_DIURNO

	var textura_luz = crear_textura_luz()

	linterna = PointLight2D.new()
	linterna.texture = textura_luz
	linterna.color = Color(1.0, 0.84, 0.52)
	linterna.energy = 0.9
	linterna.texture_scale = 1.25
	linterna.enabled = false
	mapa.get_node("Cantuna").add_child(linterna)

	preparar_faroles(mapa, textura_luz)

	estrellas = Label.new()
	estrellas.position = Vector2(30, 15)
	estrellas.text = "      *       .                 *            .                *                   .      *"
	estrellas.add_theme_font_size_override("font_size", 19)
	estrellas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	estrellas.modulate = Color(0.84, 0.90, 1.0, 0.0)
	interfaz.add_child(estrellas)

	indicador = Label.new()
	indicador.text = "[E]"
	indicador.size = Vector2(34, 24)
	indicador.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicador.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	indicador.add_theme_stylebox_override("normal", marco(Color("#473320"), Color("#e7bb73")))
	interfaz.add_child(indicador)
	indicador.hide()

	for nombre in ["Indicacion", "IndicacionFondo", "Mensaje", "MensajeFondo", "Materiales", "Herramientas"]:
		interfaz.get_node(nombre).hide()

	preparar_reloj(interfaz)
	preparar_inventario(interfaz)
	preparar_audio()
	actualizar_reloj()

func crear_textura_luz() -> Texture2D:
	var gradiente = Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 0.9))
	gradiente.set_color(1, Color(1, 1, 1, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = gradiente
	textura.width = 320
	textura.height = 320
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	return textura

func preparar_faroles(mapa: Node2D, textura_luz: Texture2D):
	# Los faroles se colocan como decoración en el mapa y se iluminan al anochecer.
	for farol in mapa.get_children():
		if not farol.is_in_group("faroles"):
			continue
		var luz = PointLight2D.new()
		luz.texture = textura_luz
		luz.color = Color(1.0, 0.68, 0.34)
		luz.energy = 0.62
		luz.texture_scale = 0.95
		luz.position = Vector2(0, -18)
		luz.enabled = false
		farol.add_child(luz)
		luces_faroles.append(luz)

func preparar_reloj(interfaz: Control):
	var fondo = Panel.new()
	fondo.name = "RelojFicticio"
	fondo.position = Vector2(18, 16)
	fondo.size = Vector2(164, 38)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_theme_stylebox_override("panel", marco(Color("#29251e"), Color("#d6b16c")))
	interfaz.add_child(fondo)

	reloj = Label.new()
	reloj.position = Vector2(5, 1)
	reloj.size = Vector2(154, 35)
	reloj.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reloj.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reloj.add_theme_font_size_override("font_size", 15)
	reloj.add_theme_color_override("font_color", Color("#f4dfb2"))
	reloj.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fondo.add_child(reloj)

func preparar_inventario(interfaz: Control):
	# Orden visual por filas: herramientas arriba, materiales debajo y suministros al final.
	var nombres = {
		"pico": "pico",
		"hacha": "hacha",
		"espada": "espada",
		"comida": "cofre_mejorado",
		"madera": "madera",
		"piedra": "piedras",
		"cuerda": "cuerda",
		"mochila": "mochila",
		"carga": "bloque",
		"vacio": "", "vacio2": "", "vacio3": ""
	}
	for nombre in nombres:
		iconos[nombre] = null if nombres[nombre] == "" else load(RUTA_OBJETOS + nombres[nombre] + ".png")
	iconos["comida"] = preload("res://nivel_2/assets/objetos/pan_pixel.png")
	iconos["cofre_abierto"] = load(RUTA_OBJETOS + "cofre_abierto.png")

	var rejilla = GridContainer.new()
	rejilla.columns = 4
	rejilla.position = Vector2(882, 496)
	rejilla.add_theme_constant_override("h_separation", 5)
	rejilla.add_theme_constant_override("v_separation", 4)
	interfaz.add_child(rejilla)

	for nombre in nombres:
		var ranura = Panel.new()
		ranura.custom_minimum_size = Vector2(59, 36)
		rejilla.add_child(ranura)

		var imagen = TextureRect.new()
		imagen.position = Vector2(19, 1)
		imagen.size = Vector2(21, 20)
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		imagen.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		imagen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		imagen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranura.add_child(imagen)

		var texto = Label.new()
		texto.position = Vector2(0, 21)
		texto.size = Vector2(59, 14)
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		texto.add_theme_font_size_override("font_size", 9)
		texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranura.add_child(texto)

		ranuras[nombre] = {"panel": ranura, "imagen": imagen, "texto": texto}

func actualizar_inventario(inventario, comida: int, equipada: String, carga: Texture2D, mochila_obtenida: bool = false, materiales_en_mochila: int = 0):
	var cantidades = inventario.materiales.duplicate()
	cantidades["comida"] = comida

	for nombre in ranuras:
		var ranura = ranuras[nombre]
		var presente = cantidades.get(nombre, 0) > 0 or inventario.calidades.has(nombre)
		if nombre == "mochila":
			presente = mochila_obtenida

		var icono: Texture2D = iconos[nombre] if presente else null
		if nombre == "carga":
			icono = carga
		ranura.imagen.texture = icono

		var titulo: String = "—" if str(nombre).begins_with("vacio") else nombre.to_upper()
		var detalle = "Vacío"
		if cantidades.has(nombre):
			detalle = "En la mesa: %d" % cantidades[nombre]
		if inventario.calidades.has(nombre):
			detalle = "Calidad %d %%" % inventario.calidades[nombre]
		if nombre == "carga" and carga != null:
			detalle = "En manos"
		if nombre == "comida":
			titulo = "PAN"
			detalle = "%d panes · tecla 4" % comida
		if nombre == "mochila":
			detalle = "Capacidad 3 · %d/3" % materiales_en_mochila if mochila_obtenida else "No encontrada"
		if nombre in ["pico", "hacha", "espada"] and not presente:
			titulo = "X".repeat(nombre.length())
			icono = load(RUTA_OBJETOS + nombre + "_silueta.png")
			ranura.imagen.texture = icono
		if cantidades.has(nombre) and presente:
			ranura.texto.text = "%s %d" % [titulo, cantidades[nombre]]
		elif nombre == "mochila" and mochila_obtenida:
			ranura.texto.text = "BOLSA %d/3" % materiales_en_mochila
		elif nombre == "carga" and carga != null:
			ranura.texto.text = "CARGA"
		else:
			ranura.texto.text = titulo

		ranura.panel.tooltip_text = "%s · %s" % [titulo, detalle]
		var borde = Color("#e7bb73") if nombre == equipada else Color("#6c5132")
		if inventario.calidades.has(nombre):
			borde = Progreso.calidad_color(int(inventario.calidades[nombre]))
			ranura.texto.add_theme_color_override("font_color", borde)
			if nombre == equipada:
				ranura.texto.add_theme_color_override("font_color", Color("#fff3ce"))
		var caja = marco(Color("#4a3925") if nombre == equipada else Color("#33291e"), borde)
		if nombre == equipada:
			caja.set_border_width_all(3)
		ranura.panel.add_theme_stylebox_override("panel", caja)

func actualizar_cielo(delta: float, herramientas_listas: bool) -> bool:
	# Las cuatro horas del nivel 1 avanzan de 18:00 a 22:00 en unos cinco minutos.
	tiempo_nivel = minf(DURACION_NIVEL_REAL, tiempo_nivel + delta)
	var avance = tiempo_nivel / DURACION_NIVEL_REAL
	hora_actual = mini(HORA_FIN, HORA_INICIO + int(avance * 240.0))
	Progreso.hora_ficticia = hora_actual

	# La noche no empieza hasta que Cantuña haya fabricado las tres herramientas.
	if herramientas_listas and hora_actual >= HORA_MINIMA_NOCHE:
		noche_activada = true

	if noche_activada:
		fase = move_toward(fase, 1.0, delta / DURACION_TRANSICION_NOCHE)

	ambiente.color = COLOR_DIURNO.lerp(COLOR_NOCTURNO, fase)
	estrellas.modulate.a = smoothstep(0.18, 0.78, fase)

	for luz in luces_faroles:
		luz.enabled = fase >= 0.12

	actualizar_audio_fase()
	actualizar_reloj()
	actualizar_vision(delta)

	if fase >= 0.82 and not aviso_noche:
		aviso_noche = true
		actualizar_reloj()
		return true
	return false

func actualizar_reloj():
	if reloj == null:
		return
	var horas = int(hora_actual / 60) % 24
	var minutos = int(hora_actual) % 60
	var momento = "NOCHE" if fase >= 0.45 else "TARDE"
	reloj.text = "HORA  %02d:%02d  %s" % [horas, minutos, momento]

# Si el jugador termina antes de las 21:00, el cierre del capítulo igualmente anochece.
func completar_anochecer(delta: float):
	fase = move_toward(fase, 1.0, delta / 1.5)
	ambiente.color = COLOR_DIURNO.lerp(COLOR_NOCTURNO, fase)
	estrellas.modulate.a = fase
	for luz in luces_faroles:
		luz.enabled = fase >= 0.12
	actualizar_audio_fase()
	actualizar_vision(delta)
	actualizar_reloj()

func cerrar_nivel_en_hora():
	tiempo_nivel = DURACION_NIVEL_REAL
	hora_actual = HORA_FIN
	Progreso.hora_ficticia = HORA_FIN
	actualizar_reloj()

func es_de_noche() -> bool:
	return fase >= 0.45

func alternar_linterna():
	linterna.enabled = not linterna.enabled
	sonar_evento("linterna")

# Un zoom de 1.07 reduce el campo visible solo un poco. La interfaz no cambia.
func actualizar_vision(delta: float):
	if camara == null:
		return
	var destino = 1.0 if linterna.enabled else 1.0 + 0.09 * smoothstep(0.45, 0.9, fase)
	var zoom_actual = move_toward(camara.zoom.x, destino, delta * 0.25)
	camara.zoom = Vector2.ONE * zoom_actual
	camara.position = camara.position.lerp(Vector2(144.0 / zoom_actual,0.0),minf(1.0,delta*6.0))

func indicar(objeto):
	indicador.visible = objeto != null
	if objeto != null:
		var punto: Vector2 = objeto.get_global_transform_with_canvas().origin
		var es_muneco = objeto.get_meta("tipo", "") == "muneco"
		var tipo = str(objeto.get_meta("tipo", ""))
		indicador.text = "[E] PRACTICAR" if es_muneco else "[E]"
		if tipo == "cofre_cuerda":
			indicador.text = "[E] ABRIR COFRE"
		elif tipo == "cuerda":
			indicador.text = "[E] RECOGER CUERDA"
		indicador.size = Vector2(170, 24) if tipo in ["cofre_cuerda", "cuerda"] else (Vector2(124, 24) if es_muneco else Vector2(34, 24))
		var mitad = indicador.size.x / 2.0
		indicador.position = punto + Vector2(-mitad, -90)
		indicador.visible = punto.x > 20 and punto.x < 845 and punto.y > 55

func marco(fondo: Color, borde: Color) -> StyleBoxFlat:
	var estilo = StyleBoxFlat.new()
	estilo.bg_color = fondo
	estilo.border_color = borde
	estilo.set_border_width_all(1)
	estilo.set_corner_radius_all(4)
	return estilo

func preparar_audio():
	var pack = RUTA_AUDIO + "pack/"

	registrar_variantes("flores", [
		pack + "01_interacciones/flores_recoger_01.wav",
		pack + "01_interacciones/flores_recoger_02.wav"
	])
	registrar_variantes("madera", [
		pack + "01_interacciones/madera_hacha_01.wav",
		pack + "01_interacciones/madera_hacha_02.wav"
	])
	registrar_variantes("piedra", [
		pack + "01_interacciones/piedra_pico_01.wav",
		pack + "01_interacciones/piedra_pico_02.wav"
	])
	registrar_variantes("construccion", [
		pack + "01_interacciones/construccion_martillo_01.wav",
		pack + "01_interacciones/construccion_martillo_02.wav"
	])
	registrar_variantes("pasos_hierba", [
		pack + "02_pasos/paso_hierba_01.wav",
		pack + "02_pasos/paso_hierba_02.wav"
	])
	registrar_variantes("pasos_tierra", [
		pack + "02_pasos/paso_tierra_01.wav",
		pack + "02_pasos/paso_tierra_02.wav"
	])
	registrar_variantes("pasos_piedra", [
		pack + "02_pasos/paso_piedra_01.wav",
		pack + "02_pasos/paso_piedra_02.wav"
	])

	registrar_efecto("recurso", pack + "03_eventos/recurso_obtenido.wav", -9.0)
	registrar_efecto("mision", pack + "03_eventos/mision_completada.wav", -7.0)
	registrar_efecto("lucifer", pack + "03_eventos/aparicion_lucifer.wav", -6.0)
	registrar_efecto("descansar", RUTA_AUDIO + "descansar.wav", -12.0)
	registrar_efecto("linterna", RUTA_AUDIO + "complementos/linterna.wav", -12.0)
	registrar_efecto("equipar_pico", RUTA_AUDIO + "complementos/equipar_pico.wav", -10.0)
	registrar_efecto("equipar_hacha", RUTA_AUDIO + "complementos/equipar_hacha.wav", -10.0)
	registrar_efecto("desenvainar", RUTA_AUDIO + "complementos/desenvainar.wav", -9.0)
	registrar_efecto("espada", RUTA_AUDIO + "complementos/espada.wav", -9.0)
	registrar_efecto("cofre", RUTA_AUDIO + "complementos/cofre.wav", -9.0)
	registrar_efecto("fallar", RUTA_AUDIO + "fallar.wav", -10.0)
	registrar_efecto("comer", RUTA_AUDIO + "complementos/comer.wav", -9.0)

	registrar_loop("ambiente_dia", pack + "04_ambiente/ambiente_dia_birds_viento_loop.wav")
	registrar_loop("ambiente_noche", pack + "04_ambiente/ambiente_noche_grillos_loop.wav")
	registrar_loop("viento", pack + "04_ambiente/viento_suspenso_loop.wav")
	registrar_loop("musica_dia", "res://comun/quito_atardecer.wav")
	registrar_loop("musica_noche", pack + "05_musica/pacto_medianoche_loop.wav")

func registrar_variantes(nombre: String, rutas: Array):
	var streams: Array[AudioStream] = []
	for ruta in rutas:
		var stream: AudioStream = load(ruta)
		if stream != null:
			streams.append(stream)
	if streams.is_empty():
		push_warning("No se encontraron sonidos para: " + nombre)
		return

	var reproductor = AudioStreamPlayer.new()

	reproductor.bus = "Efectos"
	reproductor.volume_db = -8.0
	add_child(reproductor)
	efectos[nombre] = reproductor
	variantes_audio[nombre] = streams

func registrar_efecto(nombre: String, ruta: String, volumen: float = -8.0):
	var stream: AudioStream = load(ruta)
	if stream == null:
		push_warning("No se pudo cargar el sonido: " + ruta)
		return
	var reproductor = AudioStreamPlayer.new()
	reproductor.bus = "Efectos"
	reproductor.stream = stream
	reproductor.volume_db = volumen
	add_child(reproductor)
	efectos[nombre] = reproductor

func registrar_loop(nombre: String, ruta: String):
	var stream: AudioStream = load(ruta)
	if stream == null:
		push_warning("No se pudo cargar el audio en bucle: " + ruta)
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = ceili(stream.get_length() * stream.mix_rate)

	var reproductor = AudioStreamPlayer.new()

	reproductor.bus = "Efectos"
	reproductor.stream = stream
	reproductor.volume_db = -80.0
	add_child(reproductor)
	reproductor.bus = "Musica" if nombre.begins_with("musica_") else "Efectos"
	ambientes_audio[nombre] = reproductor

func iniciar_audio():
	if audio_iniciado:
		return
	audio_iniciado = true
	for reproductor in ambientes_audio.values():
		reproductor.play()
	actualizar_audio_fase()

func actualizar_audio_fase():
	if not audio_iniciado:
		return
	var noche = clampf(fase, 0.0, 1.0)
	ajustar_volumen("ambiente_dia", lerpf(-24.0, -80.0, noche))
	ajustar_volumen("ambiente_noche", lerpf(-80.0, -25.0, noche))
	ajustar_volumen("viento", lerpf(-80.0, -34.0, smoothstep(0.25, 0.95, noche)))
	ajustar_volumen("musica_dia", lerpf(-20.5, -80.0, noche))
	ajustar_volumen("musica_noche", lerpf(-80.0, -22.5, noche))

func ajustar_volumen(nombre: String, volumen: float):
	if ambientes_audio.has(nombre):
		ambientes_audio[nombre].volume_db = volumen

func sonar_accion(nombre: String):
	if not efectos.has(nombre) or not variantes_audio.has(nombre):
		return
	var opciones: Array = variantes_audio[nombre]
	if opciones.is_empty():
		return
	var reproductor: AudioStreamPlayer = efectos[nombre]
	reproductor.stream = opciones[randi_range(0, opciones.size() - 1)]
	reproductor.play()

func sonar_evento(nombre: String):
	if efectos.has(nombre):
		efectos[nombre].play()

func sonar_paso(posicion: Vector2):
	var superficie = "pasos_hierba"
	if posicion.x >= 860.0 and posicion.y <= 460.0:
		superficie = "pasos_piedra"
	elif (posicion.y >= 250.0 and posicion.y <= 440.0) or (posicion.y >= 620.0 and posicion.x <= 480.0) or (posicion.y >= 560.0 and posicion.x >= 520.0 and posicion.x <= 1400.0):
		superficie = "pasos_tierra"
	sonar_accion(superficie)

func sonar(nombre: String):
	# Mantiene compatibilidad con las llamadas que ya tenía el nivel.
	match nombre:
		"musica":
			iniciar_audio()
		"recoger":
			sonar_evento("recurso")
		"golpear":
			sonar_accion("piedra")
		"forjar", "colocar":
			sonar_accion("construccion")
		"descansar":
			sonar_evento("descansar")
		_:
			sonar_evento(nombre)
