extends Node2D

# NIVEL 2: EL PRECIO DEL PACTO
# Script de prototipo jugable. Los nombres y las funciones se mantienen sencillos
# para que el equipo pueda leerlos y modificarlos en Fundamentos de Programacion.

const HORA_INICIO: int = 22 * 60
const HORA_APARICION_LUCIFER: int = 22 * 60 + 35
const Orientacion = preload("res://comun/orientacion.gd")
const Capitulo = preload("res://comun/capitulo.gd")
var orientacion = Orientacion.new()
const AmbientePueblo = preload("res://comun/ambiente_pueblo.gd")
const CombateVisual = preload("res://comun/combate_visual.gd")
var ambiente_pueblo = AmbientePueblo.new()
const Pueblo = preload("res://nivel_1/scripts/pueblo.gd")
var preguntas_vistas: Dictionary = {}
var botones_preguntas: Dictionary = {}
const AtrioVisual = preload("res://nivel_1/scripts/atrio_visual.gd")
const HORA_FIN: int = 26 * 60 # 02:00 del dia siguiente
const DURACION_REAL: float = 210.0 # Tres minutos y medio para representar cuatro horas ficticias.

const RUTA_OBJETOS: String = "res://nivel_1/assets/objetos/"
const RUTA_PERSONAJES: String = "res://nivel_1/assets/personajes/"
const RUTA_AUDIO: String = "res://nivel_1/assets/audio/pack/"
const RUTA_NUEVOS: String = "res://nivel_2/assets/objetos/"

const COLOR_NOCHE: Color = Color(0.34, 0.39, 0.56, 1.0)
const COLOR_NOCHE_PROFUNDA: Color = Color(0.22, 0.27, 0.42, 1.0)

@onready var mapa: Node2D = $Mapa
@onready var jugador = $Mapa/Cantuna

var interfaz: Control
var panel_lateral: Panel
var etiqueta_hora: Label
var etiqueta_objetivos: RichTextLabel
var titulo_misiones: Label
var tiempo_ordenes: float = 30.0
var indice_parada: int = 0
const EXPLORADOR_FIJO: int = 4
const RADIO_ENTREGA_PAN: float = 75.0
const HAMBRE_EXPLORADOR: float = 12.0
var ranuras_inventario: Dictionary = {}
var firma_inventario: String = ""
var tiempo_paso: float = 0.0
var estado_alerta: int = 0
# Administración de los trabajadores, vigilancia y oleadas.
var panel_orden: Panel
var titulo_orden: Label
var detalle_orden: Label
var botones_orden: Array[Button] = []
var trabajador_elegido: int = -1
var panel_preguntas: Panel
var troncos_nuevos: Array[Node2D] = []
var troncos_retirados: int = 0
var tronco_inicial_retirado: bool = false
var tronco_inicial: Node2D
var devolucion_pendiente: bool = false
var punto_devolucion: Node2D
var tiempo_campana: float = 0.0
var tiempo_oleada: float = 4.0
var plagas_creadas: int = 0
var maldicion_activa: bool = false
var sonido_aparicion: AudioStreamPlayer
var tiempo_contacto: float = 0.0
var provisiones_enviadas: int = 0
var proteccion_pueblo: float = 100.0
var zona_en_riesgo: String = ""
var tiempo_drenaje_vida: float = 0.0
var aviso_sin_energia: bool = false
var roca_bloqueo: Node2D
var barra_experiencia: ProgressBar
var alerta_vida = preload("res://nivel_1/scripts/alerta_vida.gd").new()
var experiencia_nivel = 0.0
var etiqueta_alerta_estado: Label
const MAX_PLAGAS: int = 8
const META_PLAGAS: int = 8
const MAX_PLAGAS_CREADAS: int = 32
const META_BLOQUES: int = 3
const VELOCIDAD_OBRA: float = 0.175
const MAX_EXPEDICIONES: int = 2
var provisiones_recogidas: int = 0
var tiempo_sonido_obra: float = 0.0
var tiempo_sonido_diablillo: float = 0.0
var reproductor_obra: AudioStreamPlayer
var reproductor_pasos: AudioStreamPlayer
var reproductor_campana: AudioStreamPlayer
var reproductor_ataque: AudioStreamPlayer
const RUTA_EFECTOS: String = "res://nivel_1/assets/audio/complementos/"
var etiqueta_herramienta: Label
var etiqueta_comida: Label
var barra_vida: ProgressBar
var barra_energia: ProgressBar
var barra_construccion: ProgressBar
var barra_sospecha: ProgressBar
var relleno_sospecha: StyleBoxFlat
var etiqueta_sospecha: Label
var indicador: Panel
var indicador_texto: Label
var mensaje_fondo: Panel
var mensaje_texto: Label
var burbuja: Panel
var burbuja_nombre: Label
var burbuja_texto: Label
var boton_continuar_dialogo: Button
var panel_eleccion: Panel
var boton_aceptar: Button
var boton_rechazar: Button
var panel_final: Panel
var etiqueta_final: Label
var boton_volver: Button
var detalle_final: Label
var nivel2_ganado: bool = false

var ambiente: CanvasModulate
var luz_linterna: PointLight2D
var luz_lucifer: PointLight2D
var textura_luz: Texture2D
var reproductor_ambiente: AudioStreamPlayer
var reproductor_musica: AudioStreamPlayer
var reproductor_efectos: AudioStreamPlayer

var interactuables: Array[Node2D] = []
var objetivo_actual: Node2D = null
var lucifer: Node2D
var guardia: Node2D
var guardia_posicion_original: Vector2 = Vector2(980, 650)
var diablillos: Array[Dictionary] = []
var plagas: Array[Node2D] = []
var provisiones: Array[Node2D] = []
var piedras_recuperadas: Array[Node2D] = []
var rocas_trabajo: Array[Sprite2D] = []
var piedra_inicial: Node2D
var piedra_marcada: Node2D
var campana: Node2D
var escondite: Node2D

var hora_actual: int = HORA_INICIO
var tiempo_transcurrido: float = 0.0
var tiempo_mensaje: float = 0.0
var tiempo_golpe: float = 0.0
var tiempo_temblor: float = 0.0
var tiempo_distraccion: float = 0.0
var tiempo_evento_medianoche: float = 0.0
var aviso_hora_fin: bool = false
var fase_noche: float = 0.0
var energia: float = 100.0
var construccion: float = 30.0
var sospecha: float = 0.0
var comida: int = 0
var golpes_piedra: int = 0
var herramienta_actual: String = "ninguna"
var cargando_piedra: bool = false
var cargando_piedra_marcada: bool = false
var cargando_bloque_rechazado: bool = false
var cargando_bloque_extra: bool = false
var bloque_extra: Node2D
var piedra_inicial_entregada: bool = false
var lucifer_aparecio: bool = false
var pacto_decidido: bool = false
var pacto_aceptado: bool = false
var hablo_con_rosa: bool = false
var conversacion_escuchada: bool = false
var diablillos_alimentados: Array[int] = []
var piedra_escondida: bool = false
var campana_tocada: bool = false
var plagas_ahuyentadas: int = 0
var bloques_entregados: int = 0
var modal: bool = false
var dialogo_activo: bool = false
var dialogos: Array = []
var indice_dialogo: int = 0
var accion_despues_dialogo: String = ""
var actor_dialogo_actual: Node2D
var audio_desbloqueado: bool = false
var nivel_terminado: bool = false
var adelantando_reloj: bool = false
var tiempo_adelanto: float = 0.0
var hora_antes_adelanto: int = HORA_INICIO
var tiempo_animacion: float = 0.0
var pista_timer: float = 7.0
var camara: Camera2D
var camara_offset_original: Vector2 = Vector2(144, 0)

func _ready() -> void:
	add_child(alerta_vida)
	get_tree().paused = false
	set_process(true)
	set_physics_process(true)
	preparar_datos_de_prueba_si_hace_falta()
	Progreso.cofres_abiertos.clear()
	Progreso.experiencia = 0
	preparar_mapa()
	preparar_iluminacion()
	mapa.add_child(ambiente_pueblo)
	ambiente_pueblo.preparar(mapa,jugador)
	preparar_audio()
	crear_interfaz()
	alerta_vida.crear_estrellas(panel_lateral,Vector2(224,124),2)
	crear_objetos_del_nivel()
	crear_piedra_inicial()
	tronco_inicial = crear_tronco("TroncoInicial", Vector2(800, 555), false)
	crear_lucifer()
	crear_diablillos()
	crear_rocas_trabajo()
	orientacion.preparar(self)
	Capitulo.mostrar(self,2,"EL PRECIO DEL PACTO","22:00")
	actualizar_interfaz()
	mostrar_mensaje("NIVEL 2: La noche cubre Quito. El atrio está al %d%%." % int(construccion))
	mostrar_dialogos([
		{"nombre": "CANTUÑA", "texto": "Ya son las diez. Mi linterna está encendida. Pulsa F para apagarla o volver a encenderla.", "actor": "cantuna"},
		{"nombre": "CANTUÑA", "texto": "Retira el tronco con el HACHA (2). Recoge pan y usa el PICO (1) para llevar otra piedra al atrio.", "actor": "cantuna"}
	], "")

func preparar_datos_de_prueba_si_hace_falta() -> void:
	# Si se abre la escena directamente con F6, se prepara una partida de prueba.
	# Al llegar desde el nivel 1, se conservan los datos reales de Progreso.
	if Progreso.herramientas.is_empty() or Progreso.nivel2_completado:
		Progreso.herramientas = ["pico", "hacha", "espada"]
		Progreso.calidades = {"pico": 100, "hacha": 100, "espada": 100}
		Progreso.materiales = {"madera": 0, "piedra": 0, "cuerda": 0}
		Progreso.herramienta_equipada = "ninguna"
		Progreso.vida = 100
		Progreso.energia = 85
		Progreso.experiencia = 0
		Progreso.construccion = 30
		Progreso.comida = 2
		Progreso.mochila_obtenida = true
		Progreso.hora_ficticia = HORA_INICIO
		Progreso.pacto_aceptado = false
		Progreso.sospecha = 0.0
		Progreso.piedra_escondida = false
		Progreso.diablillos_alimentados = 0
	Progreso.conversacion_escuchada = false
	
	hora_actual = maxi(Progreso.hora_ficticia, HORA_INICIO)
	if hora_actual >= HORA_FIN:
		hora_actual = HORA_INICIO
	Progreso.hora_ficticia = hora_actual
	construccion = clampf(float(Progreso.construccion), 30.0, 85.0)
	energia = clampf(float(Progreso.energia), 0.0, 100.0)
	herramienta_actual = Progreso.herramienta_equipada if Progreso.herramientas.has(Progreso.herramienta_equipada) else "ninguna"
	comida = int(Progreso.comida)
	pacto_aceptado = false
	piedra_escondida = false
	sospecha = 0.0

func preparar_mapa() -> void:
	jugador.position = Vector2(650, 535)
	jugador.velocity = Vector2.ZERO
	jugador.bloqueado = false
	jugador.set_physics_process(true)
	jugador.fila = 0
	jugador.tiempo_animacion = 0.0
	var sprite_jugador = jugador.get_node_or_null("Sprite2D") as Sprite2D
	if sprite_jugador != null:
		sprite_jugador.frame = 0
	jugador.cargando = false
	camara = jugador.get_node_or_null("Camara") as Camera2D
	if camara != null:
		camara_offset_original = camara.offset

	# Se ocultan los objetos exclusivos del nivel 1, pero se conserva el pueblo.
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if nodo == mapa.get_node_or_null("Rosa") or nodo == mapa.get_node_or_null("Atrio"):
			nodo.remove_from_group("interactuable")
		else:
			nodo.remove_from_group("interactuable")
			var objeto_visual = nodo as CanvasItem
			if objeto_visual != null:
				objeto_visual.hide()
			# Un objeto oculto no debe conservar una colisión invisible.
			var colision = nodo.get_node_or_null("Obstaculo/CollisionShape2D") as CollisionShape2D
			if colision != null:
				colision.set_deferred("disabled", true)

	mapa.get_node("Sombra").hide()
	for nombre in ["BloqueColocado", "BloqueColocado2", "BloqueColocado3"]:
		var bloque = mapa.get_node_or_null(nombre) as CanvasItem
		if bloque != null:
			bloque.visible = construccion >= 30.0

	var atrio = mapa.get_node("Atrio") as Node2D
	atrio.add_to_group("nivel2_interactuable")
	atrio.set_meta("tipo_nivel2", "atrio")
	interactuables.append(atrio)
	atrio.get_node("Construccion").value = roundi(construccion)
	atrio.get_node("ProgresoTexto").text = "OBRA: %d%%" % roundi(construccion)

	var rosa = mapa.get_node("Rosa") as Node2D
	rosa.add_to_group("nivel2_interactuable")
	rosa.set_meta("tipo_nivel2", "rosa")
	interactuables.append(rosa)
	rosa.get_node("Rotulo").text = "DOÑA ROSA"
	
	# El taller y los cofres siguen en el pueblo, también si ya fueron abiertos.
	mapa.get_node("Mesa").show()
	mapa.get_node("Mesa/Obstaculo/CollisionShape2D").set_deferred("disabled", false)
	for cofre in Pueblo.restaurar_cofres(mapa):
		cofre.set_meta("tipo_nivel2", "cofre")
		interactuables.append(cofre)
	for vecino in Pueblo.crear(mapa):
		vecino.set_meta("tipo_nivel2", "vecino")
		interactuables.append(vecino)
	# El mercado, la iglesia, los árboles y los seis faroles permanecen visibles.

func preparar_iluminacion() -> void:
	ambiente = CanvasModulate.new()
	ambiente.color = COLOR_NOCHE
	mapa.add_child(ambiente)
	textura_luz = crear_textura_luz()

	for farol in mapa.get_children():
		if farol.is_in_group("faroles"):
			var luz = PointLight2D.new()
			luz.texture = textura_luz
			luz.color = Color(1.0, 0.69, 0.36)
			luz.energy = 0.8
			luz.texture_scale = 0.85
			luz.position = Vector2(0, -18)
			farol.add_child(luz)

	luz_linterna = PointLight2D.new()
	luz_linterna.texture = textura_luz
	luz_linterna.color = Color(1.0, 0.84, 0.58)
	luz_linterna.energy = 1.05
	luz_linterna.texture_scale = 1.0
	luz_linterna.enabled = true
	jugador.add_child(luz_linterna)

func crear_textura_luz() -> Texture2D:
	var gradiente = Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 0.9))
	gradiente.set_color(1, Color(1, 1, 1, 0))
	var textura = GradientTexture2D.new()
	textura.gradient = gradiente
	textura.width = 256
	textura.height = 256
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(1.0, 0.5)
	return textura

func preparar_audio() -> void:
	reproductor_ambiente = AudioStreamPlayer.new()
	reproductor_ambiente.bus = "Efectos"
	reproductor_ambiente.volume_db = -24.0
	add_child(reproductor_ambiente)
	reproductor_musica = AudioStreamPlayer.new()
	reproductor_musica.bus = "Musica"
	reproductor_musica.volume_db = -12.0
	add_child(reproductor_musica)
	reproductor_efectos = AudioStreamPlayer.new()
	reproductor_efectos.bus = "Efectos"
	reproductor_efectos.volume_db = -8.0
	add_child(reproductor_efectos)
	reproductor_pasos = AudioStreamPlayer.new()
	reproductor_pasos.bus = "Efectos"
	reproductor_pasos.volume_db = -16.0
	add_child(reproductor_pasos)
	reproductor_obra = AudioStreamPlayer.new()
	reproductor_obra.bus = "Efectos"
	reproductor_obra.volume_db = -22.0
	add_child(reproductor_obra)
	reproductor_campana = AudioStreamPlayer.new()
	reproductor_campana.bus = "Efectos"
	reproductor_campana.stream = load(RUTA_EFECTOS + "campana.wav")
	reproductor_campana.volume_db = -5.0
	add_child(reproductor_campana)
	reproductor_ataque = AudioStreamPlayer.new()
	reproductor_ataque.bus = "Efectos"
	reproductor_ataque.stream = load(RUTA_EFECTOS + "ataque_diablillo.wav")
	reproductor_ataque.volume_db = -8.0
	add_child(reproductor_ataque)

func iniciar_audio() -> void:
	if audio_desbloqueado:
		return
	audio_desbloqueado = true
	reproducir_loop(reproductor_ambiente, RUTA_AUDIO + "04_ambiente/ambiente_noche_grillos_loop.wav", -24.0)
	reproducir_loop(reproductor_musica, RUTA_AUDIO + "05_musica/pacto_medianoche_loop.wav", -12.0)

func reproducir_loop(reproductor: AudioStreamPlayer, ruta: String, volumen: float) -> void:
	var audio = load(ruta) as AudioStreamWAV
	if audio == null:
		return
	audio.loop_mode = AudioStreamWAV.LOOP_FORWARD
	audio.loop_begin = 0
	audio.loop_end = ceili(audio.get_length() * audio.mix_rate)
	reproductor.stream = audio
	reproductor.volume_db = volumen
	reproductor.play()

func sonar(ruta: String, volumen: float = -8.0) -> void:
	var audio = load(ruta) as AudioStream
	if audio == null:
		return
	reproductor_efectos.stream = audio
	reproductor_efectos.volume_db = volumen
	reproductor_efectos.play()

