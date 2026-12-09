extends Node2D

# Nivel 3. Fases 0: preparacion, 1: oleadas, 2: cristales, 3: duelo, 4: amanecer.
const OBJ = "res://nivel_1/assets/objetos/"
const PERSONAJES = "res://nivel_1/assets/personajes/"
const AUDIO = "res://nivel_1/assets/audio/"
const NUEVOS = "res://nivel_3/assets/objetos/"
const MUSICA = "res://nivel_3/assets/audio/"
const PAN = "res://nivel_2/assets/objetos/pan_pixel.png"
const INICIO = [120, 150, 210, 300]
const FIN = [150, 210, 300, 360]
const TIEMPO_DUELO = 100.0
const DURACION = [30.0, 60.0, 90.0, TIEMPO_DUELO]
const COLOR_FASE = [Color(0.45,0.46,0.61), Color(0.76,0.47,0.36), Color(0.89,0.55,0.35), Color(0.80,0.41,0.35)]
@onready var mapa: Node2D = $Mapa
@onready var jugador = $Mapa/Cantuna
@onready var camara: Camera2D = $Mapa/Cantuna/Camara
@onready var carga: Sprite2D = $Mapa/Cantuna/Carga
var mundo: Node2D
var ambiente: CanvasModulate
var cambio_color: Tween
var linterna: PointLight2D
var escudo_visual: Sprite2D
var camara_cinematica = false
var movimiento_camara: Tween
const RECARGA_ESCUDO = 2.0
const ALCANCE_ESPADA = 112.0
const VIDA_JEFE = 160.0
const Orientacion = preload("res://comun/orientacion.gd")
const Capitulo = preload("res://comun/capitulo.gd")
var orientacion = Orientacion.new()
const AmbientePueblo = preload("res://comun/ambiente_pueblo.gd")
const CombateVisual = preload("res://comun/combate_visual.gd")
var ambiente_pueblo = AmbientePueblo.new()
const Pueblo = preload("res://nivel_1/scripts/pueblo.gd")
const AtrioVisual = preload("res://nivel_1/scripts/atrio_visual.gd")
var musica: AudioStreamPlayer
var efectos: AudioStreamPlayer
var combate_audio: AudioStreamPlayer
var interfaz: Control
var lateral: Panel
var reloj: Label
var barra_vida: ProgressBar
var barra_energia: ProgressBar
var barra_exp: ProgressBar
var barra_obra: ProgressBar
var etiqueta_escudo: Label
var etiqueta_equipo: Label
var misiones: RichTextLabel
var inventario: Dictionary = {}
var firma_inventario = ""
var jefe_panel: Panel
var jefe_barra: ProgressBar
var jefe_texto: Label
var aviso: Label
var aviso_panel: Panel
var indicador: Panel
var indicador_texto: Label
var burbuja: Panel
var nombre_dialogo: Label
var texto_dialogo: Label
var final_panel: Panel
var final_texto: Label
var boton_reintentar: Button
var boton_inicio: Button
var objetivo: Node2D
var objetos: Array[Node2D] = []
var enemigos: Array[Dictionary] = []
var proyectiles: Array[Dictionary] = []
var cristales: Array[Dictionary] = []
var jefe: Node2D
var fuego_orbital: Array[Sprite2D] = []
var advertencia_jefe: Line2D
var rayo: Line2D
var fase = 0
var tiempo = 0.0
var pista_timer = 7.0
var hora = 120
var vida = 100.0
var energia = 100.0
var experiencia = 0
var alerta_vida = preload("res://nivel_1/scripts/alerta_vida.gd").new()
var magia_hud: Panel
var magia_texto: Label
var magia_barra: ProgressBar
var audio_carga: AudioStreamPlayer
const CARGA_MAGIA = 2.4
var comida = 0
var construccion = 85.0
var recursos = {"madera":0,"piedra":0,"cuerda":0,"metal":0}
var bolsa: Array[String] = []
var herramienta = "espada"
var mochila = false
var aceptado = false
var piedra_oculta = false
var hablo_rosa = false
var escudo_creado = false
var escudo_roto = false
var escudo_tiempo = 0.0
var escudo_recarga = 0.0
var escudo_activo = false
var perfecto_disponible = false
var piedra_lista = false
var llevando_bloque = false
var golpes_roca = 0
var derrotados = 0
var oleada = 0
var cristales_rotos = 0
var jefe_vida = VIDA_JEFE
var jefe_estado = "espera"
var jefe_timer = 1.0
var jefe_tipo = 0
var jefe_destino = Vector2.ZERO
var jefe_origen = Vector2.ZERO
var fuego_timer = 3.0
var rayo_timer = 7.0
var rayo_aviso = 0.0
var rayo_punto = Vector2.ZERO
var golpe_timer = 0.0
var invulnerable = 0.0
var sonido_timer = 0.0
var sonido_impacto_timer = 0.0
var jefe_embestida_resuelta = false
var magos_timer = 7.0
var magos_carga = 0.0
var magos_aviso_visto = false
var marca_magia: Line2D
var final_derrota = false
var alma_visual: Sprite2D
var jefe_audio: AudioStreamPlayer
var impacto_audio: AudioStreamPlayer
var mensaje_timer = 0.0
var temblor = 0.0
var animacion = 0.0
var dialogos: Array = []
var dialogo_indice = 0
var dialogo_actor: Node2D
var despues_dialogo = ""
var modal = false
var terminado = false
var fallo = false
var adelantando = false
var adelanto_tiempo = 0.0
var adelanto_inicio = 300
var checkpoint: Dictionary = {}
@export var pacto_prueba_aceptado: bool = true
@export_enum("Preparación", "Oleadas", "Cristales", "Duelo final") var fase_prueba: int = 0
var recetas: Panel
var receta_stock: Label
var receta_boton: Button
var forja: Panel
var forja_barra: ColorRect
var forja_zona: ColorRect
var forja_texto: Label
var forja_pos = 0.0
var forja_direccion = 1.0
var forja_aciertos = 0
# Epílogo jugable: no hay combate ni cuenta regresiva después de las 06:00.
var ultima_piedra: Node2D
var carga_final = false
var colocando_final = false
var colocacion_final = 0.0
var epilogo_barra: ProgressBar
var epilogo_texto: Label
var epilogo_panel: Panel
var epilogo_dialogo_tiempo = 0.0
const DURACION_LINEA_FINAL = 2.3
var dialogo_final_automatico = false
var baul_abierto = false
var audio_magia_disparo: AudioStreamPlayer
var audio_esfuerzo: AudioStreamPlayer
var audio_ambiente: AudioStreamPlayer
var audio_campanas: AudioStreamPlayer


func _ready() -> void:
	# F6 permite probar sin repetir niveles; F5 conserva los datos reales.
	var prueba = not Progreso.nivel2_completado
	if prueba:
		Progreso.herramientas = ["pico", "hacha", "espada"]
		Progreso.calidades = {"pico":100,"hacha":100,"espada":100}
		Progreso.vida = 100
		Progreso.energia = 100
		Progreso.comida = 5
		Progreso.mochila_obtenida = true
		Progreso.pacto_aceptado = pacto_prueba_aceptado
		Progreso.piedra_escondida = pacto_prueba_aceptado
		Progreso.construccion = 85
	vida = clampf(float(Progreso.vida),1,100)
	energia = clampf(float(Progreso.energia),0,100)
	comida = Progreso.comida
	experiencia = 0
	Progreso.cofres_abiertos.clear()
	Progreso.experiencia = 0
	mochila = Progreso.mochila_obtenida
	aceptado = Progreso.pacto_aceptado
	piedra_oculta = Progreso.piedra_escondida
	for clave in ["madera","piedra","cuerda"]:
		recursos[clave] = int(Progreso.materiales.get(clave,0))
	if Progreso.herramientas.has(Progreso.herramienta_equipada):
		herramienta = Progreso.herramienta_equipada
	preparar_mapa()
	Pueblo.crear(mapa)
	mapa.add_child(ambiente_pueblo)
	ambiente_pueblo.preparar(mapa,jugador)
	Pueblo.restaurar_cofres(mapa)
	preparar_audio()
	crear_interfaz()
	orientacion.preparar(self)
	Capitulo.mostrar(self,3,"LA CONFRONTACIÓN","02:00")
	add_child(alerta_vida)
	alerta_vida.crear_estrellas(lateral,Vector2(218,131),3)
	audio_carga = AudioStreamPlayer.new()
	audio_carga.bus = "Efectos"
	audio_carga.stream = preload("res://nivel_3/assets/audio/magia_carga_v10.wav")
	audio_carga.volume_db = -12.0
	add_child(audio_carga)
	var comienzo = clampi(fase_prueba,0,3) if prueba else 0
	if comienzo > 0:
		hablo_rosa = true
		piedra_lista = true
		comida = maxi(comida,6)
	entrar_fase(comienzo, false, prueba and comienzo > 0)
	if comienzo == 0:
		mostrar_dialogos([["CANTUÑA", "¿Qué ocurrió? Todas las criaturas desaparecieron.", jugador], ["CANTUÑA", "Son las dos de la madrugada. Debo hablar con Doña Rosa.", jugador]], "")

func preparar_mapa() -> void:
	for nodo in get_tree().get_nodes_in_group("interactuable"):
		if not mapa.is_ancestor_of(nodo):
			continue
		if nodo.name not in ["Rosa","Atrio","Mesa"]:
			var visual = nodo as CanvasItem
			if visual != null:
				visual.hide()
			for colision in nodo.find_children("*","CollisionShape2D",true,false):
				colision.set_deferred("disabled",true)
	for nombre in ["Sombra"]:
		var n = mapa.get_node_or_null(nombre) as CanvasItem
		if n != null:
			n.hide()
	for nombre in ["BloqueColocado","BloqueColocado2","BloqueColocado3"]:
		mapa.get_node(nombre).show()
	jugador.position = Vector2(720,480)
	jugador.cargando = false
	jugador.bloqueado = false
	jugador.velocidad = 175.0
	carga.hide()
	ambiente = CanvasModulate.new()
	ambiente.color = COLOR_FASE[0]
	mapa.add_child(ambiente)
	var textura = crear_textura_luz()
	for farol in get_tree().get_nodes_in_group("faroles"):
		if mapa.is_ancestor_of(farol):
			var luz = PointLight2D.new()
			luz.texture = textura
			luz.color = Color(1,0.72,0.42)
			luz.energy = 0.9
			luz.texture_scale = 0.85
			luz.position.y = -18
			farol.add_child(luz)
	linterna = PointLight2D.new()
	linterna.texture = textura
	linterna.texture_scale = 1.15
	linterna.color = Color(1,0.86,0.65)
	linterna.enabled = false
	jugador.add_child(linterna)
	escudo_visual = Sprite2D.new()
	escudo_visual.texture = load(NUEVOS + "escudo.png")
	escudo_visual.scale = Vector2(1.18,1.18)
	escudo_visual.position = Vector2(16,-10)
	escudo_visual.z_index = 2
	jugador.add_child(escudo_visual)
	escudo_visual.hide()

func preparar_audio() -> void:
	musica = AudioStreamPlayer.new()
	musica.bus = "Musica"
	add_child(musica)
	efectos = AudioStreamPlayer.new()
	efectos.bus = "Efectos"
	add_child(efectos)
	combate_audio = AudioStreamPlayer.new()
	combate_audio.bus = "Efectos"
	add_child(combate_audio)
	jefe_audio = AudioStreamPlayer.new()
	jefe_audio.bus = "Efectos"
	add_child(jefe_audio)
	impacto_audio = AudioStreamPlayer.new()
	impacto_audio.bus = "Efectos"
	add_child(impacto_audio)
	audio_magia_disparo = AudioStreamPlayer.new()
	audio_magia_disparo.bus = "Efectos"
	audio_magia_disparo.stream = preload("res://nivel_3/assets/audio/magia_disparo_v11.wav")
	audio_magia_disparo.volume_db = -6.0
	add_child(audio_magia_disparo)
	audio_esfuerzo = AudioStreamPlayer.new()
	audio_esfuerzo.bus = "Efectos"
	var esfuerzo = preload("res://comun/esfuerzo_piedra.wav").duplicate() as AudioStreamWAV
	esfuerzo.loop_mode = AudioStreamWAV.LOOP_FORWARD
	esfuerzo.loop_end = roundi(esfuerzo.get_length()*esfuerzo.mix_rate)
	audio_esfuerzo.stream = esfuerzo
	audio_esfuerzo.volume_db = 0.0
	add_child(audio_esfuerzo)
	audio_ambiente = AudioStreamPlayer.new()
	audio_ambiente.bus = "Efectos"
	add_child(audio_ambiente)
	audio_campanas = AudioStreamPlayer.new()
	audio_campanas.bus = "Efectos"
	add_child(audio_campanas)
	cambiar_ambiente(false)

func cambiar_ambiente(dia: bool) -> void:
	var ruta = AUDIO+"pack/04_ambiente/"+("ambiente_dia_birds_viento_loop.wav" if dia else "ambiente_noche_grillos_loop.wav")
	var pista = load(ruta).duplicate() as AudioStreamWAV
	pista.loop_mode = AudioStreamWAV.LOOP_FORWARD
	pista.loop_end = roundi(pista.get_length()*pista.mix_rate)
	audio_ambiente.stream = pista
	audio_ambiente.volume_db = -24.0 if dia else -30.0
	audio_ambiente.play()

func cambiar_musica(ruta: String) -> void:
	var pista = load(ruta) as AudioStreamWAV
	if pista == null:
		return
	pista = pista.duplicate() as AudioStreamWAV
	pista.loop_mode = AudioStreamWAV.LOOP_FORWARD
	pista.loop_begin = 0
	pista.loop_end = roundi(pista.get_length()*pista.mix_rate)
	musica.stream = pista
	musica.volume_db = -13.0
	musica.play()

func sonar(ruta: String, volumen: float = -9.0, combate: bool = false) -> void:
	var audio = load(ruta) as AudioStream
	if audio == null:
		return
	var reproductor = combate_audio if combate else efectos
	reproductor.bus = "Musica" if ruta.ends_with("victoria_piedra_v11.wav") or ruta.ends_with("derrota.wav") else "Efectos"
	reproductor.stream = audio
	reproductor.volume_db = volumen
	reproductor.play()

# Canales dedicados: los avisos y golpes del jefe no se pisan con otros efectos.
func sonar_jefe(nombre: String) -> void:
	jefe_audio.stream = load(MUSICA + "jefe_" + nombre + ".wav") as AudioStream
	jefe_audio.volume_db = -10.0
	jefe_audio.play()

func sonar_impacto_proyectil(bloqueado: bool) -> void:
	if sonido_impacto_timer > 0.0:
		return
	impacto_audio.stream = load(MUSICA + ("impacto_escudo.wav" if bloqueado else "impacto_fuego.wav")) as AudioStream
	impacto_audio.volume_db = -5.0 if bloqueado else -8.0
	impacto_audio.play()
	sonido_impacto_timer = 0.18

func crear_interfaz() -> void:
	var capa = CanvasLayer.new()
	capa.layer = 5
	add_child(capa)
	interfaz = Control.new()
	interfaz.size = Vector2(1152,648)
	interfaz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	capa.add_child(interfaz)
	var encabezado = panel(interfaz,Vector2(16,12),Vector2(416,48))
	crear_etiqueta(encabezado,"NIVEL 3 / LA CONFRONTACIÓN",Vector2(12,3),Vector2(390,20),16,Color("#f0d49c"))
	reloj = crear_etiqueta(encabezado,"HORA 02:00",Vector2(12,24),Vector2(390,19),13,Color.WHITE)
	lateral = panel(interfaz,Vector2(864,0),Vector2(288,648))
	lateral.add_theme_stylebox_override("panel",estilo(Color("#202720"),Color("#b58c52")))
	crear_rotulo_pixel(lateral,"NIVEL 3 / DIFÍCIL",Vector2(16,12),Vector2(255,26))
	barra_vida = barra_hud("VIDA","corazon",42,Color("#bd5a52"))
	barra_energia = barra_hud("ENERGÍA","rayo",86,Color("#d8ad58"))
	barra_exp = barra_hud("EXPERIENCIA 3/3","estrella",130,Color("#b190c7"))
	barra_obra = barra_hud("CONSTRUCCIÓN DEL ATRIO","",174,Color("#78ad8b"))
	etiqueta_escudo = crear_etiqueta(lateral,"EQUIPO NUEVO: ??????",Vector2(16,222),Vector2(256,18),12,Color("#a8d4d7"))
	etiqueta_equipo = crear_etiqueta(lateral,"",Vector2(16,244),Vector2(256,18),12,Color("#f0d49c"))
	crear_rotulo_pixel(lateral,"MISIONES",Vector2(16,273),Vector2(256,22))
	misiones = RichTextLabel.new()
	misiones.position = Vector2(16,302)
	misiones.size = Vector2(256,180)
	misiones.bbcode_enabled = true
	misiones.fit_content = false
	misiones.clip_contents = true
	misiones.scroll_active = true
	misiones.add_theme_font_size_override("normal_font_size",13)
	misiones.add_theme_color_override("default_color",Color("#e8e0ce"))
	lateral.add_child(misiones)
	crear_rotulo_pixel(lateral,"INVENTARIO",Vector2(16,490),Vector2(256,22))
	var nombres = ["pico","hacha","espada","comida","madera","piedra","cuerda","mochila","carga","escudo","metal","vacio"]
	for i in range(nombres.size()):
		var ranura = panel(lateral,Vector2(16+(i%4)*64,516+floori(i/4.0)*40),Vector2(60,36))
		var icono = TextureRect.new()
		icono.position = Vector2(19,1)
		icono.size = Vector2(22,20)
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ranura.add_child(icono)
		var etiqueta = crear_etiqueta(ranura,"",Vector2(0,21),Vector2(60,14),9,Color("#f0d49c"))
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inventario[nombres[i]] = {"panel":ranura,"icono":icono,"texto":etiqueta}
	jefe_panel = panel(interfaz,Vector2(150,72),Vector2(565,60))
	jefe_texto = crear_etiqueta(jefe_panel,"LUCIFER",Vector2(12,5),Vector2(540,20),15,Color("#f5b6a0"))
	jefe_barra = crear_barra(jefe_panel,Vector2(12,30),Vector2(541,21),Color("#b94e55"),100)
	jefe_panel.hide()
	magia_hud = panel(interfaz,Vector2(220,70),Vector2(424,60))
	magia_texto = crear_etiqueta(magia_hud,"MAGIA DOBLE",Vector2(12,5),Vector2(400,23),15,Color("#efd0ff"))
	magia_barra = crear_barra(magia_hud,Vector2(12,31),Vector2(400,17),Color("#ae81d7"),100)
	magia_barra.show_percentage = false
	magia_hud.hide()
	aviso_panel = panel(interfaz,Vector2(126,579),Vector2(612,54))
	aviso = crear_etiqueta(aviso_panel,"",Vector2(10,4),Vector2(592,46),14,Color("#f5e7c9"))
	aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	aviso_panel.hide()
	indicador = panel(interfaz,Vector2.ZERO,Vector2(176,28))
	indicador_texto = crear_etiqueta(indicador,"[E]",Vector2(4,3),Vector2(168,22),12,Color.WHITE)
	indicador_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	indicador.hide()
	burbuja = panel(interfaz,Vector2(205,200),Vector2(450,170))
	nombre_dialogo = crear_etiqueta(burbuja,"",Vector2(14,8),Vector2(420,22),15,Color("#e7bd79"))
	texto_dialogo = crear_etiqueta(burbuja,"",Vector2(14,35),Vector2(422,94),16,Color("#f2e7d4"))
	texto_dialogo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_dialogo.clip_text = true
	texto_dialogo.size = Vector2(422,94)
	var continuar = boton(burbuja,"ESPACIO · CONTINUAR",Vector2(246,137),Vector2(190,25))
	continuar.pressed.connect(avanzar_dialogo)
	burbuja.hide()
	final_panel = panel(interfaz,Vector2(186,164),Vector2(500,290))
	final_texto = crear_etiqueta(final_panel,"",Vector2(20,18),Vector2(460,180),19,Color("#f0d49c"))
	final_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	final_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boton_reintentar = boton(final_panel,"REINTENTAR FASE",Vector2(20,228),Vector2(220,42))
	boton_reintentar.pressed.connect(reintentar)
	boton_inicio = boton(final_panel,"VOLVER AL INICIO",Vector2(260,228),Vector2(220,42))
	boton_inicio.pressed.connect(volver_inicio)
	final_panel.hide()
	# Primero elegir la receta, igual que en el nivel 1.
	recetas = panel(interfaz,Vector2(142,156),Vector2(580,302))
	recetas.add_theme_stylebox_override("panel",estilo(Color("#332619"),Color("#b58c52")))
	crear_rotulo_pixel(recetas,"MESA DE FABRICACIÓN",Vector2(23,18),Vector2(530,34))
	receta_stock = crear_etiqueta(recetas,"",Vector2(24,65),Vector2(530,27),17,Color("#f2e7d4"))
	crear_etiqueta(recetas,"Elige la receta y supera el desafío de precisión.",Vector2(24,105),Vector2(530,28),16,Color("#f2e7d4"))
	receta_boton = boton(recetas,"XXXXXX — 2 MADERA + 1 CUERDA + 1 METAL",Vector2(24,156),Vector2(532,55))
	receta_boton.add_theme_font_size_override("font_size",16)
	receta_boton.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	for estado in ["normal","hover","pressed"]:
		receta_boton.add_theme_stylebox_override(estado,estilo(Color("#493827") if estado != "normal" else Color("#3c3026"),Color("#b58c52")))
	var icono_receta = TextureRect.new()
	icono_receta.texture = preload("res://nivel_3/assets/objetos/escudo.png")
	icono_receta.position = Vector2(12,7)
	icono_receta.size = Vector2(42,42)
	icono_receta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icono_receta.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icono_receta.modulate = Color(0.08,0.09,0.08)
	icono_receta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	receta_boton.add_child(icono_receta)
	receta_boton.pressed.connect(elegir_receta)
	var volver_receta = boton(recetas,"VOLVER",Vector2(24,240),Vector2(532,42))
	volver_receta.pressed.connect(cerrar_recetas)
	recetas.hide()
	# Minijuego de forja con espacio propio: no consume materiales hasta completar.
	forja = panel(interfaz,Vector2(182,198),Vector2(500,238))
	crear_rotulo_pixel(forja,"RECETA: XXXXXX",Vector2(18,12),Vector2(464,26))
	var silueta = TextureRect.new()
	silueta.texture = preload("res://nivel_3/assets/objetos/escudo.png")
	silueta.position = Vector2(438,9)
	silueta.size = Vector2(42,42)
	silueta.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	silueta.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	silueta.modulate = Color(0.08,0.09,0.08)
	silueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	forja.add_child(silueta)
	forja_texto = crear_etiqueta(forja,"",Vector2(20,52),Vector2(460,42),15,Color("#f2e7d4"))
	forja_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var carril = ColorRect.new()
	carril.color = Color("#915044")
	carril.position = Vector2(24,110)
	carril.size = Vector2(452,22)
	forja.add_child(carril)
	forja_zona = ColorRect.new()
	forja_zona.color = Color("#83ab72")
	forja_zona.position = Vector2(24+452*0.37,110)
	forja_zona.size = Vector2(452*0.26,22)
	forja.add_child(forja_zona)
	forja_barra = ColorRect.new()
	forja_barra.color = Color("#fff2c6")
	forja_barra.position = Vector2(24,106)
	forja_barra.size = Vector2(5,30)
	forja.add_child(forja_barra)
	var golpear = boton(forja,"ESPACIO · GOLPEAR",Vector2(24,178),Vector2(250,38))
	golpear.pressed.connect(golpe_forja)
	var cancelar = boton(forja,"VOLVER",Vector2(290,178),Vector2(186,38))
	cancelar.pressed.connect(volver_a_recetas)
	forja.hide()
	epilogo_panel = panel(interfaz,Vector2(228,535),Vector2(408,78))
	epilogo_texto = crear_etiqueta(epilogo_panel,"MANTÉN E O ESPACIO",Vector2(10,7),Vector2(388,24),15,Color("#f4d599"))
	epilogo_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	epilogo_barra = crear_barra(epilogo_panel,Vector2(15,39),Vector2(378,20),Color("#90b87d"),0)
	epilogo_panel.hide()

func panel(padre: Control,pos: Vector2,tamano: Vector2) -> Panel:
	var p = Panel.new()
	p.position = pos
	p.size = tamano
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_theme_stylebox_override("panel",estilo(Color("#24231f"),Color("#b58c52")))
	padre.add_child(p)
	return p

func boton(padre: Control,txt: String,pos: Vector2,tamano: Vector2) -> Button:
	var b = Button.new()
	b.text = txt
	b.position = pos
	b.size = tamano
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size",12)
	padre.add_child(b)
	return b

func barra_hud(txt: String,icono: String,y: float,color: Color) -> ProgressBar:
	if icono != "":
		var imagen = TextureRect.new()
		imagen.texture = load("res://nivel_1/assets/ui/"+icono+".png")
		imagen.position = Vector2(16,y+2)
		imagen.size = Vector2(14,14)
		imagen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lateral.add_child(imagen)
	crear_etiqueta(lateral,txt,Vector2(34 if icono != "" else 16,y),Vector2(238,18),12,Color("#e6d9c0"))
	return crear_barra(lateral,Vector2(16,y+19),Vector2(256,19),color,100)

func actualizar_hud() -> void:
	reloj.text = "HORA %02d:%02d | %s" % [floori(hora/60.0),hora%60,"AMANECER" if hora>=360 else "MADRUGADA"]
	Progreso.hora_ficticia = 24*60+hora
	jugador.mostrar_equipo(herramienta)
	barra_vida.value = vida
	barra_energia.value = energia
	# Tercera estrella: preparación 15%, oleadas 25%, cristales 25%, duelo 35%.
	var puntos = 0.0
	match fase:
		0: puntos = 5.0*float(hablo_rosa) + 7.0*float(escudo_creado) + 3.0*float(piedra_lista)
		1: puntos = 15.0 + 25.0*clampf(float(derrotados)/10.0,0.0,1.0)
		2: puntos = 40.0 + 25.0*clampf(float(cristales_rotos)/4.0,0.0,1.0)
		3: puntos = 65.0 + 35.0*(1.0-jefe_vida/VIDA_JEFE)
		4: puntos = 100.0 if not final_derrota else experiencia
	experiencia = int(clampf(puntos,0.0,100.0))
	Progreso.experiencia = experiencia
	barra_exp.value = experiencia
	alerta_vida.actualizar_estrellas(float(experiencia))
	magia_hud.visible = fase == 1 and magos_carga > 0.0 and not modal and not fallo and not terminado
	if magia_hud.visible:
		magia_texto.text = "¡MAGIA DOBLE!  %.1f s · PREPARA T" % maxf(0.0,magos_carga)
		magia_barra.value = 100.0 * clampf(magos_carga/CARGA_MAGIA,0.0,1.0)
	barra_obra.value = roundi(construccion)
	AtrioVisual.actualizar(mapa, 12 if construccion >= 100.0 else (11 if construccion >= 90.0 and fase == 4 else (9 if construccion >= 90.0 else 8)))
	mapa.get_node("Atrio/Construccion").value = roundi(construccion)
	mapa.get_node("Atrio/ProgresoTexto").text = "OBRA: %d%%" % roundi(construccion)
	etiqueta_equipo.text = "EQUIPO: %s  |  PAN: %d" % [herramienta.to_upper(),comida]
	if escudo_roto:
		etiqueta_escudo.text = "ESCUDO: ROTO · ESQUIVA"
	elif escudo_activo:
		etiqueta_escudo.text = "ESCUDO: %.1f s de defensa" % escudo_tiempo
	elif escudo_recarga > 0.0:
		etiqueta_escudo.text = "ESCUDO: RECARGA %.1f s" % escudo_recarga
	else:
		etiqueta_escudo.text = "ESCUDO: LISTO [T]" if escudo_creado else "EQUIPO NUEVO: XXXXXX"
	var txt = ""
	match fase:
		0:
			txt = "[b]PREPARACIÓN[/b]\n"
			txt += tarea("Habla con Doña Rosa",hablo_rosa)
			if hablo_rosa and not escudo_creado:
				txt += "Busca el baúl al norte (metal).\nRecoge madera y cuerda.\nLleva los lotes a la mesa.\n"
			txt += tarea("Fabrica el ESCUDO" if escudo_creado else "Descubre la receta del taller",escudo_creado)
			txt += tarea("Coloca el bloque (90%)",piedra_lista)
		1:
			txt = "[b]1. LOS SERVIDORES[/b]\nOleada %d/2 · Vencidos: %d/10\nT: cubre. E: ataca cerca." % [oleada,derrotados]
			if magos_protegidos():
				txt += "\nMagos protegidos: vence a los demás."
			else:
				txt += "\nDerrota a los magos restantes."
			if magos_carga > 0.0:
				txt += "\n[color=#ffb06f]¡MAGIA DOBLE! %.1f s[/color]" % magos_carga
		2:
			txt = "[color=#a9d19a][s]1. LOS SERVIDORES[/s][/color]\n[b]2. LOS CRISTALES[/b]\nCristales rotos: %d/4\n1. HACHA [2]: corta la base.\n2. PICO [1]: rompe el cristal.\nEsquiva los círculos de fuego." % cristales_rotos
			txt += "\nCristal cercano: " + direccion_cristal()
		3:
			txt = "[color=#a9d19a][s]1. LOS SERVIDORES[/s]\n[s]2. LOS CRISTALES[/s][/color]\n[b]3. DUELO FINAL[/b]\nDerrota a Lucifer.\n"
			txt += "Esquiva y contraataca.\n" if escudo_roto else "T: bloquea su embestida.\n"
			txt += "Tiempo restante: %d s." % ceili(maxf(0,TIEMPO_DUELO-tiempo))
			if final_derrota:
				txt = "[color=#f1a591]LLEGÓ EL AMANECER[/color]\nLucifer ha vencido."
		4:
			if construccion >= 100.0:
				txt = "[color=#a9d19a]¡MISIONES COMPLETADAS![/color]"
			elif carga_final:
				txt = "[b]LA ÚLTIMA PIEDRA[/b]\nLleva la roca al atrio.\nMantén E o ESPACIO para colocarla."
			else:
				txt = "[b]EL AMANECER[/b]\nRecoge la roca que dejó Lucifer.\nEl pueblo te espera en el atrio."
	if misiones.text != txt:
		misiones.text = txt
	jefe_panel.visible = fase in [2,3] and not terminado and not fallo and not burbuja.visible
	jefe_barra.value = jefe_vida/VIDA_JEFE*100.0
	jefe_texto.text = "LUCIFER · BARRERA %d/4" % (4-cristales_rotos) if fase==2 else (("LUCIFER · ¡VULNERABLE!" if jefe_estado=="expuesto" else ("LUCIFER · FURIA" if escudo_roto else "LUCIFER · DUELO")) + "  %d/%d" % [ceili(jefe_vida), int(VIDA_JEFE)])
	actualizar_inventario()