func crear_interfaz() -> void:
	var capa = CanvasLayer.new()
	capa.layer = 5
	add_child(capa)
	interfaz = Control.new()
	interfaz.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	interfaz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(interfaz)

	# Encabezado con reloj y nombre del capítulo.
	var encabezado = Panel.new()
	encabezado.position = Vector2(16, 12)
	encabezado.size = Vector2(410, 48)
	encabezado.add_theme_stylebox_override("panel", estilo(Color("#242b2a"), Color("#c6a36a")))
	interfaz.add_child(encabezado)
	crear_etiqueta(encabezado, "NIVEL 2  /  EL PRECIO DEL PACTO", Vector2(12, 3), Vector2(385, 20), 16, Color("#f0d49c"))
	etiqueta_hora = crear_etiqueta(encabezado, "HORA 22:00", Vector2(12, 24), Vector2(385, 18), 13, Color("#e8e0ce"))

	# Panel lateral compacto y ordenado, sin solaparse visualmente.
	panel_lateral = Panel.new()
	panel_lateral.position = Vector2(858, 0)
	panel_lateral.size = Vector2(294, 648)
	panel_lateral.add_theme_stylebox_override("panel", estilo(Color("#202720"), Color("#b58c52")))
	interfaz.add_child(panel_lateral)

	crear_rotulo_pixel(panel_lateral, "NIVEL 2 / INTERMEDIO", Vector2(16, 12), Vector2(260, 26))
	crear_icono_hud("corazon", 42)
	crear_etiqueta(panel_lateral, "VIDA", Vector2(34, 42), Vector2(220, 17), 12, Color("#e6d9c0"))
	barra_vida = crear_barra(panel_lateral, Vector2(16, 60), Vector2(260, 19), Color("#bd5a52"), 100)
	crear_icono_hud("rayo", 83)
	crear_etiqueta(panel_lateral, "ENERGÍA", Vector2(34, 83), Vector2(220, 17), 12, Color("#e6d9c0"))
	barra_energia = crear_barra(panel_lateral, Vector2(16, 101), Vector2(260, 19), Color("#d8ad58"), energia)
	crear_icono_hud("estrella", 124)
	crear_etiqueta(panel_lateral, "EXPERIENCIA 2/3", Vector2(34, 124), Vector2(220, 17), 12, Color("#e6d9c0"))
	barra_experiencia = crear_barra(panel_lateral, Vector2(16, 142), Vector2(260, 19), Color("#b190c7"), 0)
	crear_etiqueta(panel_lateral, "CONSTRUCCIÓN DEL ATRIO", Vector2(16, 165), Vector2(260, 17), 12, Color("#e6d9c0"))
	barra_construccion = crear_barra(panel_lateral, Vector2(16, 183), Vector2(260, 19), Color("#78ad8b"), construccion)
	etiqueta_sospecha = crear_etiqueta(panel_lateral, "SOSPECHA", Vector2(16, 206), Vector2(260, 17), 12, Color("#e6b0a0"))
	barra_sospecha = crear_barra(panel_lateral, Vector2(16, 224), Vector2(260, 19), Color("#6c9a6b"), 0)
	relleno_sospecha = StyleBoxFlat.new()
	relleno_sospecha.bg_color = Color("#6c9a6b")
	barra_sospecha.add_theme_stylebox_override("fill", relleno_sospecha)
	etiqueta_alerta_estado = crear_etiqueta(panel_lateral, "TRANQUILO", Vector2(16, 247), Vector2(260, 16), 10, Color("#a9d19a"))
	etiqueta_comida = crear_etiqueta(panel_lateral, "PAN: 0", Vector2(16, 267), Vector2(260, 17), 12, Color("#f0d49c"))
	etiqueta_herramienta = crear_etiqueta(panel_lateral, "HERRAMIENTA: NINGUNA", Vector2(16, 285), Vector2(260, 17), 12, Color("#e6d9c0"))
	titulo_misiones = crear_rotulo_pixel(panel_lateral, "MISIONES", Vector2(16, 307), Vector2(260, 20))
	etiqueta_objetivos = RichTextLabel.new()
	etiqueta_objetivos.bbcode_enabled = true
	etiqueta_objetivos.scroll_active = true
	etiqueta_objetivos.fit_content = false
	etiqueta_objetivos.clip_contents = true
	etiqueta_objetivos.add_theme_font_size_override("normal_font_size", 12)
	etiqueta_objetivos.add_theme_constant_override("line_separation", 1)
	etiqueta_objetivos.add_theme_color_override("default_color", Color("#e8e0ce"))
	panel_lateral.add_child(etiqueta_objetivos)
	acomodar_misiones()
	crear_inventario()
	
	# Mensajes breves, que desaparecen solos.
	mensaje_fondo = Panel.new()
	mensaje_fondo.position = Vector2(260, 574)
	mensaje_fondo.size = Vector2(570, 52)
	mensaje_fondo.add_theme_stylebox_override("panel", estilo(Color("#24231f"), Color("#b58c52")))
	mensaje_fondo.hide()
	interfaz.add_child(mensaje_fondo)
	mensaje_texto = crear_etiqueta(mensaje_fondo, "", Vector2(12, 6), Vector2(546, 40), 15, Color("#f5e7c9"))
	mensaje_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mensaje_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mensaje_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	# Indicador contextual [E].
	indicador = Panel.new()
	indicador.size = Vector2(150, 28)
	indicador.add_theme_stylebox_override("panel", estilo(Color("#28251f"), Color("#e1b66d")))
	indicador.mouse_filter = Control.MOUSE_FILTER_IGNORE
	interfaz.add_child(indicador)
	indicador_texto = crear_etiqueta(indicador, "[E] INTERACTUAR", Vector2(3, 2), Vector2(144, 23), 12, Color("#f5e7c9"))
	indicador_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicador.hide()

	crear_panel_dialogo()
	crear_panel_eleccion()
	crear_panel_final()
	crear_panel_orden()
	crear_panel_preguntas()

func acomodar_misiones() -> void:
	# La quinta barra existe únicamente después de elegir una ruta.
	etiqueta_sospecha.visible = pacto_decidido
	barra_sospecha.visible = pacto_decidido
	etiqueta_alerta_estado.visible = pacto_decidido
	var ajuste = 0.0 if pacto_decidido else -61.0
	etiqueta_comida.position.y = 267.0 + ajuste
	etiqueta_herramienta.position.y = 285.0 + ajuste
	titulo_misiones.position.y = 307.0 + ajuste
	etiqueta_objetivos.position = Vector2(16, 332.0 + ajuste)
	etiqueta_objetivos.size = Vector2(260, 488.0 - etiqueta_objetivos.position.y)

func crear_inventario() -> void:
	crear_rotulo_pixel(panel_lateral, "INVENTARIO", Vector2(16, 491), Vector2(260, 20))
	var nombres = ["pico", "hacha", "espada", "comida", "madera", "piedra", "cuerda", "mochila", "carga", "vacio", "vacio2", "vacio3"]
	for i in range(nombres.size()):
		var nombre = nombres[i]
		var ranura = Panel.new()
		ranura.position = Vector2(16 + (i % 4) * 65, 515 + floori(i / 4.0) * 40)
		ranura.size = Vector2(61, 36)
		panel_lateral.add_child(ranura)
		var icono = TextureRect.new()
		icono.position = Vector2(20, 1)
		icono.size = Vector2(21, 20)
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranura.add_child(icono)
		var texto = crear_etiqueta(ranura, "", Vector2(0, 21), Vector2(61, 14), 9, Color("#f0d49c"))
		texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ranuras_inventario[nombre] = {"panel": ranura, "icono": icono, "texto": texto}

func actualizar_inventario() -> void:
	var firma = str([Progreso.herramientas, Progreso.calidades, Progreso.materiales, comida, herramienta_actual, Progreso.mochila_obtenida, jugador.cargando, jugador.get_node("Carga").texture])
	if firma == firma_inventario:
		return
	firma_inventario = firma
	for nombre in ranuras_inventario:
		var ranura = ranuras_inventario[nombre]
		var textura: Texture2D = null
		var texto: String = str(nombre).to_upper()
		var detalle = "Vacío"
		if Progreso.herramientas.has(nombre):
			textura = load(RUTA_OBJETOS + nombre + ".png")
			detalle = "Calidad: %d%%" % int(Progreso.calidades.get(nombre, 100))
		elif nombre == "comida":
			texto = "PAN %d" % comida
			if comida > 0:
				textura = load(RUTA_NUEVOS + "pan_pixel.png")
				detalle = "%d panes · tecla 4" % comida
		elif nombre == "mochila":
			texto = "BOLSA"
			if Progreso.mochila_obtenida:
				textura = load(RUTA_OBJETOS + "mochila.png")
				detalle = "Mochila del nivel 1"
		elif nombre == "carga":
			if jugador.cargando:
				textura = jugador.get_node("Carga").texture
				detalle = "Bloque en manos"
		elif Progreso.materiales.has(nombre):
			var cantidad = int(Progreso.materiales[nombre])
			texto = str(nombre).substr(0, 3).to_upper() + " %d" % cantidad
			if cantidad > 0:
				var archivo = "piedras" if nombre == "piedra" else nombre
				textura = load(RUTA_OBJETOS + archivo + ".png")
				detalle = "%d unidades" % cantidad
		elif str(nombre).begins_with("vacio"):
			texto = "—"
		ranura["icono"].texture = textura
		ranura["texto"].text = texto
		ranura["panel"].tooltip_text = detalle
		var borde = Color("#e7bb73") if nombre == herramienta_actual else Color("#6c5132")
		if Progreso.calidades.has(nombre):
			borde = Progreso.calidad_color(int(Progreso.calidades[nombre]))
			ranura["texto"].add_theme_color_override("font_color", Color("#fff3ce") if nombre == herramienta_actual else borde)
		var caja = estilo(Color("#4a3925") if nombre == herramienta_actual else Color("#33291e"), borde)
		if nombre == herramienta_actual:
			caja.set_border_width_all(3)
		ranura["panel"].add_theme_stylebox_override("panel", caja)

func estilo(fondo: Color, borde: Color) -> StyleBoxFlat:
	var caja = StyleBoxFlat.new()
	caja.bg_color = fondo
	caja.border_color = borde
	caja.border_width_left = 2
	caja.border_width_top = 2
	caja.border_width_right = 2
	caja.border_width_bottom = 2
	caja.corner_radius_top_left = 3
	caja.corner_radius_top_right = 3
	caja.corner_radius_bottom_left = 3
	caja.corner_radius_bottom_right = 3
	caja.content_margin_left = 8.0
	caja.content_margin_right = 8.0
	caja.content_margin_top = 5.0
	caja.content_margin_bottom = 5.0
	return caja

func crear_etiqueta(padre: Control, texto: String, posicion: Vector2, tamano: Vector2, fuente: int, color: Color) -> Label:
	var etiqueta = Label.new()
	etiqueta.text = texto
	etiqueta.position = posicion
	etiqueta.size = tamano
	etiqueta.add_theme_font_size_override("font_size", fuente)
	etiqueta.add_theme_color_override("font_color", color)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(etiqueta)
	etiqueta.size = tamano
	return etiqueta

func crear_barra(padre: Control, posicion: Vector2, tamano: Vector2, color: Color, valor: float) -> ProgressBar:
	var barra = ProgressBar.new()
	barra.position = posicion
	barra.size = tamano
	barra.min_value = 0
	barra.max_value = 100
	barra.value = valor
	barra.show_percentage = true
	barra.add_theme_font_size_override("font_size", 11)
	barra.add_theme_color_override("font_color", Color("#fff6e5"))
	var fondo = estilo(Color("#343a32"), Color("#594a36"))
	fondo.content_margin_top = 0.0
	fondo.content_margin_bottom = 0.0
	barra.add_theme_stylebox_override("background", fondo)
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = color
	barra.add_theme_stylebox_override("fill", relleno)
	padre.add_child(barra)
	barra.size = tamano
	return barra

func crear_panel_dialogo() -> void:
	burbuja = Panel.new()
	burbuja.size = Vector2(424, 184)
	burbuja.add_theme_stylebox_override("panel", estilo(Color("#24201f"), Color("#d5b57b")))
	burbuja.hide()
	interfaz.add_child(burbuja)
	burbuja_nombre = crear_etiqueta(burbuja, "CANTUÑA", Vector2(12, 7), Vector2(400, 20), 14, Color("#e7bd79"))
	burbuja_texto = crear_etiqueta(burbuja, "", Vector2(12, 31), Vector2(400, 116), 15, Color("#f2e7d4"))
	burbuja_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	boton_continuar_dialogo = Button.new()
	boton_continuar_dialogo.text = "ESPACIO · CONTINUAR"
	boton_continuar_dialogo.position = Vector2(238, 153)
	boton_continuar_dialogo.size = Vector2(174, 25)
	boton_continuar_dialogo.focus_mode = Control.FOCUS_NONE
	boton_continuar_dialogo.add_theme_font_size_override("font_size", 11)
	burbuja.add_child(boton_continuar_dialogo)
	boton_continuar_dialogo.pressed.connect(avanzar_dialogo)
	var ayuda = crear_etiqueta(burbuja, "DIÁLOGO", Vector2(12, 157), Vector2(210, 18), 11, Color("#cfc6b6"))
	ayuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT

func crear_panel_eleccion() -> void:
	panel_eleccion = Panel.new()
	panel_eleccion.position = Vector2(217, 210)
	panel_eleccion.size = Vector2(430, 220)
	panel_eleccion.add_theme_stylebox_override("panel", estilo(Color("#251e20"), Color("#c75f58")))
	panel_eleccion.hide()
	interfaz.add_child(panel_eleccion)
	crear_etiqueta(panel_eleccion, "EL PACTO", Vector2(18, 12), Vector2(394, 30), 24, Color("#f0c78e"))
	crear_etiqueta(panel_eleccion, "Lucifer enviará seis servidores hasta las 06:00.\nSi completa el atrio, le entregarás tu alma.", Vector2(18, 52), Vector2(394, 58), 15, Color("#f2e7d4"))
	boton_aceptar = Button.new()
	boton_aceptar.text = "ACEPTAR EL PACTO"
	boton_aceptar.position = Vector2(22, 128)
	boton_aceptar.size = Vector2(185, 48)
	boton_aceptar.pressed.connect(aceptar_pacto)
	panel_eleccion.add_child(boton_aceptar)
	boton_rechazar = Button.new()
	boton_rechazar.text = "RECHAZAR"
	boton_rechazar.position = Vector2(222, 128)
	boton_rechazar.size = Vector2(185, 48)
	boton_rechazar.pressed.connect(rechazar_pacto)
	panel_eleccion.add_child(boton_rechazar)

func crear_panel_final() -> void:
	panel_final = Panel.new()
	panel_final.position = Vector2(167, 163)
	panel_final.size = Vector2(530, 322)
	panel_final.add_theme_stylebox_override("panel", estilo(Color("#242720"), Color("#d4b16e")))
	panel_final.hide()
	interfaz.add_child(panel_final)
	etiqueta_final = crear_etiqueta(panel_final, "NIVEL 2 COMPLETADO", Vector2(18, 16), Vector2(494, 92), 22, Color("#f0d49c"))
	etiqueta_final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta_final.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiqueta_final.clip_text = true
	etiqueta_final.size = Vector2(494, 92)
	detalle_final = crear_etiqueta(panel_final, "El reloj marca las 02:00.\nLa decisión de Cantuña queda registrada.\nEl amanecer y la confrontación están cada vez más cerca.", Vector2(28, 119), Vector2(474, 96), 15, Color("#eee4d3"))
	detalle_final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	detalle_final.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detalle_final.clip_text = true
	detalle_final.size = Vector2(474, 96)
	boton_volver = Button.new()
	boton_volver.text = "VOLVER AL MENÚ"
	boton_volver.position = Vector2(147, 248)
	boton_volver.size = Vector2(236, 48)
	boton_volver.pressed.connect(continuar_o_menu)
	panel_final.add_child(boton_volver)

func crear_objetos_del_nivel() -> void:
	crear_objeto("Provisiones1", Vector2(460, 330), RUTA_NUEVOS + "pan_pixel.png", "provisiones", "PAN", Vector2(1.7, 1.7))
	crear_objeto("Provisiones2", Vector2(640, 285), RUTA_NUEVOS + "pan_pixel.png", "provisiones", "PAN", Vector2(1.7, 1.7))
	crear_objeto("Provisiones3", Vector2(800, 690), RUTA_NUEVOS + "pan_pixel.png", "provisiones", "PAN", Vector2(1.7, 1.7))
	provisiones = [interactuables[-3], interactuables[-2], interactuables[-1]]
	for i in range(3):
		var sitios = [Vector2(210, 340), Vector2(970, 190), Vector2(1190, 825)]
		provisiones.append(crear_objeto("ProvisionesExtra%d" % i, sitios[i], RUTA_NUEVOS + "pan_pixel.png", "provisiones", "PAN", Vector2(1.7, 1.7)))
	campana = crear_objeto("Campana", Vector2(680, 755), RUTA_NUEVOS + "campana_pixel.png", "campana", "CAMPANA", Vector2(2, 2))
	escondite = crear_objeto("Escondite", Vector2(210, 560), RUTA_NUEVOS + "escondite_pixel.png", "escondite", "CAJAS", Vector2(1.6, 1.6))
	piedra_marcada = crear_objeto("PiedraMarcada", Vector2(1100, 760), RUTA_NUEVOS + "piedra_marcada.png", "piedra_marcada", "PIEDRA MARCADA", Vector2(1.8, 1.8))
	piedra_marcada.hide()
	punto_devolucion = crear_objeto("PuntoDevolucion", piedra_marcada.position, RUTA_NUEVOS + "piedra_marcada.png", "devolver_piedra", "DEVOLVER AQUÍ", Vector2(1.5, 1.5))
	punto_devolucion.modulate.a = 0.65
	punto_devolucion.hide()
	campana.set_meta("tipo_nivel2", "campana")
	escondite.set_meta("tipo_nivel2", "escondite")
	piedra_marcada.set_meta("tipo_nivel2", "piedra_marcada")