func direccion_cristal() -> String:
	var mejor = INF
	var hacia = Vector2.ZERO
	for dato in cristales:
		if bool(dato["roto"]):
			continue
		var nodo = dato["nodo"] as Node2D
		var dir = nodo.position - jugador.position
		if dir.length() < mejor:
			mejor = dir.length()
			hacia = dir
	if mejor < 85.0:
		return "aquí"
	if absf(hacia.x)>absf(hacia.y):
		return "este" if hacia.x>0 else "oeste"
	return "sur" if hacia.y>0 else "norte"

func tarea(txt: String,ok: bool) -> String:
	return "[color=#a9d19a][s]"+txt+"[/s][/color]\n" if ok else txt+"\n"

func actualizar_inventario() -> void:
	var firma = str([recursos,bolsa,comida,herramienta,mochila,escudo_creado,escudo_roto,llevando_bloque,carga_final])
	if firma == firma_inventario:
		return
	firma_inventario = firma
	for clave in inventario:
		var item = inventario[clave]
		var ruta = ""
		var txt = str(clave).to_upper()
		match clave:
			"pico","hacha","espada":
				if Progreso.herramientas.has(clave):
					ruta = OBJ+clave+".png"
			"comida":
				txt = "PAN %d" % comida
				if comida>0:
					ruta = PAN
			"mochila":
				txt = "BOLSA %d/%d" % [bolsa.size(),3 if mochila else 1]
				if mochila:
					ruta=OBJ+"mochila.png"
			"carga":
				if llevando_bloque or carga_final:
					ruta=OBJ+"bloque.png"
				elif not bolsa.is_empty():
					ruta=ruta_material(bolsa[0])
			"escudo":
				ruta=NUEVOS+"escudo.png"
				if not escudo_creado:
					txt="XXXXXX"
				if escudo_roto:
					txt="ROTO"
			"vacio":
				txt="—"
			_:
				var cantidad = int(recursos.get(clave,0))
				txt = str(clave).substr(0,3).to_upper()+" %d" % cantidad
				if cantidad>0:
					ruta=ruta_material(clave)
		item["icono"].texture = load(ruta) if ruta!="" else null
		item["icono"].modulate = (Color(0.08,0.09,0.08) if not escudo_creado else (Color(0.45,0.45,0.45) if escudo_roto else Color.WHITE)) if clave=="escudo" else Color.WHITE
		item["texto"].text = txt
		var borde = Color("#e7bb73") if clave == herramienta else Color("#6c5132")
		if Progreso.calidades.has(clave):
			var calidad = int(Progreso.calidades[clave])
			borde = Progreso.calidad_color(calidad)
			item["texto"].add_theme_color_override("font_color", Color("#fff3ce") if clave == herramienta else borde)
			item["panel"].tooltip_text = "%s · %d%%" % [Progreso.calidad_texto(calidad), calidad]
		var caja = estilo(Color("#4a3925") if clave == herramienta else Color("#33291e"), borde)
		if clave == herramienta:
			caja.set_border_width_all(3)
		item["panel"].add_theme_stylebox_override("panel", caja)

func ruta_material(clave: String) -> String:
	if clave=="metal":
		return NUEVOS+"metal.png"
	return OBJ+("piedras" if clave=="piedra" else clave)+".png"

func mostrar_mensaje(txt: String) -> void:
	aviso.text = txt
	aviso_panel.show()
	mensaje_timer = 3.2

func mostrar_dialogos(lineas: Array,accion: String) -> void:
	bajar_escudo()
	dialogos = lineas
	dialogo_indice = 0
	despues_dialogo = accion
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	burbuja.show()
	mostrar_linea()

func mostrar_linea() -> void:
	epilogo_dialogo_tiempo = 0.0
	var linea = dialogos[dialogo_indice]
	nombre_dialogo.text = linea[0]
	texto_dialogo.text = linea[1]
	dialogo_actor = linea[2] as Node2D
	if is_instance_valid(dialogo_actor):
		enfocar_dialogo()
	ubicar_burbuja()

func enfocar_dialogo() -> void:
	if movimiento_camara != null and movimiento_camara.is_valid():
		movimiento_camara.kill()
	camara_cinematica = true
	var destino = dialogo_actor.global_position - jugador.global_position + Vector2(144.0/camara.zoom.x, 105.0/camara.zoom.y)
	movimiento_camara = create_tween()
	movimiento_camara.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	movimiento_camara.tween_property(camara,"position",destino,0.65)

func ubicar_burbuja() -> void:
	if is_instance_valid(dialogo_actor):
		var p = dialogo_actor.get_global_transform_with_canvas().origin
		# Mantener al hablante visible, incluso si la cámara llega al borde del mapa.
		var y = 430.0 if p.y < 395.0 else 75.0
		burbuja.position = Vector2(207,y)

func avanzar_dialogo() -> void:
	if not burbuja.visible:
		return
	jugador.sonar_confirmacion()
	dialogo_indice += 1
	if dialogo_indice < dialogos.size():
		mostrar_linea()
		return
	burbuja.hide()
	modal = false
	jugador.bloqueado = false
	if movimiento_camara != null and movimiento_camara.is_valid():
		movimiento_camara.kill()
	camara_cinematica = false
	match despues_dialogo:
		"fase1":
			volver_camara_al_jugador()
		"fase2":
			mostrar_mensaje("Rompe los cuatro cristales. Lucifer está protegido.")
		"fase3":
			mostrar_mensaje("Bloquea la embestida con T. Ataca cuando Lucifer quede expuesto.")
		"segunda_mitad":
			mostrar_mensaje("Escudo roto. Esquiva los ataques y aprovecha cuando Lucifer se detenga.")
		"soltar_roca_final":
			soltar_roca_final()
		"epilogo":
			jugador.bloqueado = false
			modal = false
			mostrar_mensaje("Recoge la última piedra en el centro del pueblo.")
		"final":
			mostrar_final()
		"derrota":
			mostrar_robo_alma()
	if dialogo_final_automatico and not burbuja.visible:
		dialogo_final_automatico = false
	if fase == 1 and magos_carga > 0.0:
		escudo_recarga = 0.0
		magos_carga = CARGA_MAGIA
		audio_carga.play()
		mostrar_mensaje("¡MAGIA DOBLE! PREPARA T.")
	despues_dialogo = ""

func objeto(nombre: String,pos: Vector2,ruta: String,tipo: String,escala: float=2.0) -> Node2D:
	var n = Node2D.new()
	n.name = nombre
	n.position = pos
	n.z_index = 2
	mundo.add_child(n)
	var dibujo = Sprite2D.new()
	dibujo.name = "Sprite2D"
	dibujo.texture = load(ruta)
	dibujo.scale = Vector2.ONE*escala
	n.add_child(dibujo)
	n.set_meta("tipo",tipo)
	if tipo != "":
		objetos.append(n)
	return n

func registrar(n: Node2D,tipo: String) -> void:
	n.set_meta("tipo",tipo)
	objetos.append(n)

func limpiar_fase() -> void:
	if movimiento_camara != null and movimiento_camara.is_valid():
		movimiento_camara.kill()
	camara_cinematica = false
	camara.position = Vector2(144.0 / camara.zoom.x, 0)
	objetivo = null
	objetos.clear()
	for vecino in ["Bodyguard","DonPedro"]:
		var n = mapa.get_node_or_null(vecino) as Node2D
		if n != null:
			registrar(n,"vecino")
	for cofre in Pueblo.restaurar_cofres(mapa):
		registrar(cofre,"cofre_pueblo")
	enemigos.clear()
	proyectiles.clear()
	cristales.clear()
	fuego_orbital.clear()
	jefe = null
	advertencia_jefe = null
	rayo = null
	if is_instance_valid(mundo):
		mundo.hide()
		for colision in mundo.find_children("*","CollisionShape2D",true,false):
			colision.set_deferred("disabled",true)
		mundo.queue_free()
	mundo = Node2D.new()
	mundo.name = "EventosNivel3"
	mapa.add_child(mundo)
	registrar(mapa.get_node("Rosa"),"rosa")
	jugador.velocidad = 175.0
	carga_final = false
	colocando_final = false
	colocacion_final = 0.0
	dialogo_final_automatico = false
	epilogo_panel.hide()
	bajar_escudo()
	escudo_recarga = 0.0
	bolsa.clear()
	llevando_bloque = false
	jugador.cargando = false
	carga.hide()
	jugador.modulate = Color.WHITE
	jugador.retroceso = Vector2.ZERO
	golpe_timer = 0.0
	invulnerable = 0.0
	sonido_timer = 0.0
	sonido_impacto_timer = 0.0
	jefe_embestida_resuelta = false
	magos_timer = 5.5
	magos_carga = 0.0
	if is_instance_valid(audio_carga):
		audio_carga.stop()
	magos_aviso_visto = false
	marca_magia = null
	final_derrota = false
	alma_visual = null
	burbuja.hide()
	final_panel.hide()
	forja.hide()
	recetas.hide()
	mapa.set_meta("hitstop",0.0)
	modal = false
	terminado = false
	fallo = false
	adelantando = false
	jugador.bloqueado = false

func entrar_fase(nueva: int, repetir: bool=false, directa: bool=false) -> void:
	if repetir:
		Progreso.cofres_abiertos = checkpoint.get("cofres",Progreso.cofres_abiertos).duplicate()
		mochila = bool(checkpoint.get("mochila",mochila))
		Progreso.mochila_obtenida = mochila
	limpiar_fase()
	fase = nueva
	if fase > 0 and baul_abierto:
		objeto("BaulDeRosaAbierto",Vector2(650,112),OBJ+"cofre_abierto.png", "")
	tiempo = 0.0
	hora = INICIO[fase]
	if repetir:
		vida = 100.0
		energia = 100.0
		comida = maxi(4,int(checkpoint.get("comida",4)))
		recursos = checkpoint.get("recursos",recursos).duplicate()
	else:
		checkpoint = {"comida":comida,"recursos":recursos.duplicate(),"cofres":Progreso.cofres_abiertos.duplicate(),"mochila":mochila}
	if cambio_color != null and cambio_color.is_valid():
		cambio_color.kill()
	if fase == 0 or repetir:
		ambiente.color = COLOR_FASE[fase]
	else:
		cambio_color = create_tween()
		cambio_color.tween_property(ambiente,"color",COLOR_FASE[fase],1.0)
		temblor = 0.65
	if fase==0:
		hablo_rosa = false
		escudo_creado = false
		escudo_roto = false
		piedra_lista = false
		golpes_roca = 0
		construccion = 85.0
		jugador.position = Vector2(720,480)
		registrar(mapa.get_node("Mesa"),"mesa")
		registrar(mapa.get_node("Atrio"),"atrio")
		objeto("LoteMadera",Vector2(510,775),OBJ+"madera.png","madera")
		objeto("LoteCuerda",Vector2(692,710),OBJ+"cuerda.png","cuerda")
		var baul = objeto("BaulDeRosa",Vector2(650,112),OBJ+"cofre_mejorado.png","cofre")
		baul_abierto = false
		var rotulo_baul = Label.new()
		rotulo_baul.name = "RotuloBaul"
		rotulo_baul.text = "BAÚL DE ROSA"
		rotulo_baul.position = Vector2(-64,23)
		rotulo_baul.size = Vector2(128,18)
		rotulo_baul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rotulo_baul.add_theme_font_size_override("font_size",11)
		rotulo_baul.add_theme_color_override("font_color",Color("#fff0ce"))
		rotulo_baul.add_theme_color_override("font_outline_color",Color("#282026"))
		rotulo_baul.add_theme_constant_override("outline_size",4)
		rotulo_baul.material = material_visible()
		baul.add_child(rotulo_baul)
		var roca = objeto("RocaFinal",Vector2(940,390),OBJ+"roca.png","roca")
		roca.set_meta("golpes",0)
		objeto("ProvisionesExtra",Vector2(720,560),PAN,"comida")
		objeto("ProvisionesNorte",Vector2(790,150),PAN,"comida")
		objeto("ProvisionesSur",Vector2(890,760),PAN,"comida")
		cambiar_musica(AUDIO+"pack/05_musica/pacto_medianoche_loop.wav")
	elif fase==1:
		construccion = 90.0
		escudo_creado = true
		escudo_roto = false
		derrotados = 0
		oleada = 0
		# No teletransportar a Cantuña al colocar la piedra. Solo al probar o reintentar.
		if repetir or directa:
			jugador.position = Vector2(740,500)
		jefe = crear_personaje("Lucifer",Vector2(720,450),"lucifer.png",3.2)
		jefe.hide()
		iniciar_aparicion_lucifer()
	elif fase==2:
		escudo_creado = true
		escudo_roto = false
		construccion = 90.0
		cristales_rotos = 0
		jefe_vida = VIDA_JEFE
		fuego_timer = 3.0
		rayo_timer = 7.0
		rayo_aviso = 0.0
		jugador.position = Vector2(740,500)
		jefe = crear_personaje("Lucifer",Vector2(720,450),"lucifer.png",3.5)
		crear_cristales()
		objeto("ProvisionesCristales1",Vector2(515,200),PAN,"comida")
		objeto("ProvisionesCristales2",Vector2(920,780),PAN,"comida")
		for i in range(4):
			var orb = objeto("FuegoOrbital%d"%i,jefe.position,NUEVOS+"fuego.png", "",1.7).get_node("Sprite2D") as Sprite2D
			orb.material = material_visible()
			fuego_orbital.append(orb)
		cambiar_musica(MUSICA+"fase2.wav")
		mostrar_dialogos([["LUCIFER","¡Mis cristales me hacen invencible! No podrás detenerme.",jefe],["CANTUÑA","Cada cristal está protegido por un tronco en su base. Primero debo cortarlo con el HACHA [2], pulsando E dos veces.",jugador],["CANTUÑA","Con la base despejada, equipo el PICO [1] y pulso E tres veces sobre el cristal. Las marcas rojas anuncian el fuego.",jugador]],"fase2")
	elif fase==3:
		construccion = 90.0
		escudo_creado = true
		escudo_roto = false
		jefe_vida = VIDA_JEFE
		jefe_estado = "espera"
		jefe_timer = 1.0
		jefe_tipo = 3
		jugador.position = Vector2(735,540)
		jefe = crear_personaje("LuciferFinal",Vector2(720,450),"lucifer.png",4.6)
		jefe.get_node("Sprite2D").modulate = Color(1.0,0.55,0.52)
		sonar(MUSICA+"jefe_transformacion.wav",-10,true)
		temblor = 0.9
		cambiar_musica(MUSICA+"fase3.wav")
		# Reposición mínima para que un jugador que llega con poca comida no quede bloqueado.
		comida = maxi(comida,4)
		equipar("espada")
		mostrar_dialogos([["LUCIFER","¡Mis cristales han caído! Aún no conoces mi verdadero poder.",jefe],["CANTUÑA","Debo alternar el escudo y la espada. Su embestida dirigida solo se bloquea con T.",jugador],["CANTUÑA","Cuando retroceda, se prepara para embestir o lanzar fuego en todas direcciones. Atacaré cuando se detenga.",jugador]],"fase3")
	actualizar_hud()

# Pequeña cinemática: la cámara viaja al jefe y vuelve al jugador antes de combatir.
func iniciar_aparicion_lucifer() -> void:
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	camara_cinematica = true
	temblor = 0.0
	sonar(AUDIO+"pack/03_eventos/aparicion_lucifer.wav")
	cambiar_musica(MUSICA+"fase1.wav")
	var destino = jefe.global_position - jugador.global_position + Vector2(144.0 / camara.zoom.x, 0)
	movimiento_camara = create_tween()
	movimiento_camara.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	movimiento_camara.tween_property(camara, "position", destino, 1.8)
	movimiento_camara.tween_callback(revelar_lucifer)

func revelar_lucifer() -> void:
	if not is_instance_valid(jefe):
		volver_camara_al_jugador()
		return
	jefe.show()
	temblor = 0.55
	var charla: Array = []
	if aceptado and piedra_oculta:
		charla.append(["LUCIFER", "¡Una de las piedras ha desaparecido! Creíste que tus engaños me pasarían inadvertidos.", jefe])
		charla.append(["CANTUÑA", "Tu promesa era terminar todo el atrio. Si falta una piedra, mi alma seguirá siendo mía.", jugador])
		charla.append(["LUCIFER", "¡Entonces te arrebataré la victoria por la fuerza! No permitiré que llegues al amanecer.", jefe])
	else:
		charla.append(["LUCIFER", "Rechazaste mi ayuda y venciste a mis servidores. ¿Crees que te dejaré terminar la obra?", jefe])
		charla.append(["CANTUÑA", "No existe ningún pacto entre nosotros. Defenderé al pueblo y cumpliré mi palabra.", jugador])
		charla.append(["LUCIFER", "¡Nadie desafía a Lucifer! Si no aceptaste mi trato, pagarás por tu insolencia.", jefe])
	charla.append(["CANTUÑA", "Pulsa T para cubrirte 2,8 segundos. El escudo se recarga en dos segundos.", jugador])
	charla.append(["CANTUÑA", "Si bloqueo justo antes del impacto, recupero energía y libero una onda contra los diablillos.", jugador])
	charla.append(["CANTUÑA", "Equipa la ESPADA con 3. Acércate al enemigo y pulsa E para atacar.", jugador])
	mostrar_dialogos(charla, "fase1")

func volver_camara_al_jugador() -> void:
	modal = true
	jugador.bloqueado = true
	camara_cinematica = true
	movimiento_camara = create_tween()
	movimiento_camara.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	movimiento_camara.tween_property(camara, "position", Vector2(144.0 / camara.zoom.x, 0), 1.3)
	movimiento_camara.tween_callback(comenzar_combate)

func comenzar_combate() -> void:
	camara_cinematica = false
	modal = false
	jugador.bloqueado = false
	# La última herramienta usada para construir suele ser el pico.
	equipar("espada")
	iniciar_oleada()

func crear_personaje(nombre: String,pos: Vector2,archivo: String,escala: float) -> Node2D:
	var n = objeto(nombre,pos,PERSONAJES+archivo,"",escala)
	var sprite = n.get_node("Sprite2D") as Sprite2D
	sprite.hframes = 3
	sprite.vframes = 4
	sprite.position.y = -12
	n.z_index = 4
	return n

func crear_cristales() -> void:
	var posiciones = [Vector2(315,240),Vector2(1250,445),Vector2(1190,765),Vector2(295,490)]
	for i in range(4):
		var c = objeto("Cristal%d"%i,posiciones[i],NUEVOS+"cristal.png","cristal",1.65)
		c.set_meta("indice",i)
		c.get_node("Sprite2D").material = material_visible()
		var tronco = objeto("TroncoCristal%d"%i,posiciones[i]+Vector2(0,53),OBJ+"tronco.png","tronco",1.5)
		tronco.set_meta("indice",i)
		var cuerpo = StaticBody2D.new()
		cuerpo.name = "Obstaculo"
		var forma = CollisionShape2D.new()
		forma.name = "CollisionShape2D"
		var rect = RectangleShape2D.new()
		rect.size = Vector2(56,26)
		forma.shape = rect
		cuerpo.add_child(forma)
		tronco.add_child(cuerpo)
		cristales.append({"nodo":c,"tronco":tronco,"cortes":0,"golpes":0,"roto":false})

func iniciar_oleada() -> void:
	if is_instance_valid(jefe):
		jefe.hide()
	oleada += 1
	for i in range(4):
		var tipos = [1, 1, 0, 1] if oleada == 1 else [1, 2, 1, 1]
		crear_enemigo(tipos[i],posicion_aparicion(i))
	if oleada == 1:
		crear_enemigo(3,limitar(jugador.position + Vector2(-310,-175)))
		crear_enemigo(3,limitar(jugador.position + Vector2(310,175)))
	mostrar_mensaje("¡Oleada %d/2! Usa tu espada y el escudo." % oleada)

func posicion_aparicion(i: int) -> Vector2:
	var angulo = float(i)*TAU/4.0 + animacion*0.03
	var p = jugador.position + Vector2.from_angle(angulo)*230.0
	return limitar(p)

func crear_enemigo(tipo: int,pos: Vector2) -> void:
	if enemigos.size()>=6:
		return
	var archivos = ["diablillo_chispa.png","diablillo_brasa.png","diablillo_ceniza.png","diablillo_sombra.png"]
	var nombres = ["CUERPO A CUERPO","DISTANCIA","EMBESTIDA","MAGO PROTEGIDO"]
	var n = crear_personaje("Diablillo",pos,archivos[tipo],2.05 if tipo == 3 else 1.8)
	n.get_node("Sprite2D").modulate = [Color("#ffb0a0"),Color("#ffd38a"),Color("#9bd9ff"),Color("#c5a3ff")][tipo]
	if tipo == 3:
		var circulo = marca_circulo(pos,34.0)
		circulo.default_color = Color("#b8a2ff")
		circulo.reparent(n)
		circulo.position = Vector2.ZERO
		circulo.name = "BarreraMago"
	# Símbolo y color del rol: reconocibles incluso sin leer el texto.
	var marca_rol = Polygon2D.new()
	marca_rol.position = Vector2(0,-72)
	marca_rol.color = [Color("#f69580"),Color("#ffd078"),Color("#93d5ff"),Color("#d5b0ff")][tipo]
	marca_rol.material = material_visible()
	if tipo == 0:
		marca_rol.polygon = PackedVector2Array([Vector2(-5,5),Vector2(-5,-5),Vector2(5,-5),Vector2(5,5)])
	elif tipo == 1:
		marca_rol.polygon = PackedVector2Array([Vector2(0,-7),Vector2(6,0),Vector2(0,7),Vector2(-6,0)])
	elif tipo == 2:
		marca_rol.polygon = PackedVector2Array([Vector2(-7,-5),Vector2(1,-5),Vector2(7,0),Vector2(1,5),Vector2(-7,5),Vector2(-1,0)])
	else:
		marca_rol.polygon = PackedVector2Array([Vector2(0,-8),Vector2(6,-2),Vector2(4,6),Vector2(-4,6),Vector2(-6,-2)])
	n.add_child(marca_rol)
	var barra = Line2D.new()
	barra.width = 4.0
	barra.material = material_visible()
	barra.default_color = Color("#82ba79")
	barra.points = PackedVector2Array([Vector2(-17,-42),Vector2(17,-42)])
	n.add_child(barra)
	var estado = Label.new()
	estado.position = Vector2(-62,-62)
	estado.size = Vector2(124,16)
	estado.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	estado.add_theme_font_size_override("font_size",10)
	estado.add_theme_color_override("font_color",Color("#fff0ce"))
	estado.add_theme_color_override("font_outline_color",Color("#282026"))
	estado.add_theme_constant_override("outline_size",4)
	estado.text = nombres[tipo]
	estado.material = material_visible()
	n.add_child(estado)
	enemigos.append({"nodo":n,"tipo":tipo,"vida":3,"timer":1.0+randf(),"estado":"busca","destino":pos,"barra":barra,"rotulo":estado,"marca":null})

func limitar(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x,25,1410),clampf(p.y,75,880))

func mover(n: Node2D,p: Vector2,vel: float,delta: float) -> void:
	var dir = p-n.position
	var sprite = n.get_node_or_null("Sprite2D") as Sprite2D
	if dir.length()>2:
		n.position = limitar(n.position.move_toward(p,vel*delta))
		if sprite!=null and sprite.hframes==3:
			var fila = 2 if dir.x>0 else 1
			if absf(dir.y)>absf(dir.x):
				fila=0 if dir.y>0 else 3
			sprite.frame = fila*3+int(animacion*7.0)%3

func material_visible() -> CanvasItemMaterial:
	var material_luz = CanvasItemMaterial.new()
	material_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return material_luz

func marca_circulo(pos: Vector2,radio: float) -> Line2D:
	var linea = Line2D.new()
	linea.position = pos
	linea.z_index = 5
	linea.material = material_visible()
	linea.width = 4
	linea.default_color = Color("#ff775e")
	for i in range(33):
		linea.add_point(Vector2.from_angle(float(i)*TAU/32.0)*radio)
	mundo.add_child(linea)
	return linea

func marca_linea(origen: Vector2,destino: Vector2) -> Line2D:
	var linea = Line2D.new()
	linea.z_index = 5
	linea.material = material_visible()
	linea.width = 7
	linea.default_color = Color(1.0,0.34,0.25,0.85)
	linea.points = PackedVector2Array([origen,destino])
	mundo.add_child(linea)
	return linea

func borrar_marca(n) -> void:
	if is_instance_valid(n):
		n.hide()
		n.queue_free()

func lanzar_fuego(pos: Vector2,destino: Vector2,vel: float,danio: float,dirigido: bool=false) -> void:
	var n = objeto("Proyectil",pos,NUEVOS+"fuego.png","",1.4)
	n.z_index=5
	n.get_node("Sprite2D").material = material_visible()
	var dir = (destino-pos).normalized()
	if dir==Vector2.ZERO:
		dir=Vector2.DOWN
	proyectiles.append({"nodo":n,"vel":dir*vel,"danio":danio,"tiempo":5.0,"dirigido":dirigido})
	if dirigido:
		n.get_node("Sprite2D").modulate = Color("#ffb2d9")
		n.scale = Vector2.ONE*1.25
	if sonido_timer<=0.0:
		sonar(MUSICA+"fuego.wav",-16,true)
		sonido_timer=0.5

# El proyectil bloqueado estalla y resta un punto a cada diablillo cercano (de tres).
func onda_escudo(pos: Vector2) -> void:
	registrar_bloqueo()
	var onda = marca_circulo(pos, 70.0)
	onda.default_color = Color("#bce8df")
	var pulso = onda.create_tween().set_parallel(true)
	pulso.tween_property(onda,"scale",Vector2(1.35,1.35),0.25)
	pulso.tween_property(onda,"modulate:a",0.0,0.25)
	pulso.chain().tween_callback(onda.queue_free)
	for i in range(enemigos.size()-1,-1,-1):
		var dato = enemigos[i]
		var n = dato["nodo"] as Node2D
		if is_instance_valid(n) and n.position.distance_to(pos) <= 95.0:
			danar_diablillo(i,1)