func crear_objeto(nombre: String, posicion: Vector2, ruta: String, tipo: String, rotulo: String, escala: Vector2 = Vector2(2, 2)) -> Node2D:
	var objeto = Node2D.new()
	objeto.name = nombre
	objeto.position = posicion
	objeto.set_meta("tipo_nivel2", tipo)
	objeto.add_to_group("nivel2_interactuable")
	mapa.add_child(objeto)
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load(ruta) as Texture2D
	sprite.scale = escala
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	objeto.add_child(sprite)
	var etiqueta = Label.new()
	etiqueta.text = rotulo
	etiqueta.position = Vector2(-70, 25)
	etiqueta.size = Vector2(140, 18)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size", 10)
	etiqueta.add_theme_color_override("font_color", Color("#fff0cf"))
	etiqueta.add_theme_color_override("font_shadow_color", Color("#211b18"))
	etiqueta.add_theme_constant_override("shadow_offset_x", 1)
	etiqueta.add_theme_constant_override("shadow_offset_y", 1)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta.name = "Rotulo"
	objeto.add_child(etiqueta)
	interactuables.append(objeto)
	return objeto

func crear_piedra_inicial() -> void:
	piedra_inicial = crear_objeto("PiedraNivel2", Vector2(850, 680), RUTA_OBJETOS + "roca.png", "piedra_inicial", "ROCA PARA EL ATRIO", Vector2(2.0, 2.0))
	var resistencia = ProgressBar.new()
	resistencia.name = "Resistencia"
	resistencia.position = Vector2(-28, -46)
	resistencia.size = Vector2(56, 8)
	resistencia.max_value = 3
	resistencia.value = 3
	resistencia.show_percentage = false
	resistencia.add_theme_stylebox_override("background", estilo(Color("#343a32"), Color("#514635")))
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = Color("#c77b58")
	resistencia.add_theme_stylebox_override("fill", relleno)
	piedra_inicial.add_child(resistencia)

func crear_lucifer() -> void:
	lucifer = Node2D.new()
	lucifer.name = "LuciferNivel2"
	lucifer.position = Vector2(880, 430)
	lucifer.z_index = 5
	lucifer.visible = false
	mapa.add_child(lucifer)
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.texture = load(RUTA_PERSONAJES + "lucifer_quieto.png") as Texture2D
	sprite.scale = Vector2(2.6, 2.6)
	lucifer.add_child(sprite)
	luz_lucifer = PointLight2D.new()
	luz_lucifer.texture = textura_luz
	luz_lucifer.color = Color(1.0, 0.25, 0.20)
	luz_lucifer.energy = 1.2
	luz_lucifer.texture_scale = 0.9
	luz_lucifer.enabled = false
	lucifer.add_child(luz_lucifer)
	var nombre = Label.new()
	nombre.text = "LUCIFER"
	nombre.position = Vector2(-52, 40)
	nombre.size = Vector2(104, 18)
	nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre.add_theme_font_size_override("font_size", 12)
	nombre.add_theme_color_override("font_color", Color("#f1a39a"))
	lucifer.add_child(nombre)

# Las barras del mundo son pequeñas y no heredan los márgenes grandes del HUD.
func configurar_barra_diablillo(barra: ProgressBar, color: Color) -> void:
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	barra.add_theme_font_size_override("font_size", 1)
	var fondo = StyleBoxFlat.new()
	fondo.bg_color = Color("#252b28")
	fondo.border_color = Color("#c4ae87")
	fondo.set_border_width_all(1)
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = color
	for caja in [fondo, relleno]:
		caja.content_margin_left = 0.0
		caja.content_margin_right = 0.0
		caja.content_margin_top = 0.0
		caja.content_margin_bottom = 0.0
	barra.add_theme_stylebox_override("background", fondo)
	barra.add_theme_stylebox_override("fill", relleno)
	var sin_luz = CanvasItemMaterial.new()
	sin_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	barra.material = sin_luz

func crear_diablillos() -> void:
	# Seis variantes del mismo personaje. La sexta vigila la piedra marcada.
	var nombres = ["CHISPA", "BRASA", "TRASTO", "CENIZA", "HUMO", "SOMBRA"]
	var archivos = ["diablillo_chispa.png", "diablillo_brasa.png", "diablillo_trasto.png", "diablillo_ceniza.png", "diablillo_humo.png", "diablillo_sombra.png"]
	var posiciones = [Vector2(900, 430), Vector2(1010, 390), Vector2(1120, 470), Vector2(930, 570), Vector2(1080, 620), Vector2(940, 620)]
	for i in range(6):
		var demonio = Node2D.new()
		demonio.name = "Diablillo" + nombres[i]
		demonio.position = posiciones[i]
		demonio.z_index = 4
		demonio.set_meta("tipo_nivel2", "diablillo")
		demonio.set_meta("indice_diablillo", i)
		demonio.add_to_group("nivel2_interactuable")
		mapa.add_child(demonio)
		demonio.hide()
		var sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.texture = load(RUTA_PERSONAJES + archivos[i]) as Texture2D
		sprite.hframes = 3
		sprite.vframes = 4
		sprite.frame = 0
		sprite.scale = Vector2(1.65, 1.65)
		demonio.add_child(sprite)
		var nombre = Label.new()
		nombre.name = "Nombre"
		nombre.text = nombres[i] + (" · EXPL." if i == EXPLORADOR_FIJO else "")
		nombre.position = Vector2(-60, 28)
		nombre.size = Vector2(120, 16)
		nombre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nombre.add_theme_font_size_override("font_size", 9)
		nombre.add_theme_color_override("font_color", Color("#f2d5a4"))
		nombre.add_theme_color_override("font_outline_color", Color("#171b18"))
		nombre.add_theme_constant_override("outline_size", 3)
		demonio.add_child(nombre)
		var barra = ProgressBar.new()
		barra.name = "Energia"
		barra.position = Vector2(-18, -43)
		barra.size = Vector2(36, 4)
		barra.min_value = 0
		barra.max_value = 100
		barra.value = 75
		barra.show_percentage = false
		configurar_barra_diablillo(barra, Color("#82b77f"))
		demonio.add_child(barra)
		barra.size = Vector2(36, 5)
		interactuables.append(demonio)
		var estado = Label.new()
		estado.name = "Estado"
		estado.mouse_filter = Control.MOUSE_FILTER_IGNORE
		estado.position = Vector2(-58, -63)
		estado.size = Vector2(116, 14)
		estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		estado.add_theme_font_size_override("font_size", 9)
		estado.add_theme_color_override("font_color", Color("#f5dca2"))
		estado.add_theme_color_override("font_outline_color", Color("#24201a"))
		estado.add_theme_constant_override("outline_size", 4)
		estado.material = barra.material
		nombre.material = barra.material
		demonio.add_child(estado)
		diablillos.append({"nodo": demonio, "nombre": nombres[i], "energia": 75.0, "guardia": i == 5,
			"tarea": "vigilar" if i == 5 else ("provisiones" if i == EXPLORADOR_FIJO else "obra"), "etapa": 0, "espera": 0.0, "viaje": 0.0,
			"origen": posiciones[i], "fila": 0})
		if i == 5:
			guardia = demonio
			guardia_posicion_original = posiciones[i]
			demonio.hide()

func crear_rocas_trabajo() -> void:
	var posiciones = [Vector2(850, 420), Vector2(1140, 535), Vector2(900, 690)]
	for posicion in posiciones:
		var roca = Sprite2D.new()
		roca.texture = load(RUTA_OBJETOS + "roca.png") as Texture2D
		roca.position = posicion
		roca.scale = Vector2(1.55, 1.55)
		roca.z_index = 2
		roca.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		roca.hide()
		mapa.add_child(roca)
		rocas_trabajo.append(roca)