func magos_protegidos() -> bool:
	if oleada < 2:
		return true
	for dato in enemigos:
		if int(dato["tipo"]) != 3:
			return true
	return false

func actualizar_magos(delta: float) -> void:
	var magos: Array[Node2D] = []
	var protegidos = magos_protegidos()
	for dato in enemigos:
		if int(dato["tipo"]) == 3:
			var n = dato["nodo"] as Node2D
			magos.append(n)
			dato["rotulo"].text = "MAGO · PROTEGIDO" if protegidos else "MAGO · VULNERABLE"
			var barrera = n.get_node_or_null("BarreraMago") as Line2D
			if barrera != null:
				barrera.visible = protegidos
			if n.position.distance_to(jugador.position) > 340.0:
				mover(n,jugador.position,82.0,delta)
			elif n.position.distance_to(jugador.position) < 190.0:
				mover(n,n.position+(n.position-jugador.position).normalized()*80.0,65.0,delta)
	if magos.size() < 2:
		magos_carga = 0.0
		if audio_carga.playing:
			audio_carga.stop()
		borrar_marca(marca_magia)
		marca_magia = null
		# Un mago superviviente sigue lanzando proyectiles normales.
		magos_timer -= delta
		if magos.size() == 1 and magos_timer <= 0.0:
			magos_timer = 2.0
			audio_magia_disparo.play()
			lanzar_fuego(magos[0].position,jugador.position,220,10)
		return
	if magos_carga > 0.0:
		magos_carga -= delta
		if is_instance_valid(marca_magia):
			marca_magia.position = jugador.position
		if magos_carga <= 0.0:
			borrar_marca(marca_magia)
			marca_magia = null
			audio_carga.stop()
			audio_magia_disparo.play()
			# Ambos magos concentran su energía en una esfera grande que sigue al jugador.
			var origen = magos[0].position.lerp(magos[1].position,0.5)
			if origen.distance_to(jugador.position) < 150.0:
				origen = magos[0].position
			for mago in magos:
				var descarga = marca_linea(mago.position,origen)
				descarga.default_color = Color("#d8aaff")
				var desvanecer = descarga.create_tween()
				desvanecer.tween_property(descarga,"modulate:a",0.0,0.35)
				desvanecer.tween_callback(descarga.queue_free)
			lanzar_fuego(origen,jugador.position,620.0,32.0,true)
			var especial = proyectiles[proyectiles.size()-1]
			especial["magia_doble"] = true
			especial["tiempo"] = 1.35
			var esfera = especial["nodo"] as Node2D
			esfera.scale = Vector2.ONE*3.6
			esfera.get_node("Sprite2D").modulate = Color("#d7a5ff")
			mostrar_mensaje("¡ATAQUE COMBINADO! BLOQUEA CON T")
			magos_timer = 5.2
		return
	magos_timer -= delta
	if magos_timer <= 0.0:
		magos_carga = CARGA_MAGIA
		if not escudo_activo:
			escudo_recarga = minf(escudo_recarga,0.65)
		marca_magia = marca_circulo(jugador.position,58.0)
		marca_magia.default_color = Color("#e1b2ff")
		mostrar_mensaje("¡MAGIA DOBLE! PREPARA T.")
		if not magos_aviso_visto:
			magos_aviso_visto = true
			mostrar_dialogos([["CANTUÑA","¡Los dos magos concentran su poder! Esa esfera me perseguirá. Debo cubrirme con T antes del impacto.",jugador],["CANTUÑA","Sus barreras siguen intactas. Primero venceré a los demás diablillos; después podré derrotar a los magos.",jugador]],"")
		else:
			audio_carga.play()

func danar_diablillo(i: int, cantidad: int) -> void:
	if i < 0 or i >= enemigos.size():
		return
	var dato = enemigos[i]
	if int(dato["tipo"]) == 3 and magos_protegidos():
		return
	var n = dato["nodo"] as Node2D
	CombateVisual.impacto(mapa,n.position,"-%d" % cantidad,Color("#ffe0a5"),n)
	dato["vida"] = maxi(0,int(dato["vida"]) - cantidad)
	CombateVisual.hitstop(mapa,0.045)
	dato["barra"].points = PackedVector2Array([Vector2(-17,-42),Vector2(-17+34.0*float(dato["vida"])/3.0,-42)])
	if int(dato["vida"]) == 0:
		borrar_marca(dato["marca"])
		CombateVisual.desaparecer(n)
		Progreso.enemigos_derrotados += 1
		enemigos.remove_at(i)
		if fase == 1:
			derrotados += 1

func actualizar_proyectiles(delta: float) -> void:
	for i in range(proyectiles.size()-1,-1,-1):
		var dato = proyectiles[i]
		var n = dato["nodo"] as Node2D
		var velocidad_proyectil: Vector2 = dato["vel"]
		if bool(dato.get("dirigido",false)):
			var rumbo = (jugador.position-n.position).normalized()
			velocidad_proyectil = rumbo*velocidad_proyectil.length()
			dato["vel"] = velocidad_proyectil
		n.position += velocidad_proyectil*delta
		dato["tiempo"] -= delta
		var especial = bool(dato.get("magia_doble",false))
		var impacto = n.position.distance_to(jugador.position) < (48.0 if especial else 24.0)
		# La magia combinada no se evade corriendo: al terminar su vuelo alcanza al jugador.
		if especial and float(dato["tiempo"]) <= 0.0:
			impacto = true
		if impacto:
			var cubierto = escudo_activo and not escudo_roto
			sonar_impacto_proyectil(cubierto)
			if cubierto:
				onda_escudo(jugador.position)
				if especial:
					mostrar_mensaje("¡MAGIA DOBLE BLOQUEADA!")
			else:
				if especial:
					invulnerable = 0.0
					mostrar_mensaje("¡La magia doble atravesó tu defensa! Usa T.")
				recibir_danio(float(dato["danio"]),not especial)
		if impacto or float(dato["tiempo"])<=0.0:
			n.queue_free()
			proyectiles.remove_at(i)
		if fallo:
			return

func actualizar_enemigos(delta: float) -> void:
	for dato in enemigos:
		var n = dato["nodo"] as Node2D
		var tipo = int(dato["tipo"])
		if tipo == 3:
			continue
		var estado = str(dato["estado"])
		var dist = n.position.distance_to(jugador.position)
		if dist < 120.0 and sonido_timer <= 0.0:
			sonar(AUDIO+"complementos/diablillos.wav",-25,true)
			sonido_timer = 4.5
		dato["timer"] = float(dato["timer"])-delta * (Progreso.factor_ataques() if estado in ["busca", "pausa"] else 1.0)
		match estado:
			"busca":
				for otro in enemigos:
					var vecino = otro["nodo"] as Node2D
					if vecino == n:
						continue
					var separacion = n.position - vecino.position
					if separacion.length() > 0.1 and separacion.length() < 29.0:
						n.position = limitar(n.position + separacion.normalized()*24.0*delta)
				if tipo==1 and dist<125:
					mover(n,n.position+(n.position-jugador.position).normalized()*75,65,delta)
				elif dist>(180 if tipo==1 else (115 if tipo==2 else 40)):
					mover(n,jugador.position,86 if tipo==2 else 76,delta)
				if float(dato["timer"])<=0 and dist<(250 if tipo==1 else (155 if tipo==2 else 58)):
					dato["estado"]="aviso"
					dato["timer"]=0.75
					dato["destino"]=jugador.position
					if tipo==2:
						dato["marca"]=marca_linea(n.position,jugador.position)
					else:
						dato["marca"]=marca_circulo(n.position,48 if tipo==0 else 25)
			"aviso":
				if float(dato["timer"])<=0:
					borrar_marca(dato["marca"])
					dato["marca"]=null
					if tipo==1:
						lanzar_fuego(n.position,dato["destino"],225,8)
					elif tipo==0 and dist<59:
						recibir_danio(7,true)
					if tipo==2:
						dato["estado"]="embiste"
						dato["timer"]=0.48
					else:
						dato["estado"]="pausa"
						dato["timer"]=1.65 if tipo==0 else 1.05
			"embiste":
				mover(n,dato["destino"],300,delta)
				if n.position.distance_to(jugador.position)<35:
					recibir_danio(10,true)
				if float(dato["timer"])<=0:
					dato["estado"]="pausa"
					dato["timer"]=1.4
			"pausa":
				if float(dato["timer"])<=0:
					dato["estado"]="busca"
					dato["timer"]=0.6
		dato["rotulo"].text = "¡ATACA!" if dato["estado"]=="aviso" else (["CUERPO A CUERPO","DISTANCIA","EMBESTIDA"][tipo])
		if fallo:
			return
	if fase == 1:
		var comunes = 0
		for dato in enemigos:
			if int(dato["tipo"]) != 3:
				comunes += 1
		if oleada == 1 and comunes == 0:
			iniciar_oleada()
		elif enemigos.is_empty() and derrotados >= 10:
			entrar_fase(2)
			return
		actualizar_magos(delta)

func recibir_danio(cantidad: float,bloqueable: bool,empuje: float = 0.0) -> void:
	if invulnerable>0.0 or modal or terminado or fallo:
		return
	if escudo_activo and bloqueable:
		if sonido_timer<=0.0:
			sonar_impacto_proyectil(true)
			sonido_timer=0.45
		registrar_bloqueo()
		invulnerable=0.25
		return
	cantidad *= Progreso.factor_danio()
	CombateVisual.impacto(mapa,jugador.position,"-%d" % roundi(cantidad),Color("#ffa097"),jugador)
	vida=maxf(0,vida-cantidad)
	if cantidad >= 17.0:
		CombateVisual.hitstop(mapa,0.055)
	if empuje > 0.0 and is_instance_valid(jefe):
		jugador.empujar(jefe.global_position, empuje)
		temblor = maxf(temblor, 0.24)
	invulnerable=0.9
	jugador.modulate=Color(1,0.5,0.5)
	sonar(MUSICA+"golpe_jefe.wav" if fase==3 else AUDIO+"complementos/ataque_diablillo.wav",-6,true)
	if vida<=0:
		perder("Cantuña ha caído.")

func actualizar_fase2(delta: float) -> void:
	for i in range(fuego_orbital.size()):
		fuego_orbital[i].position = Vector2.from_angle(animacion*1.8+float(i)*TAU/4.0)*75
	fuego_timer -= delta * Progreso.factor_ataques()
	if fuego_timer<=0:
		fuego_timer=1.95
		sonar_jefe("fuego")
		lanzar_fuego(jefe.position,jugador.position,230,11)
	rayo_timer -= delta * Progreso.factor_ataques()
	if rayo_timer<=0 and rayo_aviso<=0:
		rayo_timer=6.0
		rayo_punto=jugador.position
		rayo=marca_circulo(rayo_punto,62)
		rayo_aviso=1.15
		sonar_jefe("rayo")
	if rayo_aviso>0:
		rayo_aviso-=delta
		if rayo_aviso<=0:
			borrar_marca(rayo)
			rayo=null
			sonar(MUSICA+"golpe_jefe.wav",-12,true)
			if jugador.position.distance_to(rayo_punto)<65:
				recibir_danio(16,false,180.0)

# Patrón alternado: embestida, fuego, garra, lluvia de fuego. El escudo dura hasta 80/160.
func actualizar_jefe(delta: float) -> void:
	jefe_timer -= delta * (Progreso.factor_ataques() if jefe_estado == "espera" else 1.0)
	match jefe_estado:
		"espera":
			var distancia = jefe.position.distance_to(jugador.position)
			if distancia > 95.0:
				mover(jefe,jugador.position,145.0,delta)
			if jefe_timer <= 0.0:
				jefe_tipo = (jefe_tipo + 1) % 4
				jefe_origen = jefe.position
				jefe_destino = jugador.position
				jefe_estado = "aviso"
				jefe_timer = 0.85 if jefe_tipo == 0 else 0.70
				jefe_embestida_resuelta = false
				if jefe_tipo in [0,1]:
					var alejamiento = (jefe.position-jugador.position).normalized()
					if alejamiento == Vector2.ZERO:
						alejamiento = Vector2.UP
					jefe_origen = limitar(jefe.position + alejamiento*(130.0 if jefe_tipo == 0 else 155.0))
					jefe_estado = "retrocede"
					jefe_timer = 0.32 if jefe_tipo == 0 else 0.42
					sonar_jefe("embestida" if jefe_tipo == 0 else "fuego")
					mostrar_mensaje("¡Prepara el escudo!" if not escudo_roto else "¡Aléjate de la trayectoria!")
				elif jefe_tipo == 2:
					advertencia_jefe = marca_circulo(jefe.position,83)
					sonar_jefe("garra")
				else:
					advertencia_jefe = marca_circulo(jefe_destino,75)
					sonar_jefe("rayo")
		"retrocede":
			mover(jefe,jefe_origen,520.0,delta)
			if jefe_timer <= 0.0:
				jefe_estado = "aviso"
				jefe_destino = jugador.position
				jefe_timer = 0.85 if jefe_tipo == 0 else 1.15
				if jefe_tipo == 0:
					advertencia_jefe = marca_linea(jefe.position,jefe_destino)
					mostrar_mensaje("¡EMBESTIDA! ESQUIVA." if escudo_roto else "¡EMBESTIDA DIRIGIDA! Pulsa T para bloquear.")
				else:
					advertencia_jefe = marca_circulo(jefe.position,85.0)
					temblor = 0.85
					mostrar_mensaje("¡LLUVIA DE FUEGO! Busca los huecos." if escudo_roto else "¡LLUVIA DE FUEGO! PULSA T.")
		"aviso":
			if jefe_timer <= 0.0:
				borrar_marca(advertencia_jefe)
				advertencia_jefe = null
				if jefe_tipo == 0:
					jefe_estado = "embiste"
					jefe_timer = 0.65
				elif jefe_tipo == 1:
					var rumbo = (jefe_destino-jefe.position).normalized()
					if rumbo == Vector2.ZERO:
						rumbo = Vector2.DOWN
					# Primera mitad: anillo completo y proyectil dirigido. Tras la ruptura quedan huecos amplios.
					var cantidad = 12 if not escudo_roto else 8
					for i in range(cantidad):
						var direccion = rumbo.rotated(float(i)*TAU/float(cantidad))
						lanzar_fuego(jefe.position,jefe.position+direccion*200.0,255,12)
					if not escudo_roto:
						lanzar_fuego(jefe.position,jugador.position,350,15,true)
					jefe_estado = "expuesto"
					jefe_timer = 2.0
				elif jefe_tipo == 2:
					if jugador.position.distance_to(jefe.position) < 87.0:
						recibir_danio(19,true,180.0)
					jefe_estado = "expuesto"
					jefe_timer = 1.55
				else:
					var efecto = marca_circulo(jefe_destino,75)
					efecto.default_color = Color("#ffcf70")
					var salida = efecto.create_tween()
					salida.tween_property(efecto,"modulate:a",0.0,0.25)
					salida.tween_callback(efecto.queue_free)
					if jugador.position.distance_to(jefe_destino) < 75:
						recibir_danio(21,false,240.0)
					jefe_estado = "expuesto"
					jefe_timer = 1.55
				temblor = maxf(temblor,0.25)
		"embiste":
			# Antes de la ruptura sigue al jugador, después va al lugar marcado.
			var destino = jefe_destino if escudo_roto else jugador.position
			mover(jefe,destino,820.0,delta)
			var contacto = jugador.position.distance_to(jefe.position)<52.0
			if not jefe_embestida_resuelta and (contacto or (not escudo_roto and jefe_timer<=0.0)):
				jefe_embestida_resuelta = true
				if escudo_activo and not escudo_roto:
					sonar_impacto_proyectil(true)
					jugador.empujar(jefe.global_position, 340.0)
					registrar_bloqueo()
					CombateVisual.hitstop(mapa,0.065)
					bajar_escudo()
					temblor = maxf(temblor, 0.34)
					mostrar_mensaje("¡Embestida bloqueada! El impacto te hizo retroceder: contraataca con E.")
				else:
					# La embestida dirigida exige escudo, no se evita por inmunidad de un roce anterior.
					if not escudo_roto:
						invulnerable = 0.0
					recibir_danio(25,false,380.0)
				jefe_estado = "expuesto"
				jefe_timer = 1.55
			elif jefe_timer <= 0.0:
				jefe_estado = "expuesto"
				jefe_timer = 1.55
		"expuesto":
			if jefe_timer <= 0.0:
				jefe_estado = "espera"
				jefe_timer = 0.43 if escudo_roto else 0.58
	if is_instance_valid(jefe):
		jefe.get_node("Sprite2D").modulate = Color(1,0.85,0.75) if jefe_estado=="expuesto" else (Color(1.0,0.18,0.18) if jefe_tipo==1 and jefe_estado=="aviso" else Color(1,0.55,0.52))

func romper_escudo_final() -> void:
	if escudo_roto:
		return
	bajar_escudo()
	escudo_roto = true
	escudo_recarga = 0.0
	sonar(MUSICA+"trueno_escudo_v11.wav",-4,true)
	temblor = 1.15
	# La conversación detiene reloj y ataques; al terminar, Lucifer queda expuesto.
	jefe_estado = "expuesto"
	jefe_timer = 1.65
	for dato in proyectiles:
		var n = dato["nodo"] as Node2D
		if is_instance_valid(n):
			n.hide()
			n.queue_free()
	proyectiles.clear()
	mostrar_dialogos([["LUCIFER","¡La mitad de mi fuerza...! No toleraré que sigas protegiéndote. ¡Romperé ese escudo!",jefe],["CANTUÑA","El escudo se rompió. Ahora sus embestidas van hacia la marca: debo esquivarlas y contraatacar.",jugador]],"segunda_mitad")

func activar_escudo() -> void:
	if not escudo_creado or escudo_roto:
		mostrar_mensaje("El escudo está roto." if escudo_roto else "Primero descubre la receta del taller.")
		return
	if escudo_activo:
		bajar_escudo()
		return
	if escudo_recarga>0:
		mostrar_mensaje("Escudo recargando: %.1f s." % escudo_recarga)
		return
	if energia < Progreso.costo_energia(8):
		mostrar_mensaje("Necesitas %d de energía. Come con 4." % Progreso.costo_energia(8))
		return
	energia -= Progreso.costo_energia(8)
	escudo_activo=true
	perfecto_disponible = true
	escudo_tiempo=Progreso.duracion_escudo()
	escudo_visual.show()
	actualizar_escudo_visual()
	jugador.ocultar_equipo = true
	jugador.actualizar_equipo_visual()

# El escudo queda junto a la mano y detrás del cuerpo al mirar al norte.
func actualizar_escudo_visual() -> void:
	var lado = clampi(int(jugador.fila),0,3)
	var lados = [Vector2(3,-7),Vector2(-20,-12),Vector2(20,-12),Vector2(12,-25)]
	var paso = sin(float(jugador.tiempo_animacion)*14.0)*1.4 if jugador.velocity.length()>8.0 else 0.0
	escudo_visual.position = lados[lado] + Vector2(0,paso)
	escudo_visual.flip_h = lado == 1
	escudo_visual.scale = Vector2(0.98,1.18) if lado in [1,2] else Vector2(1.18,1.18)
	escudo_visual.z_index = -1 if lado == 3 else 2

func bajar_escudo() -> void:
	if escudo_activo:
		escudo_recarga=RECARGA_ESCUDO
	escudo_activo=false
	perfecto_disponible = false
	escudo_tiempo=0.0
	jugador.ocultar_equipo = false
	jugador.actualizar_equipo_visual()
	if is_instance_valid(escudo_visual):
		escudo_visual.hide()

# El objetivo de combate se calcula con la misma distancia que el indicador.
func enemigo_cercano() -> Node2D:
	var cercano: Node2D = null
	var distancia = ALCANCE_ESPADA
	for dato in enemigos:
		var n = dato["nodo"] as Node2D
		if not is_instance_valid(n) or not n.is_visible_in_tree():
			continue
		var d = jugador.global_position.distance_to(n.global_position)
		if d < distancia:
			distancia = d
			cercano = n
	if fase == 3 and is_instance_valid(jefe) and jugador.global_position.distance_to(jefe.global_position) < 105.0:
		cercano = jefe
	return cercano

func atacar() -> bool:
	if fase not in [1,2,3]:
		return false
	var blanco = enemigo_cercano()
	if not is_instance_valid(blanco):
		return false
	if herramienta != "espada":
		mostrar_mensaje("Equipa la ESPADA con 3 para atacar.")
		return true
	if escudo_activo:
		mostrar_mensaje("Pulsa T para bajar el escudo antes de atacar.")
		return true
	if golpe_timer > 0.0:
		return true
	if energia < Progreso.costo_energia(4):
		mostrar_mensaje("No tienes energía. Come con 4.")
		return true
	golpe_timer = 0.48
	energia -= Progreso.costo_energia(4)
	sonar(AUDIO+"complementos/espada.wav",-8)
	jugador.mostrar_corte(blanco.global_position)
	if blanco == jefe:
		if jefe_estado != "expuesto":
			mostrar_mensaje("¡Esquiva! Ataca cuando Lucifer quede expuesto.")
		else:
			var calidad = float(Progreso.calidades.get("espada",100))
			var dano = 7.0 + 3.0 * clampf(calidad/100.0,0,1)
			CombateVisual.impacto(mapa,jefe.position,"-%d" % roundi(dano),Color("#ffe0a5"),jefe)
			jefe_vida = maxf(0, jefe_vida - dano)
			CombateVisual.hitstop(mapa,0.065)
			if jefe_vida <= 0:
				ganar()
			elif jefe_vida <= VIDA_JEFE * 0.5 and not escudo_roto:
				romper_escudo_final()
		return true
	for i in range(enemigos.size()):
		var dato = enemigos[i]
		if dato["nodo"] != blanco:
			continue
		if int(dato["tipo"]) == 3 and magos_protegidos():
			mostrar_mensaje("¡Barrera mágica! Derrota primero a los demás diablillos.")
			sonar_impacto_proyectil(true)
			return true
		var restante = int(dato["vida"]) - 1
		danar_diablillo(i,1)
		mostrar_mensaje("¡Diablillo derrotado!" if restante <= 0 else "Diablillo: %d/3 de vida." % restante)
		if restante <= 0:
			if sonido_timer <= 0.0:
				sonar(AUDIO+"complementos/diablillos.wav",-23,true)
				sonido_timer = 2.0
		else:
			blanco.position = limitar(blanco.position+(blanco.position-jugador.position).normalized()*14)
		return true
	return false

func actualizar_objetivo() -> void:
	objetivo = null
	var cerca = 90.0
	for n in objetos:
		if not is_instance_valid(n) or not n.is_visible_in_tree():
			continue
		var d = jugador.global_position.distance_to(n.global_position)
		if d < cerca:
			objetivo = n
			cerca = d
	var enemigo = enemigo_cercano() if fase in [1,2,3] else null
	# El combate tiene prioridad con la espada, salvo una conversación más próxima.
	var rosa_cercana = is_instance_valid(objetivo) and str(objetivo.get_meta("tipo","")) == "rosa"
	var atacar_primero = is_instance_valid(enemigo) and (not is_instance_valid(objetivo) or (herramienta == "espada" and (not rosa_cercana or jugador.global_position.distance_to(enemigo.global_position) < cerca)))
	if atacar_primero:
		objetivo = enemigo
		indicador_texto.text = "[E] ATACAR" if herramienta == "espada" else "[3] EQUIPAR ESPADA"
		var punto = enemigo.get_global_transform_with_canvas().origin
		indicador.position = Vector2(clampf(punto.x-88,8,680),clampf(punto.y-106,136,540))
		indicador.show()
	elif is_instance_valid(objetivo):
		var tipo = str(objetivo.get_meta("tipo",""))
		var textos = {"rosa":"HABLAR / DESCANSAR","mesa":"FABRICAR","atrio":"COLOCAR","cofre":"ABRIR BAÚL","roca":"PICAR","tronco":"CORTAR BASE","cristal":"ROMPER CRISTAL","comida":"RECOGER PAN","vecino":"HABLAR","cofre_pueblo":"ABRIR COFRE","piedra_final":"RECOGER ÚLTIMA ROCA","atrio_final":"COLOCAR ÚLTIMA ROCA"}
		indicador_texto.text = "[E] " + str(textos.get(tipo,"RECOGER"))
		var p = objetivo.get_global_transform_with_canvas().origin
		indicador.position = Vector2(clampf(p.x-88,8,680),clampf(p.y-75,65,540))
		indicador.show()
	else:
		indicador.hide()

func mostrar_pista_contextual() -> void:
	if modal or terminado or fallo:
		return
	if fase == 0:
		if not hablo_rosa:
			mostrar_mensaje("Pista: habla con Doña Rosa para descubrir qué material ocultó y cómo protegerte.")
		elif not baul_abierto and recursos["metal"] < 1:
			mostrar_mensaje("Pista: busca el baúl oculto al norte y ábrelo con E para conseguir el metal.")
		elif not bolsa.is_empty():
			mostrar_mensaje("Pista: lleva tus materiales a la mesa del taller y pulsa E para entregarlos.")
		elif not escudo_creado and (recursos["madera"] < 2 or recursos["cuerda"] < 1 or recursos["metal"] < 1):
			mostrar_mensaje("Pista: reúne 2 de madera, 1 cuerda y 1 metal para la receta del taller.")
		elif not escudo_creado:
			mostrar_mensaje("Pista: vuelve a la mesa. Allí podrás elegir la receta antes de ir al atrio.")
		elif not piedra_lista:
			mostrar_mensaje("Pista: usa el PICO [1]. Primero retira la base de tronco y luego pica la roca para sacar el bloque.")
	elif fase == 1:
		mostrar_mensaje("Pista: usa T para cubrirte con el escudo. Después contraataca con la espada [3].")
	elif fase == 2:
		mostrar_mensaje("Pista: cada cristal tiene una base de tronco. Primero corta la base con el HACHA [2] y después rompe el cristal con el PICO [1].")
	elif fase == 3:
		mostrar_mensaje("Pista: bloquea la embestida con T mientras el escudo siga intacto. Cuando se rompa, esquiva y ataca al detenerse.")

func recoger_lote(tipo: String,n: Node2D) -> void:
	if not hablo_rosa:
		mostrar_mensaje("Primero habla con Doña Rosa.")
		return
	if llevando_bloque or bolsa.size()>=(3 if mochila else 1):
		mostrar_mensaje("Lleva primero tus materiales a la mesa.")
		return
	bolsa.append(tipo)
	if n.get_meta("tipo")=="cofre":
		n.get_node("Sprite2D").texture=load(OBJ+"cofre_abierto.png")
		baul_abierto = true
		var rotulo_baul = n.get_node_or_null("RotuloBaul") as Label
		if rotulo_baul != null:
			rotulo_baul.text = "BAÚL ABIERTO"
		objetos.erase(n)
		sonar(AUDIO+"complementos/cofre.wav")
	else:
		n.hide()
		sonar(AUDIO+"recoger.wav")
	carga.texture=load(ruta_material(tipo))
	jugador.cargando=true
	carga.show()
	mostrar_mensaje("Lote de %s recogido. Llévalo a la mesa."%tipo)