func animar_aparicion_plaga(plaga: Node2D) -> void:
	# El sprite aparece desde una pequeña nube de luz, sin detener la partida.
	var sprite = plaga.get_node("Sprite2D") as Sprite2D
	var escala = sprite.scale
	sprite.scale = escala * 0.35
	plaga.modulate.a = 0.0
	plaga.set_meta("apareciendo", 0.65)
	var anim = plaga.create_tween().set_parallel(true)
	anim.tween_property(sprite, "scale", escala, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	anim.tween_property(plaga, "modulate:a", 1.0, 0.55)
	var aro = Line2D.new()
	aro.width = 3.0
	aro.default_color = Color("#f39673")
	aro.z_index = 5
	for i in range(25):
		aro.add_point(Vector2.from_angle(float(i)*TAU/24.0)*25.0)
	plaga.add_child(aro)
	var pulso = aro.create_tween().set_parallel(true)
	pulso.tween_property(aro,"scale",Vector2.ONE*1.8,0.6)
	pulso.tween_property(aro,"modulate:a",0.0,0.6)
	pulso.chain().tween_callback(aro.queue_free)
	if sonido_aparicion == null:
		sonido_aparicion = AudioStreamPlayer.new()
		sonido_aparicion.bus = "Efectos"
		add_child(sonido_aparicion)
		sonido_aparicion.stream = load(RUTA_EFECTOS + "aparicion_diablillo.wav")
		sonido_aparicion.volume_db = -13.0
	if not sonido_aparicion.playing:
		sonido_aparicion.play()

func crear_plagas() -> void:
	# Tres aparecen primero; las oleadas siguientes mantienen el límite de activos.
	for i in range(3):
		crear_una_plaga()

func contar_plagas_activas() -> int:
	var cantidad = 0
	for plaga in plagas:
		if is_instance_valid(plaga) and plaga.visible:
			cantidad += 1
	return cantidad

func crear_una_plaga() -> void:
	if contar_plagas_activas() >= MAX_PLAGAS or plagas_creadas >= MAX_PLAGAS_CREADAS:
		return
	var archivos = ["diablillo_chispa.png", "diablillo_brasa.png", "diablillo_humo.png"]
	var posiciones = [Vector2(850, 440), Vector2(1030, 560), Vector2(760, 700), Vector2(450, 435), Vector2(1230, 810), Vector2(940, 180), Vector2(560, 825), Vector2(1320, 510), Vector2(720, 125), Vector2(360, 510), Vector2(1160, 760), Vector2(650, 180)]
	var zonas = ["Puesto", "Iglesia", "Atrio"]
	var origen: Vector2 = posiciones[plagas_creadas % posiciones.size()]
	# Los primeros tres se materializan cerca del jugador, fuera del puesto de Rosa.
	if plagas_creadas < 3:
		var cerca = [Vector2(160,-100),Vector2(280,-60),Vector2(230,-210)]
		var punto = jugador.position + cerca[plagas_creadas]
		origen = Vector2(clampf(punto.x,75.0,1360.0),clampf(punto.y,100.0,870.0))
	var zona_objetivo = zonas[floori(plagas_creadas / 3.0) % zonas.size()]
	var plaga = crear_objeto("Plaga" + str(plagas_creadas + 1), origen, RUTA_PERSONAJES + archivos[plagas_creadas % 3], "plaga", "DIABLILLO · 3/3", Vector2(1.8, 1.8))
	plaga.set_meta("origen", origen)
	plaga.set_meta("golpes", 0)
	plaga.set_meta("calma", 0.0)
	plaga.set_meta("fila", 0)
	plaga.set_meta("objetivo_zona", zona_objetivo)
	plaga.set_meta("tiempo_ataque", 0.0)
	plaga.set_meta("rol", "cazador" if (plagas_creadas % 3) < 2 else "saqueador")
	var sprite = plaga.get_node("Sprite2D") as Sprite2D
	sprite.hframes = 3
	sprite.vframes = 4
	sprite.modulate = Color("#ffad9a") if str(plaga.get_meta("rol")) == "cazador" else Color("#f5d28d")
	var barra = ProgressBar.new()
	barra.name = "Resistencia"
	barra.position = Vector2(-18, -38)
	barra.size = Vector2(36, 5)
	barra.max_value = 3
	barra.value = 3
	barra.show_percentage = false
	barra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	configurar_barra_diablillo(barra, Color("#c75e55"))
	plaga.add_child(barra)
	barra.size = Vector2(36, 5)
	var estado = Label.new()
	estado.name = "Estado"
	estado.position = Vector2(-62, -58)
	estado.size = Vector2(124, 14)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	estado.add_theme_font_size_override("font_size", 9)
	estado.add_theme_color_override("font_color", Color("#f4b29b"))
	estado.add_theme_color_override("font_outline_color", Color("#211a18"))
	estado.add_theme_constant_override("outline_size", 4)
	estado.material = barra.material
	plaga.add_child(estado)
	plagas.append(plaga)
	plagas_creadas += 1
	animar_aparicion_plaga(plaga)

func actualizar_plagas(delta: float) -> void:
	if not pacto_decidido or pacto_aceptado or not maldicion_activa:
		return
	zona_en_riesgo = ""
	tiempo_contacto = maxf(0.0, tiempo_contacto - delta)
	tiempo_sonido_diablillo = maxf(0.0, tiempo_sonido_diablillo - delta)
	# Una vez cumplida la cuota no aparecen más enemigos; quedan los que ya estaban.
	if plagas_ahuyentadas < META_PLAGAS:
		tiempo_oleada -= delta
		if tiempo_oleada <= 0.0:
			tiempo_oleada = 4.0 / Progreso.factor_ataques()
			if contar_plagas_activas() < MAX_PLAGAS and plagas_creadas < MAX_PLAGAS_CREADAS:
				crear_una_plaga()
				mostrar_mensaje("¡Otro diablillo apareció! Algunos te persiguen y otros atacan el pueblo.")
	for plaga in plagas:
		if not is_instance_valid(plaga) or not plaga.visible:
			continue
		var apareciendo = float(plaga.get_meta("apareciendo",0.0))
		if apareciendo > 0.0:
			plaga.set_meta("apareciendo", apareciendo-delta)
			continue
		var origen: Vector2 = plaga.get_meta("origen")
		var calma = maxf(0.0, float(plaga.get_meta("calma", 0.0)) - delta)
		plaga.set_meta("calma", calma)
		var destino = origen
		var estado = "BUSCANDO"
		var rol = str(plaga.get_meta("rol", "saqueador"))
		if calma > 0.0:
			destino = origen
			estado = "RETIRÁNDOSE"
			plaga.set_meta("tiempo_ataque", 0.0)
			if plaga.global_position.distance_to(origen) < 16.0:
				estado = "ATURDIDO"
		else:
			var nombre_zona = str(plaga.get_meta("objetivo_zona", "Puesto"))
			var zona = mapa.get_node_or_null(nombre_zona) as Node2D
			if zona == null:
				zona = mapa.get_node("Puesto") as Node2D
			var destino_zona = zona.global_position + (Vector2(-54, -18) if nombre_zona == "Puesto" else Vector2(0, 32))
			if rol == "cazador":
				destino = jugador.global_position
				estado = "ACECHÁNDOTE"
				if plaga.global_position.distance_to(jugador.global_position) < 40.0:
					estado = "¡ATACANDO A CANTUÑA!"
					destino = plaga.global_position
					if tiempo_contacto <= 0.0:
						tiempo_contacto = 1.4 / Progreso.factor_ataques()
						var danio = roundi(7.0 * Progreso.factor_danio())
						Progreso.vida = maxi(0, Progreso.vida - danio)
						CombateVisual.impacto(mapa,jugador.position,"-%d" % danio,Color("#ffa097"),jugador)
						reproductor_ataque.play()
						mostrar_mensaje("¡Diablillo te atacó! -%d VIDA. Come con 4 o descansa." % danio)
						if Progreso.vida <= 0:
							fallar_por_agotamiento()
							return
			else:
				zona_en_riesgo = nombre_zona
				if plaga.global_position.distance_to(destino_zona) > 34.0:
					destino = destino_zona
					estado = "ATACANDO " + nombre_zona.to_upper()
				else:
					destino = plaga.global_position
					estado = "¡ATACANDO!"
					var tiempo_ataque = float(plaga.get_meta("tiempo_ataque", 0.0)) + delta
					if tiempo_ataque >= 4.4:
						tiempo_ataque = 0.0
						proteccion_pueblo = maxf(0.0, proteccion_pueblo - 6.5 * Progreso.factor_danio())
						Progreso.proteccion_pueblo = proteccion_pueblo
						sonar(RUTA_EFECTOS + "alerta.wav", -14.0)
						mostrar_mensaje("¡Un diablillo está dañando %s! Encuéntralo y protégelo." % nombre_zona.to_lower())
					plaga.set_meta("tiempo_ataque", tiempo_ataque)
		var etiqueta_estado = plaga.get_node_or_null("Estado") as Label
		if etiqueta_estado != null:
			etiqueta_estado.text = estado
			etiqueta_estado.modulate = Color("#f4a08d") if estado == "¡ATACANDO!" else (Color("#a9d69c") if estado == "ATURDIDO" else (Color("#9ed6d0") if rol == "cazador" else Color.WHITE))
		if tiempo_contacto < 1.0 and tiempo_sonido_diablillo <= 0.0 and plaga.global_position.distance_to(jugador.global_position) < 150.0:
			sonar(RUTA_EFECTOS + "diablillos.wav", -23.0)
			tiempo_sonido_diablillo = 4.5
		mover_personaje(plaga, destino, 96.0 if calma > 0.0 else (68.0 if rol == "cazador" else 62.0), delta)
	if proteccion_pueblo <= 0.0 and not nivel_terminado:
		fallar_defensa()

func _process(delta: float) -> void:
	if CombateVisual.congelado(mapa,delta):
		return
	if not nivel_terminado:
		Progreso.tiempo_partida += delta
	orientacion.actualizar(delta,destino_mision(),modal or nivel_terminado)
	ambiente_pueblo.actualizar(delta,1.0,luz_linterna.enabled,false,modal or nivel_terminado)
	alerta_vida.actualizar(float(Progreso.vida),delta,modal or nivel_terminado)
	if nivel_terminado:
		return
	if adelantando_reloj:
		actualizar_adelanto_reloj(delta)
		return
	tiempo_animacion += delta
	var volumen_musica = -10.5 if pacto_decidido and not pacto_aceptado else -12.0
	if dialogo_activo:
		volumen_musica -= 3.0
	reproductor_musica.volume_db = move_toward(reproductor_musica.volume_db, volumen_musica, delta * 3.0)
	actualizar_vision(delta)
	if tiempo_golpe > 0.0:
		tiempo_golpe -= delta
	if tiempo_mensaje > 0.0:
		tiempo_mensaje -= delta
		mensaje_fondo.modulate.a = clampf(tiempo_mensaje, 0.0, 1.0)
		mensaje_texto.modulate.a = clampf(tiempo_mensaje, 0.0, 1.0)
		if tiempo_mensaje <= 0.0:
			mensaje_fondo.hide()
	if tiempo_temblor > 0.0:
		tiempo_temblor -= delta
		if camara != null:
			camara.offset = camara_offset_original + Vector2(randf_range(-5.0, 5.0), randf_range(-4.0, 4.0))
	else:
		if camara != null:
			camara.offset = camara_offset_original

	if modal:
		actualizar_interfaz()
		return
	pista_timer -= delta
	if pista_timer <= 0.0 and tiempo_mensaje <= 0.0 and not dialogo_activo:
		pista_timer = 11.0
		mostrar_pista_contextual()

	iniciar_audio()
	actualizar_pasos(delta)
	avanzar_reloj(delta)
	if modal:
		return
	tiempo_campana = maxf(0.0, tiempo_campana - delta)
	actualizar_trabajadores(delta)
	actualizar_plagas(delta)
	if nivel_terminado:
		return
	if not pacto_aceptado and maldicion_activa:
		var amenazas: Array = []
		for plaga in plagas:
			if is_instance_valid(plaga) and float(plaga.get_meta("apareciendo",0.0)) <= 0.0:
				amenazas.append(plaga)
		var blanco_guardia = Pueblo.actualizar_guardia(mapa,jugador,amenazas,delta)
		if is_instance_valid(blanco_guardia):
			danar_plaga(blanco_guardia,true)
	actualizar_sospecha(delta)
	actualizar_agotamiento(delta)
	if modal:
		return
	actualizar_indicador()
	actualizar_interfaz()
	comprobar_fin_nivel()

func actualizar_pasos(delta: float) -> void:
	if jugador.velocity.length() < 8.0:
		tiempo_paso = 0.0
		return
	tiempo_paso -= delta
	if tiempo_paso <= 0.0:
		var superficie = "hierba"
		var pos = jugador.global_position
		if pos.x > 760 and pos.y < 490:
			superficie = "piedra"
		elif absf(pos.y - 450) < 62 or absf(pos.x - 670) < 62:
			superficie = "tierra"
		reproductor_pasos.stream = load(RUTA_AUDIO + "02_pasos/paso_" + superficie + "_0%d.wav" % randi_range(1, 2))
		reproductor_pasos.play()
		tiempo_paso = 0.42

func avanzar_reloj(delta: float) -> void:
	if tiempo_transcurrido < DURACION_REAL:
		tiempo_transcurrido = minf(DURACION_REAL, tiempo_transcurrido + delta)
		var avance = tiempo_transcurrido / DURACION_REAL
		hora_actual = HORA_INICIO + int(avance * 240.0)
		Progreso.hora_ficticia = hora_actual
	else:
		hora_actual = HORA_FIN
		Progreso.hora_ficticia = HORA_FIN
		if not aviso_hora_fin:
			aviso_hora_fin = true
			mostrar_mensaje("El reloj marca las 02:00. Completa los objetivos pendientes para cerrar el capítulo.")

	var horas = floori(hora_actual / 60.0) % 24
	var minutos = hora_actual % 60
	etiqueta_hora.text = "HORA %02d:%02d  |  %s" % [horas, minutos, "MADRUGADA" if horas < 6 else "NOCHE"]
	fase_noche = clampf(float(tiempo_transcurrido) / DURACION_REAL, 0.0, 1.0)
	if ambiente != null:
		ambiente.color = COLOR_NOCHE.lerp(COLOR_NOCHE_PROFUNDA, fase_noche * 0.45)

	if not lucifer_aparecio and hora_actual >= HORA_APARICION_LUCIFER:
		aparecer_lucifer()
	if hora_actual >= 24 * 60 and tiempo_evento_medianoche == 0.0:
		tiempo_evento_medianoche = 1.0
		mostrar_mensaje("Las campanas anuncian la medianoche. La noche avanza.")

func aparecer_lucifer() -> void:
	lucifer_aparecio = true
	tiempo_temblor = 2.2
	var punto = jugador.global_position + Vector2(110, -55)
	lucifer.global_position = Vector2(clampf(punto.x, 70.0, 1370.0), clampf(punto.y, 100.0, 850.0))
	lucifer.show()
	luz_lucifer.enabled = true
	sonar(RUTA_AUDIO + "03_eventos/aparicion_lucifer.wav", -4.0)
	# La música continúa sin reiniciarse al aparecer Lucifer.
	reproducir_loop(reproductor_ambiente, RUTA_AUDIO + "04_ambiente/viento_suspenso_loop.wav", -21.0)
	mostrar_dialogos([
		{"nombre": "LUCIFER", "texto": "Son las 22:35, Cantuña. Te quedan poco más de siete horas para terminar el atrio.", "actor": "lucifer"},
		{"nombre": "CANTUÑA", "texto": "¿Cómo sabes que no podré acabarlo por mi cuenta?", "actor": "cantuna"},
		{"nombre": "LUCIFER", "texto": "Mira tus manos cansadas y la obra incompleta. Mis seis servidores pueden hacer lo que a ti te tomaría días.", "actor": "lucifer"},
		{"nombre": "CANTUÑA", "texto": "¿Y qué quieres a cambio de semejante ayuda?", "actor": "cantuna"},
		{"nombre": "LUCIFER", "texto": "Tu alma. Si el atrio está completamente terminado cuando salga el sol, será mía.", "actor": "lucifer"},
		{"nombre": "CANTUÑA", "texto": "No tomaré una decisión sin entender bien tus condiciones.", "actor": "cantuna"}
	], "preguntar_pacto")

func mostrar_dialogos(lineas: Array, accion: String) -> void:
	indicador.hide()
	dialogos = lineas
	indice_dialogo = 0
	accion_despues_dialogo = accion
	dialogo_activo = true
	modal = true
	jugador.bloqueado = true
	mostrar_linea_dialogo()

func mostrar_linea_dialogo() -> void:
	if dialogos.is_empty():
		terminar_dialogo()
		return
	var linea = dialogos[indice_dialogo]
	burbuja_nombre.text = str(linea.get("nombre", "CANTUÑA"))
	burbuja_texto.text = str(linea.get("texto", ""))
	actor_dialogo_actual = obtener_actor(str(linea.get("actor", "cantuna")))
	ubicar_burbuja()
	burbuja.show()
	boton_continuar_dialogo.show()

func obtener_actor(nombre: String) -> Node2D:
	match nombre:
		"Bodyguard", "DonPedro":
			return mapa.get_node_or_null(nombre) as Node2D
		"lucifer":
			return lucifer
		"rosa":
			return mapa.get_node("Rosa") as Node2D
		"diablillo":
			if guardia != null and guardia.visible:
				return guardia
		"chispa":
			if not diablillos.is_empty():
				return diablillos[0]["nodo"] as Node2D
	return jugador as Node2D

func ubicar_burbuja() -> void:
	# La cámara centra al hablante en el tercio superior del mapa.
	burbuja.position = Vector2(218,430)
	if is_instance_valid(actor_dialogo_actual):
		var punto = actor_dialogo_actual.get_global_transform_with_canvas().origin
		if punto.y > 395.0:
			burbuja.position.y = 70.0

func avanzar_dialogo() -> void:
	iniciar_audio()
	if not dialogo_activo:
		return
	jugador.sonar_confirmacion()
	indice_dialogo += 1
	if indice_dialogo >= dialogos.size():
		terminar_dialogo()
	else:
		mostrar_linea_dialogo()

func terminar_dialogo() -> void:
	burbuja.hide()
	boton_continuar_dialogo.hide()
	dialogo_activo = false
	modal = false
	jugador.bloqueado = false
	var accion = accion_despues_dialogo
	accion_despues_dialogo = ""
	if accion == "mostrar_eleccion":
		mostrar_eleccion()
	elif accion == "preguntar_pacto":
		mostrar_preguntas()
	elif accion == "pista_rosa":
		hablo_con_rosa = true
		Progreso.camino_nivel2 = "pacto_aceptado" if pacto_aceptado else "pacto_rechazado"
		mostrar_mensaje("Retira los 2 troncos de las cajas y escucha a Sombra con E.")
		revelar_objetivo_secreto()
	elif accion == "pista_diablillos":
		conversacion_escuchada = true
		Progreso.conversacion_escuchada = true
		revelar_objetivo_secreto()
		mostrar_mensaje("Busca la piedra marcada al sureste; vuelve a las cajas del oeste.")
	elif accion == "fin_intro":
		mostrar_mensaje("Explora el pueblo y ayuda a los trabajadores.")
	elif accion == "activar_maldicion":
		activar_maldicion()
	elif accion == "buscar_rosa_rechazo":
		lucifer.hide()
		luz_lucifer.enabled = false
		mostrar_mensaje("PRIMER OBJETIVO: busca a Doña Rosa antes de seguir trabajando.")
	elif accion == "rosa_rechazo":
		hablo_con_rosa = true
		activar_maldicion()
	elif accion == "buscar_rosa":
		mostrar_mensaje("PRIMER OBJETIVO: habla con Doña Rosa, junto al puesto de flores (suroeste).")

func mostrar_eleccion() -> void:
	indicador.hide()
	modal = true
	jugador.bloqueado = true
	panel_eleccion.show()

func aceptar_pacto() -> void:
	panel_eleccion.hide()
	modal = false
	jugador.bloqueado = false
	pacto_decidido = true
	pacto_aceptado = true
	activar_obstaculos()
	Progreso.pacto_aceptado = true
	Progreso.camino_nivel2 = "pacto_aceptado"
	construccion = maxf(construccion, 40.0)
	lucifer.hide()
	luz_lucifer.enabled = false
	mostrar_mensaje("¡Seis diablillos! Pulsa E junto a ellos para alimentar o asignar tareas.")
	sonar(RUTA_EFECTOS + "diablillos.wav")
	for roca in rocas_trabajo:
		roca.show()
	for datos in diablillos:
		var demonio: Node2D = datos["nodo"]
		demonio.show()
		if bool(datos["guardia"]):
			guardia = demonio
			guardia_posicion_original = demonio.position
	actualizar_interfaz()
	mostrar_dialogos([
		{"nombre": "CANTUÑA", "texto": "Pulsa E junto a un diablillo para darle órdenes. Humo es el explorador fijo. Traerá pan automáticamente hasta que tenga hambre.", "actor": "cantuna"},
		{"nombre": "CANTUÑA", "texto": "Puedo enviar a otro a buscar pan. Si un obrero se detiene, debo darle una orden. Si tiene hambre, debo alimentarlo.", "actor": "cantuna"},
		{"nombre": "CANTUÑA", "texto": "Antes de organizar el trabajo, debo hablar con Doña Rosa. Está junto al puesto de flores, al suroeste.", "actor": "cantuna"}
	], "buscar_rosa")

func rechazar_pacto() -> void:
	panel_eleccion.hide()
	modal = false
	jugador.bloqueado = false
	pacto_decidido = true
	pacto_aceptado = false
	proteccion_pueblo = 100.0
	Progreso.proteccion_pueblo = 100.0
	sospecha = 0.0
	Progreso.pacto_aceptado = false
	Progreso.camino_nivel2 = "pacto_rechazado"
	mostrar_dialogos([
		{"nombre": "CANTUÑA", "texto": "No venderé mi alma. Prefiero terminar la obra con mis propias manos.", "actor": "cantuna"},
		{"nombre": "LUCIFER", "texto": "Entonces conocerás mi ira. No dejaré que llegues al amanecer tan fácilmente.", "actor": "lucifer"},
		{"nombre": "CANTUÑA", "texto": "Debo avisar primero a Doña Rosa. La encontraré junto al puesto de flores, al suroeste.", "actor": "cantuna"}
	], "buscar_rosa_rechazo")

func activar_maldicion() -> void:
	if maldicion_activa:
		return
	maldicion_activa = true
	tiempo_oleada = 4.0 / Progreso.factor_ataques()
	lucifer.hide()
	luz_lucifer.enabled = false
	activar_obstaculos()
	crear_plagas()
	mostrar_mensaje("¡La maldición ha comenzado! Equipa la ESPADA con 3. Recupera las piedras robadas.")
	sonar(RUTA_AUDIO + "03_eventos/aparicion_lucifer.wav", -5.0)

func crear_diablillo_burbuja(texto: String) -> void:
	if guardia == null:
		return
	mostrar_dialogos([{"nombre": "SOMBRA", "texto": texto, "actor": "diablillo"}], "")

func interactuar(objeto: Node2D) -> void:
	iniciar_audio()
	var tipo = str(objeto.get_meta("tipo_nivel2", ""))
	match tipo:
		"piedra_inicial":
			picar_piedra_inicial(objeto)
		"atrio":
			interactuar_atrio()
		"rosa":
			hablar_con_rosa()
		"provisiones":
			recoger_provisiones(objeto)
		"cofre":
			Pueblo.abrir_cofre(objeto)
			interactuables.erase(objeto)
			if objeto.get_meta("recompensa", "comida") == "mochila" and not Progreso.mochila_obtenida:
				Progreso.mochila_obtenida = true
				mostrar_mensaje("¡Mochila encontrada!")
			else:
				var panes = Progreso.panes_cofre(str(objeto.name))
				comida += panes
				mostrar_mensaje("¡Cofre abierto! Obtuviste %d de pan." % panes)
			sonar(RUTA_EFECTOS + "cofre.wav")
		"vecino":
			var texto_vecino = "Mantén tus herramientas listas. El hacha corta troncos y el pico rompe rocas." if objeto.name == "DonPedro" else "Pronto cuidaré del atrio. Por ahora, protege tu vida y la del pueblo."
			mostrar_dialogos([{"nombre": str(objeto.get_meta("nombre")), "texto": texto_vecino, "actor": str(objeto.name)}], "")
		"diablillo":
			abrir_orden(objeto)
		"tronco":
			cortar_tronco_nuevo(objeto)
		"roca_bloqueo":
			picar_roca_bloqueo(objeto)
		"devolver_piedra":
			devolver_piedra()
		"piedra_marcada":
			recoger_piedra_marcada(objeto)
		"campana":
			tocar_campana()
		"escondite":
			esconder_piedra()
		"plaga":
			ahuyentar_plaga(objeto)
		"piedra_recuperada":
			recoger_piedra_recuperada(objeto)
		"bloque_extra":
			recoger_bloque_extra(objeto)
		_:
			mostrar_mensaje("No hay nada que hacer aquí.")

func picar_piedra_inicial(objeto: Node2D) -> void:
	if piedra_inicial_entregada or cargando_piedra or cargando_piedra_marcada:
		mostrar_mensaje("Primero lleva el bloque que tienes al atrio.")
		return
	if herramienta_actual != "pico":
		mostrar_mensaje("Necesitas el PICO. Equípalo con la tecla 1.")
		return
	if tiempo_golpe > 0.0:
		return
	if energia < Progreso.costo_energia(5.0):
		mostrar_mensaje("No tienes suficiente energía. Come con 4 o descansa con Doña Rosa.")
		return
	energia -= Progreso.costo_energia(5.0)
	tiempo_golpe = 0.35
	golpes_piedra += 1
	objeto.get_node("Resistencia").value = 3 - golpes_piedra
	sonar(RUTA_AUDIO + "01_interacciones/piedra_pico_01.wav")
	jugador.mostrar_impacto(objeto.global_position, "pico")
	mostrar_mensaje("Piedra extraída: %d/3 golpes." % golpes_piedra)
	if golpes_piedra >= 3:
		objeto.hide()
		cargando_piedra = true
		jugador.cargando = true
		jugador.get_node("Carga").texture = load(RUTA_OBJETOS + "bloque.png")
		jugador.get_node("Carga").show()
		mostrar_mensaje("¡Bloque listo! Llévalo físicamente hasta el atrio y pulsa E.")
	actualizar_interfaz()

func interactuar_atrio() -> void:
	if cargando_piedra:
		cargando_piedra = false
		jugador.cargando = false
		jugador.get_node("Carga").hide()
		sonar(RUTA_AUDIO + "01_interacciones/construccion_martillo_01.wav")
		if cargando_bloque_extra:
			cargando_bloque_extra = false
			construccion = minf(85.0, construccion + 12.0)
			mostrar_mensaje("¡Bloque adicional colocado! Atrio al %d%%." % roundi(construccion))
		elif cargando_bloque_rechazado:
			cargando_bloque_rechazado = false
			bloques_entregados += 1
			Progreso.piedras_recuperadas = bloques_entregados
			var base = 40.0 if piedra_inicial_entregada else 30.0
			construccion = lerpf(base, 85.0, clampf(float(bloques_entregados) / META_BLOQUES, 0.0, 1.0))
			mostrar_mensaje("Piedra recuperada: %d/%d. Atrio al %d%%." % [bloques_entregados, META_BLOQUES, int(construccion)])
		else:
			piedra_inicial_entregada = true
			if pacto_decidido and not pacto_aceptado:
				construccion = lerpf(40.0, 85.0, clampf(float(bloques_entregados) / META_BLOQUES, 0.0, 1.0))
			else:
				construccion = maxf(construccion, 40.0)
			mostrar_mensaje("¡Piedra colocada! Atrio al %d%%." % int(construccion))
		Progreso.construccion = int(construccion)
	else:
		mostrar_mensaje("El atrio está al %d%%. Busca la roca al este y usa el PICO." % int(construccion))
	actualizar_interfaz()

func hablar_con_rosa() -> void:
	if comida <= 0:
		comida += 2
		mostrar_mensaje("Doña Rosa te entrega 2 panes para que puedas continuar.")
	if energia < 100.0 or Progreso.vida < 100:
		energia = 100.0
		Progreso.energia = 100
		Progreso.vida = 100
		tiempo_drenaje_vida = 0.0
		aviso_sin_energia = false
		sonar(RUTA_EFECTOS + "descanso.wav", -10.0)
		mostrar_mensaje("Descansaste con Doña Rosa. Vida y energía recuperadas al 100%.")
	if not pacto_decidido:
		mostrar_dialogos([
			{"nombre": "DOÑA ROSA", "texto": "¡Achachay! La noche quiteña está extraña, Cantuña. No te alejes de los faroles y ten cuidado con las sombras.", "actor": "rosa"}
		], "")
		return
	if hablo_con_rosa:
		mostrar_mensaje("Doña Rosa: Descansa cuanto necesites. Vida y energía al 100%.")
		return
	if pacto_aceptado:
		mostrar_dialogos([
			{"nombre": "DOÑA ROSA", "texto": "Cantuña, escucha. Lucifer prometió que todas las piedras estarían colocadas al amanecer.", "actor": "rosa"},
			{"nombre": "CANTUÑA", "texto": "¿Y si falta una sola piedra?", "actor": "cantuna"},
			{"nombre": "DOÑA ROSA", "texto": "Entonces no habrá cumplido su promesa. Primero retira los dos troncos que tapan las cajas, al norte de mi puesto. Luego escucha a Sombra con E.", "actor": "rosa"},
			{"nombre": "DOÑA ROSA", "texto": "Sombra conoce las condiciones del trato. Acércate a él y elige ESCUCHAR A SOMBRA; así sabrás qué piedra debes ocultar.", "actor": "rosa"}
		], "pista_rosa")
	else:
		mostrar_dialogos([
			{"nombre": "DOÑA ROSA", "texto": "Hiciste bien en rechazarlo. Pero, una vez que Lucifer conoce tu nombre, no te deja en paz tan fácilmente.", "actor": "rosa"},
			{"nombre": "CANTUÑA", "texto": "¿Qué puedo hacer si envía a sus criaturas contra el pueblo?", "actor": "cantuna"},
			{"nombre": "DOÑA ROSA", "texto": "Intentarán robar las piedras del atrio. Derrótalas y recupera lo que se lleven. Equipa la ESPADA con 3 y golpea con E.", "actor": "rosa"},
			{"nombre": "DOÑA ROSA", "texto": "Tres golpes las ahuyentan. Si te rodean, toca la campana. ¡Escucha! Ya vienen...", "actor": "rosa"}
		], "rosa_rechazo")

func recoger_provisiones(objeto: Node2D) -> void:
	objeto.hide()
	objeto.remove_from_group("nivel2_interactuable")
	var panes = Progreso.panes_suelo(1 if str(objeto.name).begins_with("ProvisionesExtra") else 2)
	comida += panes
	provisiones_recogidas += 1
	sonar(RUTA_AUDIO + "03_eventos/recurso_obtenido.wav")
	mostrar_mensaje("Obtuviste %d de pan. Total: %d." % [panes, comida])
	actualizar_interfaz()

func alimentar_diablillo(objeto: Node2D) -> void:
	if not pacto_aceptado:
		mostrar_mensaje("Este diablillo no es tu aliado. Equipa la ESPADA si rechazaste el pacto.")
		return
	var indice = int(objeto.get_meta("indice_diablillo", -1))
	if indice < 0 or indice >= diablillos.size():
		return
	var datos: Dictionary = diablillos[indice]
	if comida <= 0:
		mostrar_mensaje("Necesitas conseguir provisiones en los cofres del mercado.")
		return
	if float(datos["energia"]) >= 90.0:
		mostrar_mensaje("%s todavía tiene energía." % str(datos["nombre"]))
		return
	comida -= 1
	if not devolucion_pendiente:
		sospecha = maxf(0.0, sospecha - 6.0)
	datos["energia"] = minf(100.0, float(datos["energia"]) + 55.0)
	diablillos[indice] = datos
	if not diablillos_alimentados.has(indice):
		diablillos_alimentados.append(indice)
		Progreso.diablillos_alimentados = diablillos_alimentados.size()
	sonar(RUTA_EFECTOS + "comer.wav")
	mostrar_mensaje("Alimentaste a %s. Diablillos atendidos: %d/3." % [str(datos["nombre"]), diablillos_alimentados.size()])
	actualizar_interfaz()

func revelar_objetivo_secreto() -> void:
	if pacto_aceptado and hablo_con_rosa and conversacion_escuchada and not piedra_escondida and not cargando_piedra_marcada:
		piedra_marcada.show()
		escondite.get_node("Rotulo").text = "ESCONDITE"

func recoger_piedra_marcada(objeto: Node2D) -> void:
	if not pacto_aceptado:
		mostrar_mensaje("La piedra no es necesaria si rechazaste el pacto.")
		return
	if not hablo_con_rosa:
		mostrar_mensaje("Primero habla con Doña Rosa. Necesitas saber por qué esta piedra es importante.")
		return
	if not conversacion_escuchada:
		mostrar_mensaje("Primero escucha a Sombra con E.")
		return
	if cargando_piedra or cargando_piedra_marcada:
		mostrar_mensaje("Ya llevas un bloque. Primero deja la carga.")
		return
	cargando_piedra_marcada = true
	jugador.cargando = true
	jugador.get_node("Carga").texture = load(RUTA_NUEVOS + "piedra_marcada.png")
	jugador.get_node("Carga").show()
	objeto.hide()
	sospecha = minf(100.0, sospecha + 12.0)
	mostrar_mensaje("Llevas la piedra marcada. Evita que Sombra te descubra.")
	mostrar_dialogos([
		{"nombre": "CANTUÑA", "texto": "Llevaré la piedra a las cajas del oeste, al norte del puesto de Rosa. Debo apagar la linterna con F.", "actor": "cantuna"},
		{"nombre": "CANTUÑA", "texto": "Tocar la campana distrae a Sombra durante 12 segundos. Cuando esté lejos, pulsa E junto a las cajas despejadas.", "actor": "cantuna"}
	], "")

func tocar_campana() -> void:
	if tiempo_campana > 0.0:
		mostrar_mensaje("La campana vuelve a estar lista en %d s." % ceili(tiempo_campana))
		return
	reproductor_campana.play()
	if not pacto_decidido or (not pacto_aceptado and not maldicion_activa):
		mostrar_mensaje("La campana del pueblo.")
		return
	tiempo_campana = 15.0
	if not pacto_aceptado:
		for plaga in plagas:
			if is_instance_valid(plaga) and plaga.visible:
				plaga.set_meta("calma", 12.0)
				plaga.set_meta("tiempo_ataque", 0.0)
		proteccion_pueblo = minf(100.0, proteccion_pueblo + 2.0)
		Progreso.proteccion_pueblo = proteccion_pueblo
		mostrar_mensaje("Los diablillos no soportan ese sonido. ¡Regresan a sus zonas de aparición!")
		actualizar_interfaz()
		return
	if guardia == null or not guardia.visible:
		return
	tiempo_distraccion = 12.0
	if hablo_con_rosa and conversacion_escuchada:
		campana_tocada = true
	mostrar_mensaje("Sombra investiga el sonido. Tienes 12 segundos de distracción.")

func esconder_piedra() -> void:
	if piedra_escondida:
		mostrar_mensaje("La piedra está a salvo entre las cajas. No llames la atención.")
		return
	if not pacto_decidido or not pacto_aceptado or not hablo_con_rosa:
		mostrar_mensaje("Unas cajas antiguas. Entre ellas podría ocultarse algo.")
		return
	if not conversacion_escuchada:
		mostrar_mensaje("Acércate a Sombra, pulsa E y elige ESCUCHAR A SOMBRA.")
		return
	if troncos_retirados < 2:
		mostrar_mensaje("Retira los dos troncos del escondite con el HACHA [2].")
		return
	if devolucion_pendiente:
		mostrar_mensaje("Sombra te vigila: devuelve la piedra a donde la encontraste.")
		return
	if not cargando_piedra_marcada:
		mostrar_mensaje("Primero recoge la piedra marcada al sureste del mapa.")
		return
	if not hablo_con_rosa:
		mostrar_mensaje("Primero habla con Doña Rosa.")
		return
	if tiempo_distraccion <= 0.0 and (sospecha >= 35.0 or guardia.global_position.distance_to(jugador.global_position) < 180.0):
		sospecha = minf(100.0, sospecha + 18.0)
		mostrar_mensaje("Sombra está vigilando. Espera a que se aleje o usa la campana.")
		actualizar_interfaz()
		return
	cargando_piedra_marcada = false
	jugador.cargando = false
	jugador.get_node("Carga").hide()
	piedra_escondida = true
	piedra_marcada.hide()
	escondite.get_node("Rotulo").text = "ESCONDITE"
	Progreso.piedra_escondida = true
	sospecha = maxf(0.0, sospecha - 25.0)
	sonar(RUTA_EFECTOS + "esconder.wav")
	mostrar_mensaje("¡Piedra escondida! Lucifer no sabe que falta una pieza.")
	actualizar_interfaz()

func ahuyentar_plaga(objeto: Node2D) -> void:
	if float(objeto.get_meta("apareciendo",0.0)) > 0.0:
		return
	if pacto_aceptado:
		mostrar_mensaje("Los diablillos están trabajando para ti. No los ataques.")
		return
	if herramienta_actual != "espada":
		mostrar_mensaje("Necesitas la ESPADA. Equípala con 3 y pulsa E cerca del enemigo.")
		return
	if tiempo_golpe > 0.0:
		return
	if energia < Progreso.costo_energia(4.0):
		mostrar_mensaje("No tienes suficiente estamina. Descansa con Doña Rosa.")
		return
	energia -= Progreso.costo_energia(4.0)
	tiempo_golpe = 0.40
	jugador.mostrar_corte(objeto.global_position)
	danar_plaga(objeto, false)

func danar_plaga(objeto: Node2D, por_guardia: bool) -> void:
	if not is_instance_valid(objeto) or not plagas.has(objeto) or float(objeto.get_meta("apareciendo",0.0)) > 0.0:
		return
	CombateVisual.impacto(mapa,objeto.position,"-1",Color("#ffe0a5"),objeto)
	if not por_guardia:
		CombateVisual.hitstop(mapa,0.055)
	var golpes = int(objeto.get_meta("golpes", 0)) + 1
	objeto.set_meta("golpes", golpes)
	objeto.get_node("Resistencia").value = 3 - golpes
	sonar(RUTA_EFECTOS + "espada.wav", -5.0)
	if golpes < 3:
		objeto.get_node("Rotulo").text = "DIABLILLO · %d/3" % (3 - golpes)
		objeto.modulate = Color(1.0, 0.65, 0.65)
		if not por_guardia:
			var direccion = (objeto.global_position - jugador.global_position).normalized()
			objeto.global_position += direccion * 12.0
			mostrar_mensaje("Golpe acertado: %d/3." % golpes)
		return
	objeto.remove_from_group("nivel2_interactuable")
	plagas.erase(objeto)
	interactuables.erase(objeto)
	var lugar_caida: Vector2 = objeto.position
	CombateVisual.desaparecer(objeto)
	plagas_ahuyentadas += 1
	Progreso.enemigos_derrotados += 1
	proteccion_pueblo = minf(100.0, proteccion_pueblo + 3.0)
	Progreso.proteccion_pueblo = proteccion_pueblo
	Progreso.plagas_ahuyentadas = plagas_ahuyentadas
	if tiempo_sonido_diablillo <= 0.0:
		sonar(RUTA_EFECTOS + "diablillos.wav", -24.0)
		tiempo_sonido_diablillo = 3.8
	mostrar_mensaje("¡Diablillo ahuyentado! %d/%d." % [plagas_ahuyentadas, META_PLAGAS])
	if plagas_ahuyentadas in [2, 4, 7]:
		var bloque = crear_objeto("PiedraRobada" + str(plagas_ahuyentadas), lugar_caida, RUTA_OBJETOS + "bloque.png", "piedra_recuperada", "PIEDRA ROBADA", Vector2(1.8, 1.8))
		piedras_recuperadas.append(bloque)
		mostrar_mensaje("¡Soltó una piedra robada! Llévala al atrio.")
	actualizar_interfaz()

func recoger_bloque_extra(objeto: Node2D) -> void:
	if cargando_piedra or cargando_piedra_marcada:
		mostrar_mensaje("Primero entrega la piedra que llevas.")
		return
	cargando_piedra = true
	cargando_bloque_extra = true
	jugador.cargando = true
	jugador.get_node("Carga").texture = load(RUTA_OBJETOS + "bloque.png")
	jugador.get_node("Carga").show()
	objeto.hide()
	objeto.remove_from_group("nivel2_interactuable")
	interactuables.erase(objeto)
	mostrar_mensaje("Lleva el bloque adicional al atrio. Aporta hasta 12% de obra.")

func recoger_piedra_recuperada(objeto: Node2D) -> void:
	if cargando_piedra or cargando_piedra_marcada:
		mostrar_mensaje("Primero lleva el bloque que tienes al atrio.")
		return
	cargando_piedra = true
	cargando_bloque_rechazado = true
	jugador.cargando = true
	jugador.get_node("Carga").texture = load(RUTA_OBJETOS + "bloque.png")
	jugador.get_node("Carga").show()
	objeto.hide()
	objeto.remove_from_group("nivel2_interactuable")
	mostrar_mensaje("Bloque recuperado. Llévalo al atrio.")

func actualizar_trabajadores(delta: float) -> void:
	if not pacto_aceptado:
		return
	tiempo_distraccion = maxf(0.0, tiempo_distraccion - delta)
	tiempo_sonido_obra -= delta
	# Una interrupción cada cierto tiempo, nunca todos a la vez.
	tiempo_ordenes -= delta
	if tiempo_ordenes <= 0.0:
		tiempo_ordenes = 30.0
		for intento in range(4):
			var candidato = (indice_parada + intento) % 4
			if diablillos[candidato]["tarea"] == "obra" and float(diablillos[candidato]["energia"]) > 12.0 and construccion < 85.0:
				diablillos[candidato]["tarea"] = "pausa"
				indice_parada = (candidato + 1) % 4
				mostrar_mensaje("¡%s dejó de trabajar! Acércate y vuelve a darle una orden." % diablillos[candidato]["nombre"])
				sonar(RUTA_EFECTOS + "alerta.wav", -18.0)
				break
	var trabajando = 0
	for i in range(diablillos.size()):
		var datos: Dictionary = diablillos[i]
		var demonio: Node2D = datos["nodo"]
		if not demonio.visible:
			continue
		var resistencia = float(datos["energia"])
		var estado = "TRABAJANDO"
		var destino: Vector2 = demonio.global_position
		var tarea = str(datos["tarea"])
		if i == 5:
			estado = "VIGILANDO"
			if tiempo_distraccion > 0.0:
				estado = "DISTRAÍDO"
				destino = campana.global_position + Vector2(20, -20)
			elif devolucion_pendiente:
				estado = "ESPERANDO"
				destino = punto_devolucion.global_position + Vector2(-50, -35)
			elif sospecha >= 70.0 and not piedra_escondida:
				estado = "¡ALERTA!"
				destino = jugador.global_position
				if demonio.global_position.distance_to(destino) < 32.0:
					destino = demonio.global_position
			else:
				destino = guardia_posicion_original + Vector2(cos(tiempo_animacion * 0.35) * 80.0, sin(tiempo_animacion * 0.35) * 55.0)
			resistencia = maxf(0.0, resistencia - delta * 0.10)
			if hablo_con_rosa and not conversacion_escuchada and estado == "VIGILANDO":
				estado = "¡ESCUCHA CON E!"
		elif tarea == "provisiones":
			# Etapa 0: buscar pan. Etapa 1: entregar una carga real al jugador.
			# No se crea comida si el explorador se queda sin energía antes de recogerla.
			if int(datos["etapa"]) == 0:
				if resistencia <= HAMBRE_EXPLORADOR:
					estado = "HAMBRIENTO"
				else:
					resistencia = maxf(0.0, resistencia - delta * 1.35)
					estado = "EXPLORANDO"
					destino = Vector2(460, 350) if i % 2 == 0 else Vector2(620, 780)
					if demonio.global_position.distance_to(destino) < 20.0:
						datos["viaje"] += delta
						if float(datos["viaje"]) >= 2.0:
							datos["etapa"] = 1
							datos["viaje"] = 0.0
			else:
				# Siempre entrega el pan que ya recogió, incluso si llega hambriento.
				resistencia = maxf(0.0, resistencia - delta * 1.35)
				estado = "REGRESANDO"
				destino = jugador.global_position
				if demonio.global_position.distance_to(jugador.global_position) <= RADIO_ENTREGA_PAN:
					var cantidad = 2 if resistencia >= 70.0 and Progreso.dificultad <= 1 else 1
					comida += cantidad
					provisiones_enviadas += cantidad
					Progreso.comida = comida
					datos["etapa"] = 0
					datos["viaje"] = 0.0
					estado = "HAMBRIENTO" if resistencia <= HAMBRE_EXPLORADOR else "EXPLORANDO"
					destino = demonio.global_position
					sonar(RUTA_AUDIO + "03_eventos/recurso_obtenido.wav", -10.0)
					mostrar_mensaje("%s entregó +%d panes. %s" % [str(datos["nombre"]), cantidad, "Necesita alimento." if resistencia <= HAMBRE_EXPLORADOR else "Volverá a explorar."])
		elif tarea == "pausa":
			estado = "¡SIN ORDEN!"
		elif tarea == "esperar":
			estado = "ESPERANDO ORDEN"
			destino = jugador.global_position + Vector2(-22.0 + float(i % 3) * 22.0, 24.0 + float(i % 2) * 15.0)
		elif resistencia <= 8.0:
			estado = "HAMBRIENTO"
			destino = demonio.global_position
		else:
			trabajando += 1
			resistencia = maxf(0.0, resistencia - delta * 0.96)
			var roca = rocas_trabajo[i % rocas_trabajo.size()]
			var posicion_roca = roca.global_position + Vector2(32.0, 15.0 + 11.0 * (i % 3))
			var posicion_atrio = mapa.get_node("Atrio").global_position + Vector2(-90.0 + 34.0 * i, 70.0)
			if int(datos["etapa"]) == 0:
				estado = "HACIA LA ROCA"
				destino = posicion_roca
				if demonio.global_position.distance_to(destino) < 12.0:
					estado = "PICANDO"
					datos["espera"] += delta
					if tiempo_sonido_obra <= 0.0 and demonio.global_position.distance_to(jugador.global_position) < 230.0:
						reproductor_obra.stream = load(RUTA_AUDIO + "01_interacciones/piedra_pico_0%d.wav" % randi_range(1, 2))
						reproductor_obra.play()
						tiempo_sonido_obra = 1.3
					if float(datos["espera"]) >= 2.0:
						datos["etapa"] = 1
						datos["espera"] = 0.0
			else:
				estado = "TRANSPORTANDO"
				destino = posicion_atrio
				if demonio.global_position.distance_to(destino) < 12.0:
					datos["etapa"] = 0
					datos["espera"] = 0.0
		datos["energia"] = resistencia
		demonio.get_node("Energia").value = resistencia
		demonio.get_node("Estado").text = estado
		var color_estado = Color.WHITE
		if estado == "¡ESCUCHA CON E!":
			color_estado = Color("#ffdc91")
		elif estado == "HAMBRIENTO":
			color_estado = Color("#ed977a")
		elif estado == "EXPLORANDO":
			color_estado = Color("#9ed6d0")
		elif estado == "REGRESANDO":
			color_estado = Color("#e8c77d")
		elif estado == "¡SIN ORDEN!":
			color_estado = Color("#ffae75")
		elif estado == "ESPERANDO ORDEN":
			color_estado = Color("#a9d69c")
		demonio.get_node("Estado").modulate = color_estado
		demonio.modulate = Color(0.7, 0.7, 0.7) if estado == "HAMBRIENTO" else Color.WHITE
		mover_personaje(demonio, destino, 75.0 if i == 5 else (108.0 if estado == "REGRESANDO" else (88.0 if tarea == "provisiones" else 66.0)), delta)
		var dibujo = demonio.get_node_or_null("Sprite2D") as Sprite2D
		if dibujo != null:
			dibujo.position.y = -absf(sin(tiempo_animacion * 9.0 + i)) * 3.0 if estado == "PICANDO" else 0.0
			if estado == "PICANDO":
				dibujo.frame = int(demonio.get_meta("fila", 0)) * 3 + int(tiempo_animacion * 5.0) % 3
		var carga = demonio.get_node_or_null("CargaObra") as Sprite2D
		if carga != null:
			carga.visible = estado == "TRANSPORTANDO"
		diablillos[i] = datos
	var camino_libre = 0.80 if troncos_retirados < 2 else 1.0
	var impulso_obra = 1.08 if pacto_aceptado else 1.0
	construccion = minf(85.0, construccion + delta * float(trabajando) * VELOCIDAD_OBRA * camino_libre * impulso_obra)
	Progreso.construccion = int(construccion)

func actualizar_sospecha(delta: float) -> void:
	if not pacto_decidido:
		return
	if not pacto_aceptado:
		if contar_plagas_activas() == 0 and proteccion_pueblo < 100.0:
			proteccion_pueblo = minf(100.0, proteccion_pueblo + delta * 0.6)
			Progreso.proteccion_pueblo = proteccion_pueblo
		if proteccion_pueblo <= 0.0:
			fallar_defensa()
		return
	if devolucion_pendiente:
		return
	if guardia != null and guardia.visible:
		var distancia = jugador.global_position.distance_to(guardia.global_position)
		var cerca = distancia < (205.0 if luz_linterna.enabled else 150.0)
		var pista = hablo_con_rosa and conversacion_escuchada
		var junto_piedra = pista and piedra_marcada.visible and jugador.global_position.distance_to(piedra_marcada.global_position) < 85.0
		var junto_cajas = pista and not piedra_escondida and jugador.global_position.distance_to(escondite.global_position) < 85.0
		if tiempo_distraccion > 0.0:
			sospecha -= delta * 9.0
		elif cargando_piedra_marcada and cerca:
			sospecha += delta * (17.0 if distancia < 95.0 else 8.0) * (1.25 if luz_linterna.enabled else 1.0)
		elif cerca and (junto_piedra or junto_cajas):
			sospecha += delta * 4.0
		elif cargando_piedra_marcada and luz_linterna.enabled and distancia < 270.0:
			sospecha += delta * 3.0
		else:
			sospecha -= delta * (3.0 if cerca else 5.0)
	sospecha = clampf(sospecha, 0.0, 100.0)
	var alerta_actual = 2 if sospecha >= 70.0 else (1 if sospecha >= 30.0 else 0)
	if alerta_actual > estado_alerta:
		sonar(RUTA_EFECTOS + "alerta.wav", -9.0)
		mostrar_mensaje("¡Sombra te está siguiendo!" if alerta_actual == 2 else "Sombra empieza a sospechar. Aléjate.")
	estado_alerta = alerta_actual
	Progreso.sospecha = sospecha
	if sospecha >= 100.0:
		ser_descubierto()

func actualizar_agotamiento(delta: float) -> void:
	if nivel_terminado:
		return
	if energia > 0.0:
		tiempo_drenaje_vida = 0.0
		aviso_sin_energia = false
		return
	if not aviso_sin_energia:
		mostrar_mensaje("Te quedaste sin energía. Cada segundo perderás vida: come con 4 o descansa con Doña Rosa.")
		aviso_sin_energia = true
	tiempo_drenaje_vida += delta
	if tiempo_drenaje_vida >= 1.0:
		var segundos = floori(tiempo_drenaje_vida)
		tiempo_drenaje_vida -= float(segundos)
		Progreso.vida = maxi(0, Progreso.vida - segundos * 3)
		if Progreso.vida <= 0:
			fallar_por_agotamiento()

func fallar_por_agotamiento() -> void:
	if nivel_terminado:
		return
	nivel_terminado = true
	modal = true
	jugador.bloqueado = true
	actualizar_interfaz()
	panel_final.show()
	etiqueta_final.text = "CANTUÑA HA CAÍDO"
	detalle_final.text = "Cantuña se ha quedado sin fuerzas. Puedes volver al menú principal."

func fallar_defensa() -> void:
	if nivel_terminado:
		return
	nivel_terminado = true
	modal = true
	jugador.bloqueado = true
	actualizar_interfaz()
	panel_final.show()
	etiqueta_final.text = "EL PUEBLO HA CAÍDO"
	detalle_final.text = "La protección del pueblo llegó al 0%. Puedes volver al menú principal."

func ser_descubierto() -> void:
	sonar(RUTA_EFECTOS + "alerta.wav")
	if pacto_aceptado and cargando_piedra_marcada:
		devolucion_pendiente = true
		punto_devolucion.show()
		sospecha = 100.0
		crear_diablillo_burbuja("¡Cantuña! Deja esa piedra donde la encontraste. Yo me encargaré de ella.")
	else:
		sospecha = 48.0
		mostrar_mensaje("Sombra está alerta. Aléjate de las cajas y de la piedra.")
	Progreso.sospecha = sospecha

func mover_personaje(nodo: Node2D, destino: Vector2, rapidez: float, delta: float) -> void:
	var direccion = destino - nodo.global_position
	var sprite = nodo.get_node_or_null("Sprite2D") as Sprite2D
	if direccion.length() > 5.0:
		var fila = 0
		if absf(direccion.x) > absf(direccion.y):
			fila = 1 if direccion.x < 0.0 else 2
		elif direccion.y < 0.0:
			fila = 3
		nodo.set_meta("fila", fila)
		nodo.global_position = nodo.global_position.move_toward(destino, rapidez * delta)
		if sprite != null:
			sprite.frame = fila * 3 + 1 + int(tiempo_animacion * 6.0) % 2
	elif sprite != null:
		sprite.frame = int(nodo.get_meta("fila", 0)) * 3

func actualizar_indicador() -> void:
	objetivo_actual = buscar_objetivo()
	if objetivo_actual == null or modal:
		indicador.hide()
		return
	var posicion = get_viewport().get_canvas_transform() * objetivo_actual.global_position
	indicador.position = Vector2(clampf(posicion.x - 75.0, 4.0, 710.0), clampf(posicion.y - 70.0, 30.0, 570.0))
	indicador_texto.text = "[E] " + texto_interaccion(objetivo_actual)
	indicador.show()

func buscar_objetivo() -> Node2D:
	var mas_cercano: Node2D = null
	var distancia_minima = 76.0
	var rosa = mapa.get_node_or_null("Rosa") as Node2D
	if devolucion_pendiente and punto_devolucion.visible and jugador.global_position.distance_to(punto_devolucion.global_position) < 82.0:
		return punto_devolucion
	if pacto_decidido and rosa != null and jugador.global_position.distance_to(rosa.global_position) < 65.0:
		return rosa
	for objeto in interactuables:
		if not is_instance_valid(objeto) or not objeto.is_visible_in_tree():
			continue
		var distancia = jugador.global_position.distance_to(objeto.global_position)
		if distancia < distancia_minima:
			distancia_minima = distancia
			mas_cercano = objeto
	return mas_cercano

func texto_interaccion(objeto: Node2D) -> String:
	if str(objeto.get_meta("tipo_nivel2", "")) == "diablillo":
		if int(objeto.get_meta("indice_diablillo", -1)) == 5 and hablo_con_rosa and not conversacion_escuchada:
			return "ESCUCHAR"
		return "DAR ORDEN"
	match str(objeto.get_meta("tipo_nivel2", "")):
		"piedra_inicial":
			return "PICAR"
		"atrio":
			return "ATRIO"
		"rosa":
			if pacto_decidido and not hablo_con_rosa:
				return "HABLAR"
			return "DESCANSAR" if energia < 100.0 or Progreso.vida < 100 else "HABLAR"
		"cofre":
			return "ABRIR COFRE"
		"vecino":
			return "HABLAR"
		"provisiones":
			return "RECOGER PAN"
		"diablillo":
			return "ALIMENTAR"
		"piedra_marcada":
			return "RECOGER PIEDRA"
		"campana":
			return "TOCAR CAMPANA"
		"escondite":
			return "ESCONDER" if pacto_aceptado and hablo_con_rosa and conversacion_escuchada and not piedra_escondida else "EXAMINAR"
		"plaga":
			return "ATACAR"
		"tronco":
			return "CORTAR"
		"roca_bloqueo":
			return "PICAR ROCA"
		"devolver_piedra":
			return "DEVOLVER"
		"bloque_extra", "piedra_recuperada":
			return "RECOGER BLOQUE"
	return "INTERACTUAR"

func actualizar_interfaz() -> void:
	if etiqueta_hora == null:
		return
	jugador.mostrar_equipo(herramienta_actual)
	barra_vida.value = Progreso.vida
	barra_energia.value = energia
	# La segunda estrella solo progresa con las tareas del nivel 2.
	var puntos = 10.0 * float(piedra_inicial_entregada) + 5.0 * float(tronco_inicial_retirado) + 5.0 * float(provisiones_recogidas > 0)
	if pacto_decidido:
		# La decisión desbloquea un mínimo del 20%, aunque se hayan omitido tareas previas.
		puntos = 20.0 + 10.0 * float(hablo_con_rosa) + 10.0 * clampf(float(troncos_retirados)/2.0,0.0,1.0)
		if pacto_aceptado:
			puntos += 15.0 * clampf(float(diablillos_alimentados.size())/3.0,0.0,1.0)
			puntos += 25.0 * clampf((construccion-40.0)/45.0,0.0,1.0)
			puntos += 10.0 * float(conversacion_escuchada) + 10.0 * float(piedra_escondida)
		else:
			puntos += 30.0 * clampf(float(plagas_ahuyentadas)/float(META_PLAGAS),0.0,1.0)
			puntos += 30.0 * clampf(float(bloques_entregados)/float(META_BLOQUES),0.0,1.0)
	experiencia_nivel = maxf(experiencia_nivel,minf(99.0,puntos))
	Progreso.experiencia = int(experiencia_nivel)
	barra_experiencia.value = experiencia_nivel
	alerta_vida.actualizar_estrellas(experiencia_nivel)
	barra_construccion.value = roundi(construccion)
	var piedras_visibles = 3 + (1 if piedra_inicial_entregada else 0) + bloques_entregados
	if pacto_aceptado:
		piedras_visibles = clampi(4 + floori((construccion - 40.0) / 11.0), 4, 8)
	AtrioVisual.actualizar(mapa, 8 if construccion >= 85.0 else piedras_visibles)
	var valor_alerta = sospecha if pacto_aceptado or not pacto_decidido else proteccion_pueblo
	barra_sospecha.value = valor_alerta
	if pacto_decidido and not pacto_aceptado:
		etiqueta_sospecha.text = "PROTECCIÓN DEL PUEBLO"
		if proteccion_pueblo >= 70.0:
			relleno_sospecha.bg_color = Color("#6c9a6b")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#a9d19a"))
		elif proteccion_pueblo >= 35.0:
			relleno_sospecha.bg_color = Color("#d2a14d")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#e9c77d"))
		else:
			relleno_sospecha.bg_color = Color("#c75e55")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#f1a39a"))
	else:
		etiqueta_sospecha.text = "SOSPECHA"
		if sospecha < 30.0:
			relleno_sospecha.bg_color = Color("#6c9a6b")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#a9d19a"))
		elif sospecha < 70.0:
			relleno_sospecha.bg_color = Color("#d2a14d")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#e9c77d"))
		else:
			relleno_sospecha.bg_color = Color("#c75e55")
			etiqueta_sospecha.add_theme_color_override("font_color", Color("#f1a39a"))
	var estado = "PUEBLO PROTEGIDO" if proteccion_pueblo >= 70.0 else ("ZONA BAJO ATAQUE" if proteccion_pueblo >= 35.0 else "¡PROTECCIÓN CRÍTICA!")
	if pacto_decidido and not pacto_aceptado and not zona_en_riesgo.is_empty():
		estado = "AMENAZA: " + zona_en_riesgo.to_upper()
	if pacto_aceptado or not pacto_decidido:
		estado = "TRANQUILO" if sospecha < 30.0 else ("VIGILANCIA" if sospecha < 70.0 else "¡ALERTA!")
	if devolucion_pendiente:
		estado = "DEVUELVE LA PIEDRA"
	elif tiempo_distraccion > 0.0:
		estado = "DISTRACCIÓN: %d s" % ceili(tiempo_distraccion)
	elif tiempo_campana > 0.0:
		estado += " · CAMPANA %d s" % ceili(tiempo_campana)
	etiqueta_alerta_estado.text = estado
	var alerta_roja = (pacto_aceptado and sospecha >= 70.0) or (pacto_decidido and not pacto_aceptado and proteccion_pueblo < 35.0)
	etiqueta_alerta_estado.modulate = Color("#e6b095") if alerta_roja else Color.WHITE
	etiqueta_comida.text = "PAN: %d" % comida
	etiqueta_herramienta.text = "HERRAMIENTA: " + herramienta_actual.to_upper()
	mapa.get_node("Atrio/Construccion").value = roundi(construccion)
	mapa.get_node("Atrio/ProgresoTexto").text = "OBRA: %d%%" % roundi(construccion)

	acomodar_misiones()
	var texto = ""
	if not pacto_decidido:
		texto += objetivo("1. CONTINUAR LA OBRA", piedra_inicial_entregada and tronco_inicial_retirado)
		if not piedra_inicial_entregada:
			texto += "   Lleva un bloque al atrio\n"
		if not tronco_inicial_retirado:
			texto += "   Retira el tronco\n"
		texto += objetivo("2. EXPLORAR EL PUEBLO", provisiones_recogidas > 0)
		if provisiones_recogidas == 0:
			texto += "   Busca provisiones y faroles\n"
		texto += objetivo("3. CONTINÚA LA VIGILIA" if not lucifer_aparecio else "3. ESCUCHA AL DESCONOCIDO", lucifer_aparecio)
	elif pacto_aceptado:
		texto += objetivo("1. HABLAR CON DOÑA ROSA", hablo_con_rosa)
		if not hablo_con_rosa:
			texto += "[color=#f0d49c]   Ve al puesto de flores[/color]\n"
		texto += objetivo("2. DESPEJAR LAS CAJAS", troncos_retirados >= 2)
		if troncos_retirados < 2:
			texto += "   HACHA: %d/2 troncos\n" % troncos_retirados
		var sin_orden = 0
		for datos in diablillos:
			if datos["tarea"] == "pausa":
				sin_orden += 1
		if sin_orden > 0 and construccion < 85.0:
			texto += "[color=#ffae75]¡REORDENA A %d![/color]\n" % sin_orden
		texto += objetivo("3. LOS SEIS SERVIDORES", diablillos_alimentados.size() >= 3 and construccion >= 85.0)
		if diablillos_alimentados.size() < 3:
			texto += "   Alimenta a 3: %d/3\n" % diablillos_alimentados.size()
		if construccion < 85.0:
			texto += "   Construye hasta el 85%\n"
			if cargando_bloque_extra:
				texto += "   Lleva el bloque al atrio\n"
		if hablo_con_rosa:
			texto += objetivo("4. EL ENGAÑO", piedra_escondida)
			if not conversacion_escuchada:
				texto += "[color=#f0d49c][b]   ¡ESCUCHA A SOMBRA [E]![/b][/color]\n"
			elif devolucion_pendiente:
				texto += "[color=#f4a98d]   Devuelve la piedra[/color]\n"
			elif not piedra_escondida:
				texto += "   Lleva la piedra a las cajas (oeste)\n" if cargando_piedra_marcada else "   Busca la piedra (sureste)\n"
		else:
			texto += "4. OBJETIVO POR DESCUBRIR\n"
	else:
		texto += objetivo("1. HABLAR CON DOÑA ROSA", hablo_con_rosa)
		if not hablo_con_rosa:
			texto += "[color=#f0d49c]   Ve al puesto de flores[/color]\n"
		if not hablo_con_rosa:
			texto += "2. OBJETIVO POR DESCUBRIR\n"
			if etiqueta_objetivos.text != texto:
				etiqueta_objetivos.text = texto
			actualizar_inventario()
			return
		texto += objetivo("2. PROTEGER EL PUEBLO", plagas_ahuyentadas >= META_PLAGAS and troncos_retirados >= 2)
		if plagas_ahuyentadas < META_PLAGAS:
			texto += "   Ahuyenta: %d/%d\n" % [plagas_ahuyentadas, META_PLAGAS]
		if troncos_retirados < 2:
			texto += "   Retira troncos: %d/2\n" % troncos_retirados
		texto += objetivo("3. RECUPERAR MATERIALES", bloques_entregados >= META_BLOQUES and construccion >= 85.0)
		if bloques_entregados < META_BLOQUES:
			texto += "   Lleva bloques: %d/%d\n" % [bloques_entregados, META_BLOQUES]
	if etiqueta_objetivos.text != texto:
		etiqueta_objetivos.text = texto
	actualizar_inventario()

func objetivo(texto: String, completo: bool) -> String:
	if completo:
		return "[color=#a8d699][s]" + texto + "[/s][/color]\n"
	return texto + "\n"

func mostrar_pista_contextual() -> void:
	if modal or nivel_terminado:
		return
	if not lucifer_aparecio:
		if not tronco_inicial_retirado:
			mostrar_mensaje("Pista: despeja el tronco con el HACHA [2] y E.")
		elif not piedra_inicial_entregada:
			mostrar_mensaje("Pista: extrae un bloque con el PICO [1] y llévalo al atrio.")
		else:
			mostrar_mensaje("Pista: explora el pueblo y reúne pan. Usa F para la linterna.")
	elif not pacto_decidido:
		mostrar_mensaje("Pista: habla con el desconocido y escucha sus condiciones.")
	elif not hablo_con_rosa:
		mostrar_mensaje("Pista: habla con Doña Rosa junto al puesto de flores, al suroeste del pueblo.")
	elif pacto_aceptado and troncos_retirados < 2:
		mostrar_mensaje("Pista: usa el HACHA [2] para quitar los dos troncos que tapan las cajas del oeste.")
	elif pacto_aceptado and not conversacion_escuchada:
		mostrar_mensaje("Pista: acércate a Sombra y pulsa E para escuchar la conversación antes de esconder la piedra.")
	elif pacto_aceptado and conversacion_escuchada and not cargando_piedra_marcada and not piedra_escondida:
		mostrar_mensaje("Pista: busca la piedra marcada al sureste. Después apaga la linterna con F y llévala a las cajas del oeste.")
	elif pacto_aceptado and cargando_piedra_marcada:
		mostrar_mensaje("Pista: toca la campana si hace falta distraer a Sombra y oculta la piedra en las cajas del oeste.")
	elif pacto_aceptado and diablillos_alimentados.size() < 3:
		mostrar_mensaje("Pista: alimenta a 3 diablillos y deja que Humo siga buscando provisiones automáticamente.")
	elif not pacto_aceptado and plagas_ahuyentadas < META_PLAGAS:
		mostrar_mensaje("Pista: equipa la ESPADA [3] y ahuyenta a los diablillos que atacan al pueblo.")
	elif construccion < 85.0:
		if pacto_aceptado and cargando_bloque_extra:
			mostrar_mensaje("Pista: entrega el bloque adicional en el atrio con E.")
		elif pacto_aceptado and is_instance_valid(bloque_extra) and bloque_extra.visible:
			mostrar_mensaje("Pista: recoge el bloque que dejó la roca y llévalo al atrio.")
		elif pacto_aceptado and is_instance_valid(roca_bloqueo) and roca_bloqueo.visible:
			mostrar_mensaje("Pista: pica la roca del camino central para obtener un bloque extra.")
		else:
			mostrar_mensaje("Pista: el atrio aún no llega al 85%. Lleva piedras o deja trabajar a los diablillos.")

func mostrar_mensaje(texto: String) -> void:
	mensaje_texto.text = texto
	mensaje_fondo.show()
	mensaje_fondo.modulate.a = 1.0
	mensaje_texto.modulate.a = 1.0
	tiempo_mensaje = 3.2

func comprobar_fin_nivel() -> void:
	if nivel_terminado or not pacto_decidido:
		return
	if adelantando_reloj:
		return
	if pacto_aceptado:
		if construccion >= 85.0 and diablillos_alimentados.size() >= 3 and hablo_con_rosa and conversacion_escuchada and piedra_escondida and troncos_retirados >= 2:
			iniciar_adelanto_reloj()
	else:
		if plagas_ahuyentadas >= META_PLAGAS and bloques_entregados >= META_BLOQUES and hablo_con_rosa and troncos_retirados >= 2 and construccion >= 85.0:
			iniciar_adelanto_reloj()

func iniciar_adelanto_reloj() -> void:
	if hora_actual >= HORA_FIN:
		finalizar_nivel()
		return
	adelantando_reloj = true
	tiempo_adelanto = 0.0
	hora_antes_adelanto = hora_actual
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	mostrar_mensaje("¡Objetivos completados! El tiempo avanza hasta las 02:00.")

func actualizar_adelanto_reloj(delta: float) -> void:
	# Durante el salto de tiempo no hay ataques ni gasto de energía.
	tiempo_adelanto = minf(2.0, tiempo_adelanto + delta)
	hora_actual = roundi(lerpf(float(hora_antes_adelanto), float(HORA_FIN), tiempo_adelanto / 2.0))
	Progreso.hora_ficticia = hora_actual
	etiqueta_hora.text = "HORA %02d:%02d  |  TIEMPO AVANZANDO" % [floori(hora_actual / 60.0) % 24, hora_actual % 60]
	if tiempo_adelanto >= 2.0:
		adelantando_reloj = false
		tiempo_transcurrido = DURACION_REAL
		finalizar_nivel()

func finalizar_nivel() -> void:
	hora_actual = HORA_FIN
	etiqueta_hora.text = "HORA 02:00  |  MADRUGADA"
	indicador.hide()
	mensaje_fondo.hide()
	actualizar_interfaz()
	experiencia_nivel = 100.0
	barra_experiencia.value = 100.0
	alerta_vida.actualizar_estrellas(100.0)
	Progreso.experiencia = 100
	nivel_terminado = true
	modal = true
	jugador.bloqueado = true
	hora_actual = HORA_FIN
	Progreso.hora_ficticia = HORA_FIN
	Progreso.herramienta_equipada = herramienta_actual
	Progreso.construccion = int(construccion)
	Progreso.energia = int(energia)
	Progreso.vida = clampi(Progreso.vida, 0, 100)
	Progreso.proteccion_pueblo = proteccion_pueblo
	Progreso.comida = comida
	Progreso.sospecha = sospecha
	Progreso.piedra_escondida = piedra_escondida
	Progreso.pacto_aceptado = pacto_aceptado
	Progreso.diablillos_alimentados = diablillos_alimentados.size()
	Progreso.conversacion_escuchada = conversacion_escuchada
	Progreso.nivel2_completado = true
	nivel2_ganado = true
	boton_volver.text = "IR AL NIVEL 3"
	sonar(RUTA_AUDIO + "03_eventos/mision_completada.wav")
	etiqueta_final.text = "NIVEL 2 COMPLETADO\n" + ("EL PACTO SIGUE EN PIE" if pacto_aceptado else "RECHAZASTE EL PACTO")
	await despedir_diablillos()
	panel_final.show()

func despedir_diablillos() -> void:
	# Los enemigos se congelan porque nivel_terminado ya es true.
	var visibles: Array[Node2D] = []
	for datos in diablillos:
		var n = datos["nodo"] as Node2D
		if is_instance_valid(n) and n.visible:
			visibles.append(n)
	for n in plagas:
		if is_instance_valid(n) and n.visible:
			visibles.append(n)
	if visibles.is_empty():
		return
	# Muestra al menos una desaparición en cámara antes del cierre.
	var cercano = visibles[0]
	for n in visibles:
		if n.global_position.distance_to(jugador.global_position) < cercano.global_position.distance_to(jugador.global_position):
			cercano = n
	var plano = create_tween()
	plano.tween_property(camara,"position",cercano.global_position-jugador.global_position+Vector2(144.0/camara.zoom.x,0),0.65)
	await plano.finished
	# El sonido de humo se reproduce una vez por grupo.
	for n in visibles:
		if is_instance_valid(n):
			CombateVisual.humo(n,0.85,false)
	await get_tree().create_timer(0.95,false).timeout
	var regreso = create_tween()
	regreso.tween_property(camara,"position",Vector2(144.0/camara.zoom.x,0),0.45)
	await regreso.finished

# La victoria solo permite avanzar; una derrota termina la partida.
func continuar_o_menu() -> void:
	if nivel2_ganado:
		Progreso.cofres_abiertos.clear()
		get_tree().change_scene_to_file("res://nivel_3/escenas/nivel_3.tscn")
	else:
		get_tree().change_scene_to_file("res://comun/menu.tscn")

func _unhandled_key_input(event) -> void:
	if float(mapa.get_meta("hitstop",0.0)) > 0.0:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if dialogo_activo:
		if event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			avanzar_dialogo()
			return
		return
	if event.keycode == KEY_E:
		if modal:
			return
		objetivo_actual = buscar_objetivo()
		if is_instance_valid(objetivo_actual) and objetivo_actual.is_visible_in_tree():
			interactuar(objetivo_actual)
			return
		mostrar_mensaje("Acércate a un objeto o enemigo que tenga el indicador [E].")
		return
	if modal:
		return
	if event.keycode == KEY_SHIFT:
		usar_dash()
		return
	if event.keycode == KEY_1:
		equipar_herramienta("pico")
	elif event.keycode == KEY_2:
		equipar_herramienta("hacha")
	elif event.keycode == KEY_3:
		equipar_herramienta("espada")
	elif event.keycode == KEY_4:
		comer()
	elif event.keycode == KEY_F:
		luz_linterna.enabled = not luz_linterna.enabled
		sonar(RUTA_EFECTOS + "linterna.wav")
		mostrar_mensaje("Linterna " + ("encendida" if luz_linterna.enabled else "apagada") + ".")

func equipar_herramienta(nombre: String) -> void:
	if not Progreso.herramientas.has(nombre):
		mostrar_mensaje("Todavía no tienes el %s." % nombre.to_upper())
		return
	if herramienta_actual != nombre:
		var archivo = "desenvainar.wav" if nombre == "espada" else "equipar_" + nombre + ".wav"
		sonar(RUTA_EFECTOS + archivo, -10.0)
	herramienta_actual = nombre
	Progreso.herramienta_equipada = nombre
	var calidad = int(Progreso.calidades.get(nombre, 100))
	mostrar_mensaje("%s · %s · %d%%" % [nombre.to_upper(), Progreso.calidad_texto(calidad), calidad])
	actualizar_interfaz()

func comer() -> void:
	if comida <= 0:
		mostrar_mensaje("No tienes pan. Busca provisiones cerca del mercado.")
		return
	if energia >= 100.0 and Progreso.vida >= 100:
		mostrar_mensaje("Tu vida y energía están completas.")
		return
	comida -= 1
	sonar(RUTA_EFECTOS + "comer.wav")
	energia = minf(100.0, energia + 35.0)
	Progreso.vida = mini(100, Progreso.vida + 18)
	Progreso.energia = int(energia)
	tiempo_drenaje_vida = 0.0
	aviso_sin_energia = false
	mostrar_mensaje("Recuperaste energía y 18 puntos de vida.")
	actualizar_interfaz()

# PRESENTACIÓN: comparte los rótulos e iconos originales del nivel 1.
func crear_rotulo_pixel(padre: Control, texto: String, posicion: Vector2, tamano: Vector2) -> Label:
	var rotulo = Label.new()
	rotulo.set_script(preload("res://nivel_1/scripts/rotulo_pixel.gd"))
	rotulo.text = texto
	rotulo.position = posicion
	rotulo.size = tamano
	rotulo.add_theme_color_override("font_color", Color(1, 1, 1, 0))
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	padre.add_child(rotulo)
	return rotulo

func crear_icono_hud(nombre: String, y: float) -> void:
	var icono = TextureRect.new()
	icono.texture = load("res://nivel_1/assets/ui/" + nombre + ".png")
	icono.position = Vector2(16, y + 2)
	icono.size = Vector2(14, 14)
	icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel_lateral.add_child(icono)

func actualizar_vision(delta: float) -> void:
	if camara == null:
		return
	var destino = 1.0 if luz_linterna.enabled else 1.09
	var zoom_actual = move_toward(camara.zoom.x, destino, delta * 0.25)
	camara.zoom = Vector2.ONE * zoom_actual
	var destino_camara = Vector2(144.0 / zoom_actual, 0.0)
	if dialogo_activo and is_instance_valid(actor_dialogo_actual):
		destino_camara += actor_dialogo_actual.global_position - jugador.global_position + Vector2(0,105.0/zoom_actual)
	camara.position = camara.position.lerp(destino_camara, minf(1.0,delta*7.0))
	if dialogo_activo:
		ubicar_burbuja()

# MENÚ DE ÓRDENES: trabajar, explorar y alimentar. Humo explora automáticamente.
func boton_menu(padre: Control, texto: String, posicion: Vector2, tamano: Vector2, accion: Callable) -> Button:
	var boton = Button.new()
	boton.text = texto
	boton.position = posicion
	boton.size = tamano
	boton.focus_mode = Control.FOCUS_NONE
	boton.add_theme_font_size_override("font_size", 15)
	boton.add_theme_stylebox_override("normal", estilo(Color("#3b3126"), Color("#987546")))
	boton.add_theme_stylebox_override("hover", estilo(Color("#54432e"), Color("#e7bb73")))
	boton.pressed.connect(accion)
	padre.add_child(boton)
	return boton

func crear_panel_orden() -> void:
	panel_orden = Panel.new()
	panel_orden.position = Vector2(222, 145)
	panel_orden.size = Vector2(420, 302)
	panel_orden.add_theme_stylebox_override("panel", estilo(Color("#29271f"), Color("#c6a36a")))
	interfaz.add_child(panel_orden)
	titulo_orden = crear_etiqueta(panel_orden, "TRABAJADOR", Vector2(16, 12), Vector2(388, 26), 20, Color("#f0d49c"))
	detalle_orden = crear_etiqueta(panel_orden, "", Vector2(16, 45), Vector2(388, 46), 14, Color("#e8e0ce"))
	detalle_orden.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	botones_orden.append(boton_menu(panel_orden, "ALIMENTAR (+55 AGUANTE)", Vector2(16, 96), Vector2(388, 40), ejecutar_orden.bind("alimentar")))
	botones_orden.append(boton_menu(panel_orden, "TRABAJAR EN EL ATRIO", Vector2(16, 140), Vector2(388, 40), ejecutar_orden.bind("obra")))
	botones_orden.append(boton_menu(panel_orden, "BUSCAR PROVISIONES", Vector2(16, 184), Vector2(388, 40), ejecutar_orden.bind("provisiones")))
	botones_orden.append(boton_menu(panel_orden, "ESCUCHAR A SOMBRA", Vector2(16, 140), Vector2(388, 40), ejecutar_orden.bind("escuchar")))
	boton_menu(panel_orden, "VOLVER", Vector2(16, 250), Vector2(388, 40), cerrar_orden)
	panel_orden.hide()

func abrir_orden(objeto: Node2D) -> void:
	trabajador_elegido = int(objeto.get_meta("indice_diablillo", -1))
	if trabajador_elegido < 0 or trabajador_elegido >= diablillos.size():
		return
	var datos = diablillos[trabajador_elegido]
	var vigilante = trabajador_elegido == 5
	titulo_orden.text = str(datos["nombre"]) + (" / EXPLORADOR" if trabajador_elegido == EXPLORADOR_FIJO else "")
	var nodo_trabajador: Node2D = datos["nodo"]
	var estado_actual = str(nodo_trabajador.get_node("Estado").text)
	detalle_orden.text = "Aguante: %d%% · Pan: %d\nExploradores: %d/2 · Estado: %s" % [int(datos["energia"]), comida, contar_exploradores(), estado_actual]
	botones_orden[1].visible = not vigilante and trabajador_elegido != EXPLORADOR_FIJO
	botones_orden[2].visible = not vigilante and trabajador_elegido != EXPLORADOR_FIJO
	botones_orden[3].visible = vigilante and not conversacion_escuchada
	botones_orden[3].disabled = not hablo_con_rosa
	botones_orden[2].disabled = not puede_explorar(trabajador_elegido) or str(datos["tarea"]) == "provisiones"
	botones_orden[0].disabled = comida <= 0 or float(datos["energia"]) >= 90.0
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	panel_orden.show()

func cerrar_orden() -> void:
	panel_orden.hide()
	modal = false
	jugador.bloqueado = false

func contar_exploradores() -> int:
	var total = 0
	for datos in diablillos:
		if datos["tarea"] == "provisiones":
			total += 1
	return total

func puede_explorar(indice: int) -> bool:
	if indice == 5:
		return false
	if indice == EXPLORADOR_FIJO or diablillos[indice]["tarea"] == "provisiones":
		return true
	for i in range(4):
		if diablillos[i]["tarea"] == "provisiones":
			return false
	return true

func ejecutar_orden(orden: String) -> void:
	var indice = trabajador_elegido
	cerrar_orden()
	if indice < 0 or indice >= diablillos.size():
		return
	var datos = diablillos[indice]
	if orden == "alimentar":
		alimentar_diablillo(datos["nodo"])
		return
	if orden == "escuchar":
		if not hablo_con_rosa:
			mostrar_mensaje("Primero habla con Doña Rosa.")
			return
		mostrar_dialogos([
			{"nombre": "SOMBRA", "texto": "El amo dijo que no debe faltar ni una sola piedra cuando salga el sol.", "actor": "diablillo"},
			{"nombre": "CHISPA", "texto": "Si falta una piedra, el pacto no se cumple. La piedra marcada está al sureste del pueblo.", "actor": "chispa"}
		], "pista_diablillos")
		return
	if indice == 5:
		return
	if indice == EXPLORADOR_FIJO:
		mostrar_mensaje("Humo explora automáticamente. Solo se detiene si tiene hambre.")
		return
	if orden == "provisiones":
		if not puede_explorar(indice):
			mostrar_mensaje("Humo tiene una plaza reservada; solo otro diablillo puede explorar.")
			return
		if float(datos["energia"]) < 35.0:
			mostrar_mensaje("No tiene aguante suficiente. Aliméntalo antes de explorar.")
			return
	datos["tarea"] = orden
	datos["etapa"] = 0
	datos["espera"] = 0.0
	datos["viaje"] = 0.0
	mostrar_mensaje("%s: orden recibida. %s." % [datos["nombre"], "Buscaré provisiones" if orden == "provisiones" else ("Volveré al atrio" if orden == "obra" else "Me detendré")])

# Las preguntas son opcionales; puedes revisar las condiciones antes de decidir.
func crear_panel_preguntas() -> void:
	panel_preguntas = Panel.new()
	panel_preguntas.position = Vector2(182, 125)
	panel_preguntas.size = Vector2(500, 340)
	panel_preguntas.add_theme_stylebox_override("panel", estilo(Color("#29221f"), Color("#c75f58")))
	interfaz.add_child(panel_preguntas)
	crear_etiqueta(panel_preguntas, "CANTUÑA · ¿QUÉ DESEAS PREGUNTAR?", Vector2(18, 13), Vector2(464, 34), 19, Color("#f0d49c"))
	botones_preguntas["tiempo"] = boton_menu(panel_preguntas, "¿Cuánto tiempo queda?", Vector2(18, 58), Vector2(464, 50), preguntar.bind("tiempo"))
	botones_preguntas["alma"] = boton_menu(panel_preguntas, "¿Qué significa entregar mi alma?", Vector2(18, 116), Vector2(464, 50), preguntar.bind("alma"))
	botones_preguntas["servidores"] = boton_menu(panel_preguntas, "¿Quiénes trabajarán para mí?", Vector2(18, 174), Vector2(464, 50), preguntar.bind("servidores"))
	boton_menu(panel_preguntas, "YA ENTENDÍ · DECIDIR", Vector2(18, 250), Vector2(464, 52), terminar_preguntas)
	panel_preguntas.hide()

func mostrar_preguntas() -> void:
	for tema in preguntas_vistas:
		var b = botones_preguntas.get(tema) as Button
		if b != null:
			b.add_theme_stylebox_override("normal", estilo(Color("#29241e"), Color("#61513c")))
			b.add_theme_stylebox_override("hover", estilo(Color("#342c22"), Color("#897654")))
			b.add_theme_color_override("font_color", Color("#a69a87"))
	modal = true
	jugador.bloqueado = true
	panel_preguntas.show()

func preguntar(tema: String) -> void:
	preguntas_vistas[tema] = true
	panel_preguntas.hide()
	var pregunta = ""
	var respuesta = ""
	match tema:
		"tiempo":
			pregunta = "¿Cuánto tiempo me queda?"
			respuesta = "Hasta las seis. Mis servidores no descansarán mientras tengan energía."
		"alma":
			pregunta = "¿Qué significa entregar mi alma?"
			respuesta = "Si mi parte del trato se cumple y termino todo el atrio antes de las seis, te cobraré tu alma. Ese es el precio."
		"servidores":
			pregunta = "¿Quiénes serán tus servidores?"
			respuesta = "Seis diablillos. Puedes dirigir a cinco y alimentarlos. Sombra supervisará que nadie interfiera con la obra."
	mostrar_dialogos([
		{"nombre": "CANTUÑA", "texto": pregunta, "actor": "cantuna"},
		{"nombre": "LUCIFER", "texto": respuesta, "actor": "lucifer"}
	], "preguntar_pacto")

func terminar_preguntas() -> void:
	panel_preguntas.hide()
	mostrar_eleccion()

# Obstáculos que vuelven con la aparición de Lucifer. Se reutilizan los troncos del nivel 1.
func crear_tronco(nombre: String, posicion: Vector2, es_maldicion: bool) -> Node2D:
	var tronco = crear_objeto(nombre, posicion, RUTA_OBJETOS + "tronco.png", "tronco", "TRONCO · 3/3", Vector2(2, 2))
	tronco.set_meta("golpes", 0)
	tronco.set_meta("maldicion", es_maldicion)
	var cuerpo = StaticBody2D.new()
	var colision = CollisionShape2D.new()
	var forma = RectangleShape2D.new()
	forma.size = Vector2(54, 28)
	colision.shape = forma
	cuerpo.name = "Obstaculo"
	colision.name = "CollisionShape2D"
	cuerpo.add_child(colision)
	tronco.add_child(cuerpo)
	return tronco

func activar_obstaculos() -> void:
	if not troncos_nuevos.is_empty():
		return
	# La maldición vuelve a bloquear el camino que el jugador había limpiado.
	tronco_inicial.hide()
	tronco_inicial.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
	var posiciones = [escondite.position + Vector2(-42, 32), escondite.position + Vector2(42, 32)] if pacto_aceptado else [Vector2(800, 555), Vector2(1040, 700)]
	for i in range(2):
		var posicion: Vector2 = posiciones[i]
		# Evita materializar un obstáculo encima del protagonista.
		if jugador.global_position.distance_to(posicion) < 60.0:
			posicion += Vector2(65, 35)
		var tronco = crear_tronco("TroncoMaldicion" + str(i + 1), posicion, true)
		troncos_nuevos.append(tronco)
	if roca_bloqueo == null or not is_instance_valid(roca_bloqueo):
		crear_roca_bloqueo()
	# Algunas provisiones vuelven a estar disponibles después de la aparición.
	for objeto in provisiones:
		if not objeto.visible and str(objeto.name).begins_with("ProvisionesExtra"):
			objeto.show()
			if not objeto.is_in_group("nivel2_interactuable"):
				objeto.add_to_group("nivel2_interactuable")
	for datos in diablillos:
		var nodo: Node2D = datos["nodo"]
		var carga = Sprite2D.new()
		carga.name = "CargaObra"
		carga.texture = load(RUTA_OBJETOS + "bloque.png")
		carga.scale = Vector2(0.85, 0.85)
		carga.position = Vector2(17, -9)
		carga.hide()
		nodo.add_child(carga)

func crear_roca_bloqueo() -> void:
	roca_bloqueo = crear_objeto("RocaMaldicion", Vector2(690, 610), RUTA_OBJETOS + "roca.png", "roca_bloqueo", "ROCA · 3/3", Vector2(1.65, 1.65))
	roca_bloqueo.set_meta("golpes", 0)
	var cuerpo = StaticBody2D.new()
	cuerpo.name = "Obstaculo"
	var colision = CollisionShape2D.new()
	colision.name = "CollisionShape2D"
	var forma = RectangleShape2D.new()
	forma.size = Vector2(42, 28)
	colision.shape = forma
	cuerpo.add_child(colision)
	roca_bloqueo.add_child(cuerpo)
	var barra = ProgressBar.new()
	barra.name = "Resistencia"
	barra.position = Vector2(-20, -38)
	barra.size = Vector2(40, 5)
	barra.max_value = 3
	barra.value = 3
	barra.show_percentage = false
	barra.add_theme_stylebox_override("background", estilo(Color("#343a32"), Color("#514635")))
	var relleno = StyleBoxFlat.new()
	relleno.bg_color = Color("#b5a9a0")
	barra.add_theme_stylebox_override("fill", relleno)
	roca_bloqueo.add_child(barra)

func picar_roca_bloqueo(objeto: Node2D) -> void:
	if not objeto.visible or int(objeto.get_meta("golpes", 0)) >= 3:
		return
	if herramienta_actual != "pico":
		mostrar_mensaje("Necesitas el PICO (1) para despejar esta roca.")
		return
	if tiempo_golpe > 0.0:
		return
	if energia < Progreso.costo_energia(4.0):
		mostrar_mensaje("No tienes energía. Come con 4 o descansa con Doña Rosa.")
		return
	energia -= Progreso.costo_energia(4.0)
	tiempo_golpe = 0.35
	var golpes = int(objeto.get_meta("golpes", 0)) + 1
	objeto.set_meta("golpes", golpes)
	objeto.get_node("Resistencia").value = 3 - golpes
	objeto.get_node("Rotulo").text = "ROCA · %d/3" % (3 - golpes)
	sonar(RUTA_AUDIO + "01_interacciones/piedra_pico_01.wav")
	jugador.mostrar_impacto(objeto.global_position, "pico")
	if golpes >= 3:
		objeto.hide()
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		if pacto_aceptado:
			sospecha = maxf(0.0, sospecha - 5.0)
			bloque_extra = crear_objeto("BloqueExtraPacto", objeto.position + Vector2(24, 12), RUTA_OBJETOS + "bloque.png", "bloque_extra", "BLOQUE PARA EL ATRIO", Vector2(1.8, 1.8))
		else:
			proteccion_pueblo = minf(100.0, proteccion_pueblo + 5.0)
			Progreso.proteccion_pueblo = proteccion_pueblo
		mostrar_mensaje("¡Bloque extra! Recógelo y llévalo al atrio." if pacto_aceptado else "Roca despejada. El camino del pueblo está libre.")
	else:
		mostrar_mensaje("Picando roca: %d/3 golpes." % golpes)
	actualizar_interfaz()

func cortar_tronco_nuevo(objeto: Node2D) -> void:
	if herramienta_actual != "hacha":
		mostrar_mensaje("Necesitas el HACHA. Equípala con 2.")
		return
	if tiempo_golpe > 0.0:
		return
	if energia < Progreso.costo_energia(4.0):
		mostrar_mensaje("No tienes suficiente estamina. Descansa con Doña Rosa.")
		return
	energia -= Progreso.costo_energia(4.0)
	tiempo_golpe = 0.35
	var golpes = int(objeto.get_meta("golpes", 0)) + 1
	objeto.set_meta("golpes", golpes)
	sonar(RUTA_AUDIO + "01_interacciones/madera_hacha_01.wav")
	jugador.mostrar_impacto(objeto.global_position, "hacha")
	objeto.get_node("Rotulo").text = "TRONCO · %d/3" % (3 - golpes)
	if golpes >= 3:
		objeto.hide()
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		if bool(objeto.get_meta("maldicion", false)):
			troncos_retirados += 1
		else:
			tronco_inicial_retirado = true
			mostrar_mensaje("Camino despejado. Sigue con la construcción.")
			return
		if pacto_aceptado and not devolucion_pendiente:
			sospecha = maxf(0.0, sospecha - 10.0)
		mostrar_mensaje("Cajas despejadas: %d/2 troncos." % troncos_retirados if pacto_aceptado else "Camino despejado. Troncos retirados: %d/2." % troncos_retirados)

func devolver_piedra() -> void:
	if not devolucion_pendiente or not cargando_piedra_marcada:
		return
	cargando_piedra_marcada = false
	jugador.cargando = false
	jugador.get_node("Carga").hide()
	punto_devolucion.hide()
	piedra_marcada.show()
	devolucion_pendiente = false
	sospecha = 35.0
	tiempo_distraccion = 0.0
	mostrar_mensaje("Devolviste la piedra. Espera a que Sombra se calme y vuelve a intentarlo.")


func destino_mision() -> Node2D:
	if modal or nivel_terminado:
		return null
	if not lucifer_aparecio:
		if not tronco_inicial_retirado:
			return tronco_inicial
		if not piedra_inicial_entregada:
			return mapa.get_node("Atrio") if cargando_piedra else piedra_inicial
		if provisiones_recogidas == 0:
			return Orientacion.cercano(jugador,provisiones)
		return null
	if not pacto_decidido:
		return lucifer
	if not hablo_con_rosa:
		return mapa.get_node("Rosa")
	if pacto_aceptado:
		if cargando_piedra:
			return mapa.get_node("Atrio")
		if devolucion_pendiente:
			return punto_devolucion
		if troncos_retirados < 2:
			return Orientacion.cercano(jugador,troncos_nuevos)
		if not conversacion_escuchada:
			return guardia
		if not piedra_escondida:
			return escondite if cargando_piedra_marcada else piedra_marcada
		if diablillos_alimentados.size() < 3:
			var pendientes: Array = []
			for i in range(diablillos.size()):
				var dato = diablillos[i]
				if not diablillos_alimentados.has(i) and float(dato["energia"]) < 90.0:
					pendientes.append(dato["nodo"])
			return Orientacion.cercano(jugador,pendientes if comida>0 else provisiones)
		if construccion < 85.0:
			if is_instance_valid(bloque_extra) and bloque_extra.visible:
				return bloque_extra
			if is_instance_valid(roca_bloqueo) and roca_bloqueo.visible:
				return roca_bloqueo
			var obreros: Array = []
			for i in range(4):
				var dato = diablillos[i]
				if dato["tarea"] == "pausa" or (float(dato["energia"]) <= 8.0 and comida > 0):
					obreros.append(dato["nodo"])
			return Orientacion.cercano(jugador,obreros)
	else:
		if cargando_piedra:
			return mapa.get_node("Atrio")
		if troncos_retirados < 2:
			return Orientacion.cercano(jugador,troncos_nuevos)
		var piedra = Orientacion.cercano(jugador,piedras_recuperadas)
		if is_instance_valid(piedra) and bloques_entregados < META_BLOQUES:
			return piedra
		return Orientacion.cercano(jugador,plagas)
	return null

# SHIFT: un impulso corto, sin repetir por mantener la tecla.
func usar_dash() -> void:
	if nivel_terminado or modal or jugador.dash_recarga > 0.0 or jugador.bloqueado:
		return
	var costo = Progreso.costo_energia(3.0)
	if energia < costo:
		mostrar_mensaje("No tienes energía para el dash. Come pan con 4 o descansa.")
		return
	if jugador.iniciar_dash():
		energia -= costo
		actualizar_interfaz()