func interactuar() -> void:
	if not is_instance_valid(objetivo) or not objetivo.is_visible_in_tree() or not objetos.has(objetivo):
		mostrar_mensaje("Acércate a un objeto con [E].")
		return
	var n=objetivo
	var tipo=str(n.get_meta("tipo",""))
	if escudo_activo and tipo != "rosa":
		mostrar_mensaje("Baja el escudo para interactuar.")
		return
	match tipo:
		"piedra_final":
			if carga_final:
				return
			carga_final = true
			n.hide()
			objetos.erase(n)
			jugador.cargando = true
			jugador.velocidad = 102.0
			carga.texture = load(OBJ+"bloque.png")
			carga.show()
			sonar(AUDIO+"recoger.wav")
			mostrar_dialogos([["CANTUÑA","Estoy agotado... Esta última piedra pesa demasiado. Pero el pueblo me espera.",jugador]], "")
		"atrio_final":
			if not carga_final:
				mostrar_mensaje("Recoge la piedra que dejó Lucifer en el centro del mapa.")
				return
			colocando_final = true
			indicador.hide()
			jugador.bloqueado = true
			epilogo_panel.show()
		"cofre_pueblo":
			Pueblo.abrir_cofre(n)
			objetos.erase(n)
			if n.get_meta("recompensa", "comida") == "mochila" and not mochila:
				mochila = true
				Progreso.mochila_obtenida = true
				mostrar_mensaje("¡Mochila encontrada!")
			else:
				var panes = Progreso.panes_cofre(str(n.name))
				comida += panes
				mostrar_mensaje("¡Cofre abierto! Obtuviste %d de pan." % panes)
			sonar(AUDIO+"complementos/cofre.wav")
		"vecino":
			var texto_vecino = "Busca los materiales y tráelos a la mesa. Pulsa ESPACIO cuando la aguja esté en verde." if n.name == "DonPedro" else "Pronto cuidaré del atrio para todo el pueblo."
			mostrar_dialogos([[str(n.get_meta("nombre")),texto_vecino,n]], "")
		"rosa":
			bajar_escudo()
			vida=100
			energia=100
			if not hablo_rosa:
				hablo_rosa=true
				comida+=2
				mostrar_dialogos([
					["DOÑA ROSA", "Qué extraño... Lucifer ha retirado a sus criaturas. Hace años que no sucede algo así.", n],
					["DOÑA ROSA", "Escondí mi baúl al norte del pueblo, detrás de los árboles. Guardé una pieza de metal muy importante. Podría servirte ahora.", n],
					["DOÑA ROSA", "Recoge madera y cuerda del camino. Lleva los materiales a la mesa: tal vez puedas descubrir algo útil.", n],
					["DOÑA ROSA", "Toma dos panes. Cuando termines de fabricar, coloca otra piedra en el atrio. Debes estar preparado.", n]
				], "")
			else:
				if comida==0:
					comida+=2
				sonar(AUDIO+"complementos/descanso.wav")
				mostrar_mensaje("Doña Rosa te ayudó. Vida y energía recuperadas.")
		"madera","cuerda":
			recoger_lote(tipo,n)
		"cofre":
			recoger_lote("metal",n)
		"comida":
			var panes = Progreso.panes_suelo(2)
			comida += panes
			n.hide()
			sonar(AUDIO+"recoger.wav")
			mostrar_mensaje("Obtuviste %d de pan para el combate." % panes)
		"mesa":
			for lote in bolsa:
				recursos[lote]=int(recursos.get(lote,0))+(2 if lote=="madera" else 1)
			bolsa.clear()
			if not llevando_bloque:
				jugador.cargando=false
				carga.hide()
			if escudo_creado:
				mostrar_mensaje("Ya fabricaste el escudo.")
			elif not hablo_rosa:
				mostrar_mensaje("Habla con Doña Rosa para conocer la receta.")
			else:
				abrir_recetas()
		"roca":
			if not bolsa.is_empty():
				mostrar_mensaje("Primero entrega tus materiales a la mesa.")
				return
			if not escudo_creado:
				mostrar_mensaje("Primero descubre la receta del taller.")
				return
			if herramienta!="pico":
				mostrar_mensaje("Necesitas el PICO [1].")
				return
			if not gastar_golpe():
				return
			golpes_roca+=1
			jugador.mostrar_impacto(n.global_position,"pico")
			sonar(AUDIO+"pack/01_interacciones/piedra_pico_01.wav")
			if golpes_roca>=3:
				n.hide()
				llevando_bloque=true
				jugador.cargando=true
				carga.texture=load(OBJ+"bloque.png")
				carga.show()
				mostrar_mensaje("Lleva el bloque al atrio.")
			else:
				mostrar_mensaje("Extracción: %d/3."%golpes_roca)
		"atrio":
			if llevando_bloque:
				llevando_bloque=false
				jugador.cargando=false
				carga.hide()
				piedra_lista=true
				construccion=90.0
				sonar(AUDIO+"colocar.wav")
				entrar_fase(1)
			else:
				mostrar_mensaje("Extrae un bloque con el pico y tráelo aquí.")
		"tronco","cristal":
			golpear_cristal(n,tipo)

func abrir_recetas() -> void:
	bajar_escudo()
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	receta_stock.text = "Madera: %d    Cuerda: %d    Metal: %d" % [recursos["madera"],recursos["cuerda"],recursos["metal"]]
	recetas.show()

func cerrar_recetas() -> void:
	recetas.hide()
	modal = false
	jugador.bloqueado = false

func elegir_receta() -> void:
	if not recetas.visible:
		return
	if recursos["madera"] < 2 or recursos["cuerda"] < 1 or recursos["metal"] < 1:
		receta_stock.text = "Faltan materiales: %d/2 madera · %d/1 cuerda · %d/1 metal" % [recursos["madera"],recursos["cuerda"],recursos["metal"]]
		sonar(AUDIO+"fallar.wav")
		return
	recetas.hide()
	abrir_forja()

func abrir_forja() -> void:
	bajar_escudo()
	forja_pos = 0.0
	forja_direccion = 1.0
	forja_aciertos = 0
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	forja_texto.text = "2 madera + 1 cuerda + 1 metal. Golpea en verde: 0/2."
	forja.show()

func volver_a_recetas() -> void:
	forja.hide()
	abrir_recetas()

func cerrar_forja() -> void:
	forja.hide()
	modal = false
	jugador.bloqueado = false

func golpe_forja() -> void:
	if not forja.visible:
		return
	if forja_pos >= 37.0 and forja_pos <= 63.0:
		forja_aciertos += 1
		sonar(AUDIO+"forjar.wav")
		if forja_aciertos >= 2:
			recursos["madera"] -= 2
			recursos["cuerda"] -= 1
			recursos["metal"] -= 1
			escudo_creado = true
			cerrar_forja()
			mostrar_mensaje("¡ESCUDO fabricado! Pulsa T para cubrirte durante 2,8 s.")
		else:
			forja_texto.text = "¡Buen golpe! Aciertos: 1/2."
	else:
		sonar(AUDIO+"fallar.wav")
		forja_texto.text = "Golpe impreciso. Aciertos: %d/2. No pierdes materiales." % forja_aciertos
	forja_pos = 0.0
	forja_direccion = 1.0

func gastar_golpe() -> bool:
	if escudo_activo or golpe_timer>0:
		return false
	if energia < Progreso.costo_energia(3):
		mostrar_mensaje("No tienes suficiente energía. Come con 4.")
		return false
	energia -= Progreso.costo_energia(3)
	golpe_timer=0.30
	return true

func golpear_cristal(n: Node2D,tipo: String) -> void:
	var i=int(n.get_meta("indice",-1))
	if i<0 or i>=cristales.size():
		return
	var dato=cristales[i]
	if tipo=="tronco":
		if herramienta!="hacha":
			mostrar_mensaje("Necesitas el HACHA [2].")
			return
		if not gastar_golpe():
			return
		dato["cortes"]=int(dato["cortes"])+1
		jugador.mostrar_impacto(n.global_position,"hacha")
		sonar(AUDIO+"pack/01_interacciones/madera_hacha_01.wav")
		if int(dato["cortes"])>=2:
			n.hide()
			var colision = n.get_node_or_null("Obstaculo/CollisionShape2D") as CollisionShape2D
			if colision != null:
				colision.set_deferred("disabled",true)
			mostrar_mensaje("Base retirada. Equipa el PICO [1] y golpea el cristal con E.")
		else:
			mostrar_mensaje("Tronco: 1/2 golpes.")
		return
	if int(dato["cortes"])<2:
		mostrar_mensaje("Cristal protegido. Corta primero el tronco de su base con HACHA [2].")
		return
	if herramienta!="pico":
		mostrar_mensaje("Necesitas el PICO [1].")
		return
	if not gastar_golpe():
		return
	dato["golpes"]=int(dato["golpes"])+1
	jugador.mostrar_impacto(n.global_position,"pico")
	sonar(AUDIO+"pack/01_interacciones/piedra_pico_02.wav")
	if int(dato["golpes"])<3:
		mostrar_mensaje("Cristal: %d/3 golpes."%dato["golpes"])
		return
	dato["roto"]=true
	n.hide()
	cristales_rotos+=1
	sonar(MUSICA+"cristal_roto.wav")
	temblor = 0.30
	if cristales_rotos>=4:
		entrar_fase(3)
		return
	if not fuego_orbital.is_empty():
		fuego_orbital.pop_back().hide()
	for j in range(2):
		crear_enemigo(1 if j == 0 or cristales_rotos == 2 else 2,posicion_aparicion(j))
	mostrar_mensaje("Cristal destruido: %d/4. ¡Llegan refuerzos!"%cristales_rotos)

func comer() -> void:
	if comida<=0:
		mostrar_mensaje("No queda pan. Busca a Doña Rosa.")
		return
	if vida>=100 and energia>=100:
		return
	comida-=1
	vida=minf(100,vida+18)
	energia=minf(100,energia+35)
	sonar(AUDIO+"complementos/comer.wav")
	mostrar_mensaje("+18 vida / +35 energía")

func equipar(nombre: String) -> void:
	if herramienta==nombre or not Progreso.herramientas.has(nombre):
		return
	herramienta=nombre
	jugador.mostrar_equipo(herramienta)
	var sonido="desenvainar" if nombre=="espada" else "equipar_"+nombre
	sonar(AUDIO+"complementos/"+sonido+".wav",-10)
	var calidad = int(Progreso.calidades.get(nombre, 100))
	mostrar_mensaje("%s · %s · %d%%" % [nombre.to_upper(), Progreso.calidad_texto(calidad), calidad])

func _input(event) -> void:
	if float(mapa.get_meta("hitstop",0.0)) > 0.0:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if musica.stream != null and not musica.playing:
		musica.play()
	if burbuja.visible:
		if event.keycode in [KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
			avanzar_dialogo()
			get_viewport().set_input_as_handled()
		return
	if recetas.visible:
		if event.keycode == KEY_SPACE:
			elegir_receta()
			get_viewport().set_input_as_handled()
		return
	if forja.visible:
		if event.keycode == KEY_SPACE:
			golpe_forja()
			get_viewport().set_input_as_handled()
		return
	if modal or terminado or fallo or colocando_final:
		return
	if fase == 4 and event.keycode != KEY_E:
		return
	match event.keycode:
		KEY_1:
			equipar("pico")
		KEY_2:
			equipar("hacha")
		KEY_3:
			equipar("espada")
		KEY_4:
			comer()
		KEY_F:
			linterna.enabled=not linterna.enabled
			sonar(AUDIO+"complementos/linterna.wav",-12)
		KEY_T:
			activar_escudo()
		KEY_E:
			actualizar_objetivo()
			if fase in [1,2,3] and is_instance_valid(objetivo) and objetivo == enemigo_cercano():
				atacar()
			else:
				interactuar()
			get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if CombateVisual.congelado(mapa,delta):
		return
	if not terminado and not fallo:
		Progreso.tiempo_partida += delta
	orientacion.actualizar(delta,destino_mision(),modal or terminado or fallo or colocando_final)
	ambiente_pueblo.actualizar(delta,0.0 if fase==4 else 1.0,linterna.enabled,fase==4,modal or terminado or fallo)
	alerta_vida.actualizar(vida,delta,modal or terminado or fallo or fase == 4)
	animacion+=delta
	var zoom_objetivo=1.0 if linterna.enabled or fase==4 else 1.09
	if not camara_cinematica:
		camara.zoom=Vector2.ONE*move_toward(camara.zoom.x,zoom_objetivo,delta*0.25)
		camara.position = camara.position.lerp(Vector2(144.0/camara.zoom.x,0),minf(1.0,delta*7.0))
	temblor=maxf(0,temblor-delta)
	camara.offset = Vector2(randf_range(-5,5),randf_range(-4,4)) * minf(1.0,temblor/0.30) if temblor>0 else Vector2.ZERO
	musica.volume_db=move_toward(musica.volume_db,-18.0 if modal else (-9.5 if fase in [1,2,3] else -12.0),delta*7)
	mensaje_timer=maxf(0,mensaje_timer-delta)
	aviso_panel.visible=mensaje_timer>0 and not burbuja.visible and not final_panel.visible
	if burbuja.visible:
		ubicar_burbuja()
		if dialogo_final_automatico:
			epilogo_dialogo_tiempo += delta
			if epilogo_dialogo_tiempo >= DURACION_LINEA_FINAL:
				epilogo_dialogo_tiempo = 0.0
				avanzar_dialogo()
	if adelantando:
		adelanto_tiempo+=delta
		hora=roundi(lerpf(float(adelanto_inicio),360.0,minf(1,adelanto_tiempo/2.0)))
		ambiente.color=ambiente.color.lerp(Color(1,0.86,0.64),delta*2)
		if adelanto_tiempo>=2.0:
			adelantando=false
			amanecer()
		actualizar_hud()
		return
	if forja.visible:
		forja_pos += delta*90.0*forja_direccion
		if forja_pos>=100.0:
			forja_pos=100.0
			forja_direccion=-1.0
		elif forja_pos<=0.0:
			forja_pos=0.0
			forja_direccion=1.0
		forja_barra.position.x=24.0+447.0*forja_pos/100.0
	if modal or terminado or fallo:
		actualizar_hud()
		return
	if fase == 4:
		actualizar_epilogo(delta)
		actualizar_hud()
		return
	pista_timer -= delta
	if pista_timer <= 0.0 and mensaje_timer <= 0.0 and not burbuja.visible and not forja.visible:
		pista_timer = 12.0
		mostrar_pista_contextual()
	tiempo+=delta
	hora=mini(int(FIN[fase])-1,int(INICIO[fase])+floori(tiempo/float(DURACION[fase])*float(FIN[fase]-INICIO[fase])))
	golpe_timer=maxf(0,golpe_timer-delta)
	invulnerable=maxf(0,invulnerable-delta)
	sonido_timer=maxf(0,sonido_timer-delta)
	sonido_impacto_timer=maxf(0,sonido_impacto_timer-delta)
	if invulnerable<=0:
		jugador.modulate=Color.WHITE
	escudo_recarga=maxf(0,escudo_recarga-delta)
	if escudo_activo:
		actualizar_escudo_visual()
		escudo_tiempo-=delta
		if escudo_tiempo<=0:
			bajar_escudo()
	if energia<=0:
		vida=maxf(0,vida-delta*2.0)
		if vida<=0:
			perder("Cantuña se quedó sin energía.")
			return
	actualizar_objetivo()
	if fase in [1,2]:
		var anterior=fase
		actualizar_enemigos(delta)
		if fase!=anterior or fallo or modal:
			return
	if fase in [1,2,3]:
		actualizar_proyectiles(delta)
		if fallo:
			return
	if fase==2:
		actualizar_fase2(delta)
	elif fase==3:
		actualizar_jefe(delta)
		if tiempo>=TIEMPO_DUELO and not fallo and not terminado:
			hora=360
			desenlace_derrota()
	actualizar_hud()

func perder(motivo: String) -> void:
	if fallo or terminado:
		return
	fallo=true
	modal=true
	jugador.bloqueado=true
	bajar_escudo()
	indicador.hide()
	final_texto.text=motivo+"\n\nPuedes repetir esta fase sin volver al nivel 1."
	boton_reintentar.text="REINTENTAR FASE"
	boton_reintentar.show()
	final_panel.show()

func reintentar() -> void:
	Progreso.reintentos += 1
	entrar_fase(3 if final_derrota else fase,true)

func ganar() -> void:
	if terminado or fallo:
		return
	terminado=true
	modal=true
	jugador.bloqueado=true
	indicador.hide()
	adelantando=true
	bajar_escudo()
	for dato in proyectiles:
		var n = dato["nodo"] as Node2D
		if is_instance_valid(n):
			n.hide()
			n.queue_free()
	proyectiles.clear()
	borrar_marca(advertencia_jefe)
	advertencia_jefe = null
	adelanto_tiempo=0.0
	adelanto_inicio=hora
	mostrar_mensaje("¡Lucifer derrotado! Está llegando el amanecer.")

func desenlace_derrota() -> void:
	final_derrota = true
	fallo = true
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	bajar_escudo()
	for dato in proyectiles:
		var n = dato["nodo"] as Node2D
		if is_instance_valid(n):
			n.hide()
			n.queue_free()
	proyectiles.clear()
	borrar_marca(advertencia_jefe)
	advertencia_jefe = null
	ambiente.color = Color(0.63,0.39,0.38)
	cambiar_musica(MUSICA+"derrota.wav")
	jefe.position = limitar(jugador.position + Vector2(112,-25))
	var charla: Array = []
	if aceptado:
		charla = [["LUCIFER","El sol ha salido, Cantuña. Tu piedra sigue oculta, pero ya no puedes detenerme.",jefe],["CANTUÑA","¡No! Mientras falte una piedra, mi alma es mía...",jugador],["LUCIFER","Mi promesa quedó incumplida. ¡Pero te arrebataré el alma por la fuerza!",jefe]]
	else:
		charla = [["LUCIFER","Se acabó tu tiempo. Tu atrio sigue inconcluso.",jefe],["CANTUÑA","¡Jamás hice un pacto contigo!",jugador],["LUCIFER","Lo sé. No reclamo una deuda: te arrebato el alma por desafiarme.",jefe]]
	charla.append(["CANTUÑA","Perdóname, Doña Rosa... No pude proteger el pueblo.",jugador])
	mostrar_dialogos(charla,"derrota")

func mostrar_robo_alma() -> void:
	modal = true
	jugador.bloqueado = true
	camara_cinematica = true
	camara.position = Vector2(144.0/camara.zoom.x,0)
	alma_visual = Sprite2D.new()
	alma_visual.texture = load(NUEVOS+"alma.png")
	alma_visual.scale = Vector2(2.0,2.0)
	alma_visual.position = jugador.position + Vector2(0,-22)
	alma_visual.material = material_visible()
	alma_visual.z_index = 12
	mundo.add_child(alma_visual)
	sonar(MUSICA+"alma.wav",-9,true)
	var vuelo = alma_visual.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	vuelo.tween_property(alma_visual,"position",jefe.position+Vector2(0,-45),1.6)
	vuelo.tween_property(alma_visual,"modulate:a",0.0,0.45)
	vuelo.tween_callback(alma_visual.queue_free)
	vuelo.tween_callback(mostrar_final_derrota)

func mostrar_final_derrota() -> void:
	Progreso.registrar_desenlace("derrota")
	jugador.modulate = Color(0.32,0.32,0.38,0.65)
	final_texto.text = "FINAL · LA VICTORIA DE LUCIFER\n06:00 · AMANECER\n\nCantuña perdió su alma.\nPuedes reintentar el duelo final."
	boton_reintentar.text = "REINTENTAR DUELO"
	boton_reintentar.show()
	final_panel.show()

func amanecer() -> void:
	await Capitulo.destello(self)
	fase = 4
	hora = 360
	var luz_dorada = create_tween()
	luz_dorada.tween_property(ambiente,"color",Color(1.0,0.94,0.76),2.0)
	cambiar_ambiente(true)
	audio_campanas.stream = preload("res://nivel_1/assets/audio/complementos/campana.wav")
	audio_campanas.volume_db = -13.0
	audio_campanas.play()
	linterna.enabled = false
	for farol in get_tree().get_nodes_in_group("faroles"):
		if mapa.is_ancestor_of(farol):
			for luz in farol.get_children():
				if luz is PointLight2D:
					var apagar = luz.create_tween()
					apagar.tween_interval(1.8)
					apagar.tween_callback(luz.set_enabled.bind(false))
	jugador.modulate = Color.WHITE
	jugador.position = Vector2(810,490)
	jugador.velocidad = 175.0
	if is_instance_valid(jefe):
		jefe.position = Vector2(720,450)
	construccion = 90.0
	objetos.clear()
	ultima_piedra = objeto("UltimaPiedra",Vector2(720,485),OBJ+"bloque.png","piedra_final",2.2)
	ultima_piedra.hide()
	registrar(mapa.get_node("Atrio"),"atrio_final")
	var rosa = mapa.get_node("Rosa") as Node2D
	var pedro = mapa.get_node("DonPedro") as Node2D
	var escolta = mapa.get_node("Bodyguard") as Node2D
	# El destello oculta el cambio de posición; no se deslizan por el escenario.
	rosa.position = Vector2(940,442)
	pedro.position = Vector2(1090,452)
	escolta.position = Vector2(1240,440)
	cambiar_musica(MUSICA+"amanecer.wav")
	# A las seis queda resuelto el pacto. La última piedra se coloca después.
	var charla: Array = []
	if aceptado and piedra_oculta:
		charla = [["LUCIFER","¡Las seis! Falta una piedra. Mi pacto ha fracasado.",jefe], ["CANTUÑA","Mi alma es libre. ¡Terminaremos el atrio!",jugador]]
	else:
		charla = [["LUCIFER","¡Me venciste! Pero no terminaste a tiempo.",jefe], ["CANTUÑA","Nunca pacté contigo. Terminaremos juntos.",jugador]]
	mostrar_dialogos(charla,"soltar_roca_final")
	dialogo_final_automatico = true

func soltar_roca_final() -> void:
	if is_instance_valid(jefe):
		var salida = jefe.create_tween()
		salida.tween_property(jefe,"modulate:a",0.0,0.5)
		salida.tween_callback(jefe.hide)
	ultima_piedra.show()
	sonar(AUDIO+"pack/01_interacciones/construccion_martillo_01.wav",-8,true)
	terminado = false
	modal = false
	jugador.bloqueado = false
	mostrar_mensaje("Lucifer dejó la última roca. Recógela y llévala al atrio.")

func actualizar_epilogo(delta: float) -> void:
	if colocando_final:
		var sosteniendo = Input.is_physical_key_pressed(KEY_E) or Input.is_physical_key_pressed(KEY_SPACE)
		if sosteniendo:
			if not audio_esfuerzo.playing:
				audio_esfuerzo.play()
			colocacion_final = minf(3.0,colocacion_final+delta)
			temblor = maxf(temblor,0.10)
		else:
			audio_esfuerzo.stop()
			# El esfuerzo se conserva, así el jugador puede cambiar de tecla.
			temblor = 0.0
		epilogo_barra.value = colocacion_final/3.0*100.0
		epilogo_texto.text = "COLOCANDO LA ÚLTIMA PIEDRA · %d%%" % roundi(colocacion_final/3.0*100.0) if sosteniendo else "MANTÉN E O ESPACIO"
		if colocacion_final >= 3.0:
			completar_ultima_piedra()
		return
	actualizar_objetivo()

func completar_ultima_piedra() -> void:
	audio_esfuerzo.stop()
	colocando_final = false
	carga_final = false
	epilogo_panel.hide()
	jugador.cargando = false
	carga.hide()
	jugador.velocidad = 175.0
	construccion = 100.0
	hora = 390
	terminado = true
	modal = true
	jugador.bloqueado = true
	indicador.hide()
	mensaje_timer = 0.0
	Progreso.construccion = 100
	Progreso.experiencia = 100
	Progreso.hora_ficticia = 24*60+hora
	Progreso.vida = int(vida)
	Progreso.energia = int(energia)
	Progreso.comida = comida
	Progreso.herramienta_equipada = herramienta
	sonar("res://comun/piedra_final_impacto.wav",-1,false)
	sonar(MUSICA+"victoria_piedra_v11.wav",-5,true)
	temblor = 0.28
	jugador.position = Vector2(1120,435)
	var rosa = mapa.get_node("Rosa") as Node2D
	var pedro = mapa.get_node("DonPedro") as Node2D
	var escolta = mapa.get_node("Bodyguard") as Node2D
	mostrar_dialogos([["DOÑA ROSA","No volverá a sembrar miedo. El atrio es de todos.",rosa],["DON PEDRO","La última piedra está en su lugar. Lo logramos.",pedro],["BODYGUARD","Yo cuidaré del atrio para el pueblo.",escolta],["CANTUÑA","Conservé mi alma. Gracias por ayudarme, Quito.",jugador]],"final")
	dialogo_final_automatico = true

func mostrar_final() -> void:
	Progreso.registrar_desenlace("ingenio" if aceptado else "voluntad")
	if is_instance_valid(jefe):
		jefe.hide()
	terminado = true
	modal = true
	jugador.bloqueado = true
	# Plano conjunto del atrio y los cuatro personajes, antes de mostrar el cierre.
	camara_cinematica = true
	camara.position = Vector2(144.0/camara.zoom.x,-58.0)
	var segundos = int(Progreso.tiempo_partida)
	final_texto.add_theme_font_size_override("font_size",17)
	final_texto.text = "¡LEYENDA COMPLETADA! · 3/3 ESTRELLAS\n%s · Atrio: 100%%\n%s · Tiempo: %02d:%02d · Reintentos: %d\nDiablillos derrotados: %d\nBloqueos: %d · Perfectos: %d\nAlma de Cantuña: SALVADA" % ["Pacto aceptado" if aceptado else "Pacto rechazado",Progreso.nombre_dificultad(),floori(segundos/60.0),segundos%60,Progreso.reintentos,Progreso.enemigos_derrotados,Progreso.bloqueos,Progreso.bloqueos_perfectos]
	boton_reintentar.hide()
	boton_inicio.text = "VOLVER AL MENÚ"
	boton_inicio.position.x = 140
	# Una breve vista del pueblo reunido en el propio mapa 2D.
	var plano = create_tween()
	plano.tween_interval(1.1)
	plano.tween_callback(final_panel.show)

func volver_inicio() -> void:
	Progreso.reiniciar()
	get_tree().change_scene_to_file("res://comun/menu.tscn")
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



# Un bloqueo perfecto por activación: energía y una onda adicional.
func registrar_bloqueo() -> void:
	Progreso.bloqueos += 1
	if perfecto_disponible and escudo_tiempo >= Progreso.duracion_escudo()-Progreso.ventana_perfecta():
		perfecto_disponible = false
		energia = minf(100.0,energia+5.0)
		Progreso.bloqueos_perfectos += 1
		CombateVisual.impacto(mapa,jugador.position,"¡PERFECTO! +5",Color("#ffe19b"))
		call_deferred("onda_perfecta",jugador.position,fase)
	else:
		CombateVisual.impacto(mapa,jugador.position,"BLOQUEO",Color("#adf0dc"))

# Se difiere para no modificar la lista mientras un enemigo está atacando.
func onda_perfecta(pos: Vector2, fase_origen: int) -> void:
	if fase != fase_origen or modal or terminado or fallo:
		return
	var onda = marca_circulo(pos,48.0)
	onda.default_color = Color("#ffe29b")
	var t = onda.create_tween().set_parallel(true)
	t.tween_property(onda,"scale",Vector2.ONE*3.0,0.32)
	t.tween_property(onda,"modulate:a",0.0,0.32)
	t.chain().tween_callback(onda.queue_free)
	for i in range(enemigos.size()-1,-1,-1):
		var n = enemigos[i]["nodo"] as Node2D
		if is_instance_valid(n) and n.position.distance_to(pos) <= 140.0:
			danar_diablillo(i,1)
	sonar("res://comun/onda_perfecta.wav",-7,true)
	CombateVisual.hitstop(mapa,0.06)

func destino_mision() -> Node2D:
	if modal or terminado or fallo:
		return null
	if fase == 0:
		if not hablo_rosa:
			return mapa.get_node("Rosa")
		if llevando_bloque:
			return mapa.get_node("Atrio")
		if not escudo_creado:
			if not bolsa.is_empty():
				return mapa.get_node("Mesa")
			var candidatos: Array = []
			for n in objetos:
				if not is_instance_valid(n):
					continue
				var tipo = str(n.get_meta("tipo",""))
				if (tipo == "cofre" and recursos["metal"] < 1) or (tipo == "madera" and recursos["madera"] < 2) or (tipo == "cuerda" and recursos["cuerda"] < 1):
					candidatos.append(n)
			var recurso = Orientacion.cercano(jugador,candidatos)
			return recurso if recurso != null else mapa.get_node("Mesa")
		return mundo.get_node_or_null("RocaFinal") as Node2D
	if fase == 2:
		var candidatos: Array = []
		for dato in cristales:
			if not dato["roto"]:
				candidatos.append(dato["tronco"] if int(dato["cortes"])<2 else dato["nodo"])
		return Orientacion.cercano(jugador,candidatos)
	if fase == 1:
		var candidatos: Array = []
		for dato in enemigos:
			if int(dato["tipo"]) != 3 or not magos_protegidos():
				candidatos.append(dato["nodo"])
		return Orientacion.cercano(jugador,candidatos)
	if fase == 3:
		return jefe
	if fase == 4:
		return mapa.get_node("Atrio") if carga_final else ultima_piedra
	return null
