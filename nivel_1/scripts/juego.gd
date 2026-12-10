extends Node2D

# Este script conecta el mapa, el inventario y la interfaz del nivel 1.
const Orientacion = preload("res://comun/orientacion.gd")
const Capitulo = preload("res://comun/capitulo.gd")
var orientacion = Orientacion.new()
const AmbientePueblo = preload("res://comun/ambiente_pueblo.gd")
const CombateVisual = preload("res://comun/combate_visual.gd")
var ambiente_pueblo = AmbientePueblo.new()
const Pueblo = preload("res://nivel_1/scripts/pueblo.gd")
const Inventario = preload("res://nivel_1/scripts/inventario.gd")
const Misiones = preload("res://nivel_1/scripts/misiones.gd")
var inventario = Inventario.new()
var misiones = Misiones.new()
var vida = 100
var energia = 100
var experiencia = 0
var piedras_extraidas = 0
var piedras_colocadas = 0
var construccion = 0
var herramienta = "ninguna"
var modal = false
var terminado = false
var tiempo_golpe = 0.0
var tiempo_paso = 0.0
var modo_aviso = "inicio"
var paginas_aviso: Array[String] = []
var actor_aviso: Node2D
var alerta_vida = preload("res://nivel_1/scripts/alerta_vida.gd").new()
# Estado de las nuevas tareas y minijuegos.
var encargo_flores = false
var flores = 0
var cuerdas_entregadas = false
var comida = 0
var golpes_tronco = 0
var golpes_espada = 0
var troncos_cortados = 0
var troncos_necesarios = 3
var tronco_cortado = false
var herramienta_en_forja = ""
var golpes_forja = 0
var meta_forja = 3
var aguja = 0.0
var direccion_aguja = 1.0
var letras = 0.0
var mensaje_tiempo = 0.0
var boton_aviso = ""
var sombra_vista = false
var lotes_en_mochila: Array[Node2D] = []
var mochila_obtenida = false
var carga_es_bloque = false
var lotes_entregados = {"madera": [], "piedra": [], "cuerda": []}
var tutoriales_vistos = {}
var efectos_iniciados = false
var turnos_forja = 0
var margen_forja = 0.10
var centro_forja = 0.50
var golpes_tronco_meta = 3
var golpes_espada_meta = 3

const Presentacion = preload("res://nivel_1/scripts/presentacion.gd")
@onready var presentacion = Presentacion.new()


@onready var jugador = $Mapa/Cantuna
@onready var ui = $Interfaz/Pantalla
@onready var panel = $Interfaz/Pantalla/Fabricacion
@onready var aviso = $Interfaz/Pantalla/Aviso
@onready var precision = $Interfaz/Pantalla/Precision
@onready var colocacion = $Interfaz/Pantalla/Colocacion

func _ready():
	Progreso.reiniciar()
	add_child(presentacion)
	presentacion.preparar($Mapa, ui)
	add_child(alerta_vida)
	alerta_vida.crear_estrellas(ui,Vector2(1075,153),1)
	for vecino in Pueblo.crear($Mapa):
		vecino.add_to_group("interactuable")
	$Mapa.add_child(ambiente_pueblo)
	ambiente_pueblo.preparar($Mapa,jugador)
	# Los mismos seis lotes, tres flores y cofre, en rutas más compactas.
	$Mapa/Madera1.position = Vector2(175,420)
	$Mapa/Madera2.position = Vector2(290,450)
	$Mapa/Madera3.position = Vector2(145,350)
	$Mapa/Piedra1.position = Vector2(470,500)
	$Mapa/Piedra2.position = Vector2(610,420)
	$Mapa/Piedra3.position = Vector2(315,365)
	$Mapa/Flor3.position = Vector2(900,350)
	$Mapa/Cofre1.position = Vector2(110,600)
	preparar_cuerdas()
	orientacion.preparar(self)
	aviso.get_node("Skip").hide()
	precision.get_node("Golpear").focus_mode = Control.FOCUS_NONE
	precision.get_node("Volver").focus_mode = Control.FOCUS_NONE
	panel.hide()
	aviso.hide()
	ui.get_node("Fabricacion/Pico").pressed.connect(fabricar_pico)
	ui.get_node("Fabricacion/Hacha").pressed.connect(fabricar_hacha)
	ui.get_node("Fabricacion/Espada").pressed.connect(fabricar_espada)
	ui.get_node("Fabricacion/Cerrar").pressed.connect(cerrar_panel)
	ui.get_node("Aviso/Continuar").pressed.connect(cerrar_aviso)
	precision.get_node("Golpear").pressed.connect(golpear_forja)
	precision.get_node("Volver").pressed.connect(volver_taller)
	colocacion.get_node("Izquierda").pressed.connect(elegir_hueco.bind(0))
	colocacion.get_node("Derecha").pressed.connect(elegir_hueco.bind(2))
	colocacion.get_node("Centro").pressed.connect(elegir_hueco.bind(1))
	colocacion.get_node("Volver").pressed.connect(cerrar_colocacion)
	actualizar_interfaz()
	tutorial("controles", "PRIMEROS PASOS", "WASD o flechas: muévete. E: interactúa. SHIFT: dash (3 de energía en Medio). ESC: pausa.|Habla primero con Doña Rosa, al suroeste. Sigue la flecha dorada.")

	Capitulo.mostrar(self,1,"EL CONSTRUCTOR","18:00")

func _process(delta):
	if CombateVisual.congelado($Mapa,delta):
		return
	if not terminado:
		Progreso.tiempo_partida += delta
	orientacion.actualizar(delta, destino_mision(), modal or terminado)
	ambiente_pueblo.actualizar(delta,presentacion.fase,presentacion.linterna.enabled,false,modal or terminado)
	if terminado:
		presentacion.completar_anochecer(delta)
	alerta_vida.actualizar(float(vida),delta,modal or terminado)
	if aviso.visible and is_instance_valid(actor_aviso):
		var cam = presentacion.camara
		var meta = actor_aviso.global_position - jugador.global_position + Vector2(144.0/cam.zoom.x,165.0/cam.zoom.y)
		cam.position = cam.position.lerp(meta,minf(1.0,delta*6.0))
		var punto = actor_aviso.get_global_transform_with_canvas().origin
		aviso.position.y = 12.0 if punto.y > 325.0 else 372.0
	elif modal:
		var cam = presentacion.camara
		cam.position = cam.position.lerp(Vector2(144.0/cam.zoom.x,0),minf(1.0,delta*6.0))
	if tiempo_golpe > 0:
		tiempo_golpe -= delta
	if mensaje_tiempo > 0:
		mensaje_tiempo -= delta
		ui.get_node("Mensaje").modulate.a = clampf(mensaje_tiempo, 0.0, 1.0)
		ui.get_node("MensajeFondo").modulate.a = clampf(mensaje_tiempo, 0.0, 1.0)
	if not modal and not terminado and jugador.velocity.length() > 8.0:
		tiempo_paso -= delta
		if tiempo_paso <= 0.0:
			presentacion.sonar_paso(jugador.global_position)
			tiempo_paso = 0.42
	else:
		tiempo_paso = 0.0

	if aviso.visible:
		# La frase aparece letra por letra. El botón permite saltar el efecto.
		letras += delta * 95
		var texto = aviso.get_node("Texto")
		texto.visible_characters = min(int(letras), texto.text.length())
		if letras >= texto.text.length():
			aviso.get_node("Continuar").text = "ESPACIO · siguiente" if not paginas_aviso.is_empty() else "ESPACIO · " + boton_aviso.to_lower()
	if precision.visible:
		# El indicador rebota automáticamente entre los extremos.
		aguja += delta * (0.50 + (meta_forja - 3) * 0.20) * direccion_aguja
		if aguja >= 1.0:
			aguja = 1.0
			direccion_aguja = -1.0
		elif aguja <= 0.0:
			aguja = 0.0
			direccion_aguja = 1.0
		precision.get_node("Pista/Aguja").position.x = aguja * 455.0
	presentacion.indicar(null if modal or terminado else buscar_objeto())
	if modal or terminado:
		return
	if $Mapa/Sombra.visible and jugador.position.distance_to($Mapa/Sombra.position) < 85:
		$Mapa/Sombra.hide()
		sombra_vista = true
		presentacion.sonar_evento("lucifer")
		mensaje("Una sombra desaparece entre los árboles...")
	if presentacion.actualizar_cielo(delta, inventario.herramientas.size() == 3):
		tutorial("noche", "CAYÓ LA NOCHE", "Pulsa F para encender o apagar la linterna y recuperar el campo de visión. Si te falta energía, descansa con Doña Rosa o come con 4.")

func _unhandled_key_input(event):
	if float($Mapa.get_meta("hitstop",0.0)) > 0.0:
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if modal:
		if precision.visible:
			if event.keycode == KEY_SPACE:
				golpear_forja()
		elif aviso.visible and event.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			cerrar_aviso()
		return
	if terminado:
		return
	if event.keycode == KEY_SHIFT:
		usar_dash()
		return
	if event.keycode == KEY_F and presentacion.es_de_noche():
		presentacion.alternar_linterna()
	elif event.keycode == KEY_E:
		interactuar()
	elif event.keycode == KEY_1:
		equipar("pico")
	elif event.keycode == KEY_2:
		equipar("hacha")
	elif event.keycode == KEY_3:
		equipar("espada")
	elif event.keycode == KEY_4:
		comer()

func buscar_objeto():
	var resultado = null
	var distancia_minima = 65.0
	for objeto in get_tree().get_nodes_in_group("interactuable"):
		if not objeto.is_visible_in_tree():
			continue
		var distancia = jugador.global_position.distance_to(objeto.global_position)
		if distancia < distancia_minima:
			distancia_minima = distancia
			resultado = objeto
	return resultado

func interactuar():
	var objeto = buscar_objeto()
	if objeto == null:
		return
	var tipo = objeto.get_meta("tipo")
	if tipo in ["madera", "piedra", "cuerda"]:
		recoger(objeto, tipo)
	elif tipo == "flor":
		flores += 1
		objeto.hide()
		mensaje("Regresa con Doña Rosa para continuar." if flores == 3 else "Flores recogidas: %d/3." % flores)
		presentacion.sonar_accion("flores")
		actualizar_interfaz()
	elif tipo == "mesa":
		interactuar_mesa()
	elif tipo == "roca":
		picar_roca(objeto)
	elif tipo == "tronco":
		cortar_tronco(objeto)
	elif tipo == "muneco":
		entrenar(objeto)
	elif tipo == "atrio":
		colocar_piedra()
	elif tipo == "florista":
		hablar_rosa()
	elif tipo == "cofre_cuerda":
		objeto.remove_from_group("interactuable")
		Pueblo.abrir_cofre(objeto)
		objeto.get_node("Rotulo").hide()
		$Mapa/Cuerdas.show()
		presentacion.sonar_evento("cofre")
		mensaje("¡Encontraste 2 cuerdas! Recoge el rollo y llévalo al taller.")
	elif tipo == "cofre":
		abrir_cofre(objeto)
	elif tipo == "vecino":
		if objeto.name == "DonPedro":
			mostrar_aviso("DON PEDRO", "Trae madera, piedra y cuerda al taller. Pulsa E en la mesa para elegir una receta.|DON PEDRO: Pulsa ESPACIO cuando la aguja esté en verde. Si fallas, los materiales regresan a su lugar.", "Continuar", "dialogo")
		else:
			mostrar_aviso("JULIAN", "Cuidaré la zona de la iglesia. Si aparecen criaturas hostiles, defenderé este sector, pero no puedo abandonar mi puesto. ¡Ánimo, Cantuña!", "Continuar", "dialogo")

func recoger(objeto: Node2D, material: String):
	if not cuerdas_entregadas:
		mensaje(objetivo_pendiente())
		return
	if carga_es_bloque:
		mensaje("Primero lleva el bloque al atrio.")
		return

	var capacidad = 3 if mochila_obtenida else 1
	if lotes_en_mochila.size() >= capacidad:
		mensaje("La mochila está llena. Lleva los materiales a la mesa.")
		return

	lotes_en_mochila.append(objeto)
	objeto.hide()
	jugador.cargando = true
	if mochila_obtenida:
		jugador.get_node("Carga").texture = presentacion.iconos["mochila"]
		mensaje("Material guardado (%d/3). Sigue recogiendo hasta llenarla." % lotes_en_mochila.size())
	else:
		jugador.get_node("Carga").texture = presentacion.iconos[material]
		mensaje("Lleva %s a la mesa de fabricación." % material)
	jugador.get_node("Carga").show()
	presentacion.sonar("recoger")
	actualizar_interfaz()

func cargar(textura: Texture2D):
	carga_es_bloque = true
	jugador.cargando = true
	jugador.get_node("Carga").texture = textura
	jugador.get_node("Carga").show()

func soltar_carga():
	jugador.cargando = false
	carga_es_bloque = false
	lotes_en_mochila.clear()
	jugador.get_node("Carga").hide()

func abrir_cofre(objeto: Node2D):
	if objeto.get_meta("abierto", false):
		return

	objeto.set_meta("abierto", true)
	objeto.remove_from_group("interactuable")
	Pueblo.abrir_cofre(objeto)
	presentacion.sonar_evento("cofre")

	var recompensa = objeto.get_meta("recompensa", "comida")
	if recompensa == "mochila" and not mochila_obtenida:
		mochila_obtenida = true
		Progreso.mochila_obtenida = true
		if not lotes_en_mochila.is_empty():
			jugador.get_node("Carga").texture = presentacion.iconos["mochila"]
		mensaje("¡Encontraste una mochila! Ahora puedes llevar hasta 3 materiales por viaje.")
		tutorial("mochila", "MOCHILA ENCONTRADA", "La bolsa permite guardar hasta tres materiales. Recoge madera, piedra o cuerda y llévalos juntos a la mesa de fabricación.")
	else:
		var panes = Progreso.panes_cofre(str(objeto.name))
		comida += panes
		mensaje("¡Cofre abierto! Obtuviste %d de pan." % panes)
	actualizar_interfaz()

func preparar_cuerdas():
	var lote = Node2D.new()
	lote.name = "Cuerdas"
	lote.position = $Mapa/Rosa.position + Vector2(140, 48)
	lote.set_meta("tipo", "cuerda")
	lote.set_meta("cantidad", 2)
	lote.add_to_group("interactuable")
	var sprite = Sprite2D.new()
	sprite.texture = presentacion.iconos["cuerda"]
	sprite.position.y = -12
	sprite.scale = Vector2(2, 2)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	lote.add_child(sprite)
	rotular_cuerda(lote, "CUERDA x2")
	$Mapa.add_child(lote)
	lote.hide()
	# El cofre aparece al completar el encargo de Rosa. El rollo es un lote
	# independiente para que la forja pueda devolverlo a su origen si se falla.
	var cofre = Node2D.new()
	cofre.name = "CofreCuerda"
	cofre.position = $Mapa/Rosa.position + Vector2(84, 48)
	cofre.set_meta("tipo", "cofre_cuerda")
	cofre.add_to_group("interactuable")
	var dibujo = Sprite2D.new()
	dibujo.name = "Sprite2D"
	dibujo.texture = preload("res://nivel_1/assets/objetos/cofre_mejorado.png")
	dibujo.scale = Vector2(2, 2)
	dibujo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cofre.add_child(dibujo)
	rotular_cuerda(cofre, "COFRE DE CUERDA")
	$Mapa.add_child(cofre)
	cofre.hide()

func rotular_cuerda(nodo: Node2D, texto: String):
	var rotulo = Label.new()
	rotulo.name = "Rotulo"
	rotulo.text = texto
	rotulo.position = Vector2(-75, 22)
	rotulo.size = Vector2(150, 20)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.add_theme_font_size_override("font_size", 12)
	rotulo.add_theme_color_override("font_color", Color("#fff0ce"))
	rotulo.add_theme_color_override("font_outline_color", Color("#283022"))
	rotulo.add_theme_constant_override("outline_size", 4)
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	nodo.add_child(rotulo)

func objetivo_pendiente() -> String:
	if not encargo_flores:
		return "Habla con Doña Rosa."
	if flores < 3:
		return "Necesitas conseguir las cuerdas. Busca las tres flores."
	return "Regresa con Doña Rosa para continuar."

func interactuar_mesa():
	if carga_es_bloque:
		mensaje("Ese bloque debe llevarse al atrio.")
		return

	if not lotes_en_mochila.is_empty():
		var total_lotes = lotes_en_mochila.size()
		for origen in lotes_en_mochila:
			var material: String = origen.get_meta("tipo")
			var cantidad: int = origen.get_meta("cantidad", 1)
			inventario.agregar(material, cantidad)
			for unidad in range(cantidad):
				lotes_entregados[material].append(origen)

		lotes_en_mochila.clear()
		soltar_carga()
		presentacion.sonar("recoger")
		mensaje("Materiales entregados: %d lotes." % total_lotes)
		comprobar_materiales()
		if misiones.recolectar and not tutoriales_vistos.has("forja"):
			tutoriales_vistos["forja"] = true
			mostrar_aviso("DON PEDRO", "Pulsa E en la mesa para elegir una herramienta. Usa ESPACIO cuando la aguja esté en verde.|DON PEDRO: Si fallas, los materiales regresan a su lugar. No perderás lo que ya has fabricado.", "Continuar", "dialogo")
	elif misiones.recolectar:
		abrir_panel()
	elif not cuerdas_entregadas:
		mensaje(objetivo_pendiente())
	else:
		mensaje("Trae madera, piedra y cuerda a la mesa.")

func hablar_rosa():
	var necesita_descansar = energia < 100
	energia = 100
	if not encargo_flores:
		encargo_flores = true
		for i in range(1, 4):
			$Mapa.get_node("Flor" + str(i)).show()
		mostrar_aviso("DOÑA ROSA", "Se me cayeron tres flores cerca del atrio de San Francisco. Si me ayudas a encontrarlas, te daré las cuerdas para tus herramientas.|CANTUÑA: Las buscaré, Doña Rosa. Gracias por ayudarme.|DOÑA ROSA: Aquí puedes descansar siempre que quieras.", "Buscar flores", "dialogo")
	elif flores == 3 and not cuerdas_entregadas:
		cuerdas_entregadas = true
		$Mapa/CofreCuerda.show()
		comida += 2
		mostrar_aviso("DOÑA ROSA", "¡Gracias, Cantuña! Abre el cofre a mi derecha con E. Dentro guardé las dos cuerdas. Recógelas y llévalas al taller.|CANTUÑA: Llevaré también madera y piedra a la mesa.|DOÑA ROSA: Te regalo 2 panes. Pulsa 4 para comer cuando necesites energía.", "Gracias", "dialogo")
	elif not cuerdas_entregadas:
		mostrar_aviso("DOÑA ROSA", "Encontraste %d de mis tres flores. Busca al oeste, al sur y cerca de la iglesia. He recuperado tu energía." % flores, "Continuar", "dialogo")
	else:
		mensaje("Doña Rosa: Descansa cuanto necesites. Energía al 100%.")
	if necesita_descansar:
		presentacion.sonar("descansar")
	comprobar_materiales()

func tutorial(clave: String, titulo: String, texto: String):
	if tutoriales_vistos.has(clave):
		return
	tutoriales_vistos[clave] = true
	mostrar_aviso(titulo, texto, "Continuar", "tutorial")

func comprobar_materiales():
	if not misiones.recolectar:
		if inventario.materiales["madera"] >= 6 and inventario.materiales["piedra"] >= 6 and inventario.materiales["cuerda"] >= 2:
			misiones.recolectar = true
			experiencia += 30
			presentacion.sonar_evento("mision")
			mensaje("¡Misión 1 completada! Ve a la mesa de trabajo.")
	actualizar_interfaz()

func comer():
	if comida <= 0:
		mensaje("No tienes pan. Busca un cofre o descansa con Rosa.")
	elif energia == 100:
		mensaje("Ya tienes toda tu energía.")
	else:
		comida -= 1
		presentacion.sonar_evento("comer")
		energia = mini(100, energia + 40)
		mensaje("Alimento consumido: +40 energía.")
	actualizar_interfaz()

func equipar(nombre):
	if nombre in inventario.herramientas:
		if herramienta != nombre:
			presentacion.sonar_evento("desenvainar" if nombre == "espada" else "equipar_" + nombre)
		herramienta = nombre
		mensaje("%s · %s · %d%%" % [nombre.to_upper(), Progreso.calidad_texto(inventario.calidades[nombre]), inventario.calidades[nombre]])
	else:
		mensaje("Todavía no fabricaste esa herramienta.")
	actualizar_interfaz()

func abrir_panel():
	modal = true
	jugador.bloqueado = true
	panel.show()
	actualizar_fabricacion()

func cerrar_panel():
	panel.hide()
	modal = false
	jugador.bloqueado = false

func fabricar_pico():
	fabricar("pico")

func fabricar_hacha():
	fabricar("hacha")

func fabricar_espada():
	fabricar("espada")

func fabricar(nombre):
	if not inventario.puede_fabricar(nombre):
		mensaje("Faltan materiales. Recógelos en sus puntos de origen.")
		return
	herramienta_en_forja = nombre
	golpes_forja = 0
	turnos_forja = 0
	meta_forja = {"pico": 3, "hacha": 3, "espada": 4}[nombre]
	margen_forja = 0.14 - (meta_forja - 3) * 0.036
	aguja = 0.0
	direccion_aguja = 1.0
	panel.hide()
	precision.show()
	precision.get_node("Titulo").text = "FORJAR " + "X".repeat(nombre.length())
	precision.get_node("Detalle").text = "Pulsa Espacio en la zona verde. Golpes: 0/%d." % meta_forja
	mover_zona_forja()

func mover_zona_forja():
	centro_forja = [0.48, 0.63, 0.36, 0.55, 0.42][turnos_forja]
	var zona = precision.get_node("Pista/Zona")
	zona.position.x = (centro_forja - margen_forja) * 455.0 + 2.5
	zona.size.x = margen_forja * 910.0
	precision.get_node("Pista/Aguja").position.x = 0.0


func golpear_forja():
	if not precision.visible:
		return
	var distancia = absf(aguja - centro_forja)
	if distancia <= margen_forja:
		golpes_forja += 1
		presentacion.sonar("forjar")
	else:
		presentacion.sonar("fallar")
	turnos_forja += 1
	aguja = 0.0
	direccion_aguja = 1.0
	if turnos_forja < meta_forja and turnos_forja - golpes_forja < 2:
		precision.get_node("Detalle").text = "%d/%d golpes · %d aciertos · %d fallos" % [turnos_forja, meta_forja, golpes_forja, turnos_forja - golpes_forja]
		mover_zona_forja()
		return
	resolver_forja()

func resolver_forja():
	var nombre = herramienta_en_forja
	var fallo = turnos_forja - golpes_forja >= 2
	var calidad = 100 if golpes_forja == meta_forja else 75
	for material in inventario.recetas[nombre]:
		var cantidad: int = inventario.recetas[nombre][material]
		inventario.materiales[material] -= cantidad
		for unidad in range(cantidad):
			var origen: Node2D = lotes_entregados[material].pop_back()
			if fallo:
				# Cada unidad vuelve al lote exacto del que se recogió.
				if not origen.visible:
					origen.set_meta("cantidad", 0)
					origen.show()
				origen.set_meta("cantidad", origen.get_meta("cantidad") + 1)
	if fallo:
		# No se reinicia la misión de recolección: solo se devuelve la receta a sus puntos.
		misiones.recolectar = true
		mensaje("Forja fallida. Los materiales volvieron a su origen; tu misión sigue intacta.")
	else:
		inventario.registrar_herramienta(nombre, calidad)
		herramienta = nombre
		mensaje("Fabricaste %s de calidad %d %%." % [nombre, calidad])
		if inventario.herramientas.size() == 3:
			misiones.fabricar = true
			experiencia += 30
			presentacion.sonar_evento("mision")
			if not sombra_vista:
				$Mapa/Sombra.show()
	volver_taller()
	actualizar_interfaz()
	if misiones.fabricar:
		panel.hide()
		tutorial("herramientas", "PRACTICA CON LA ESPADA", "¡Ya fabricaste tus tres herramientas!\n\n1. Equipa la ESPADA con 3.\n2. Acércate al muñeco junto al taller.\n3. Pulsa E tres veces.|¡Ahora a construir!\n\nHACHA [2]: despeja los troncos.\nPICO [1]: extrae la piedra.\nLleva el bloque al atrio y pulsa E.")


func volver_taller():
	herramienta_en_forja = ""
	precision.hide()
	panel.show()
	actualizar_fabricacion()

func actualizar_fabricacion():
	panel.get_node("Materiales").text = texto_materiales()
	for nombre in ["pico", "hacha", "espada"]:
		var boton = panel.get_node(nombre.capitalize())
		boton.disabled = nombre in inventario.herramientas
		if nombre in inventario.herramientas:
			boton.text = "%s — %d %%" % [nombre.to_upper(), inventario.calidades[nombre]]
			boton.icon = load("res://nivel_1/assets/objetos/" + nombre + ".png")
			boton.add_theme_color_override("font_disabled_color", Color("#b7d69a"))
		else:
			var receta = inventario.recetas[nombre]
			boton.text = "%s — %d MADERA + %d PIEDRA" % ["X".repeat(nombre.length()), receta["madera"], receta["piedra"]]
			if receta["cuerda"] > 0:
				boton.text += " + %d CUERDA" % receta["cuerda"]
			boton.icon = load("res://nivel_1/assets/objetos/" + nombre + "_silueta.png")

func picar_roca(objeto):
	if not misiones.fabricar:
		mensaje("Fabrica las tres herramientas primero.")
		return
	if golpes_espada < golpes_espada_meta:
		mensaje("Antes de picar, practica la ESPADA con el muñeco: tecla 3 + E (%d/3)." % golpes_espada)
		return
	if herramienta != "pico":
		mensaje("Necesitas equipar el PICO con la tecla 1.")
		return
	if objeto.get_meta("requiere_troncos", false) and troncos_cortados < troncos_necesarios:
		mensaje("La roca está rodeada de troncos. Despeja el camino con el HACHA.")
		return
	if jugador.cargando:
		mensaje("Lleva el bloque al atrio antes de extraer otro.")
		return
	if tiempo_golpe > 0 or misiones.construir:
		return
	if energia < Progreso.costo_energia(5):
		avisar_agotamiento()
		return
	# Cada roca recuerda sus propios golpes. Las dos últimas son más pequeñas.
	tiempo_golpe = 0.45
	energia -= Progreso.costo_energia(5)
	var meta = golpes_necesarios(objeto.get_meta("meta_golpes", 4), "pico")
	var golpes_roca = objeto.get_meta("golpes", 0) + 1
	objeto.set_meta("golpes", golpes_roca)
	presentacion.sonar_accion("piedra")
	jugador.mostrar_impacto(objeto.global_position, "pico")
	objeto.get_node("Resistencia").value = 100 - golpes_roca * 100.0 / meta
	objeto.get_node("Sprite2D").modulate = Color(0.8, 0.8, 0.8)
	mensaje("Picando roca: %d/%d golpes" % [golpes_roca, meta])
	if golpes_roca >= meta:
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		objeto.hide()
		piedras_extraidas += 1
		cargar(preload("res://nivel_1/assets/objetos/bloque.png"))
		mensaje("¡Piedra extraída! Llévala hasta el atrio.")
	actualizar_interfaz()

func cortar_tronco(objeto):
	if not misiones.fabricar:
		mensaje("Primero fabrica el PICO, el HACHA y la ESPADA.")
		return
	if golpes_espada < golpes_espada_meta:
		mensaje("Antes de cortar, practica la ESPADA: pulsa 3 y luego E junto al muñeco (%d/3)." % golpes_espada)
		return
	if herramienta != "hacha":
		mensaje("Equipa el HACHA con la tecla 2.")
		return
	if tiempo_golpe > 0:
		return
	if energia < Progreso.costo_energia(5):
		avisar_agotamiento()
		return

	tiempo_golpe = 0.45
	energia -= Progreso.costo_energia(5)
	presentacion.sonar_accion("madera")
	jugador.mostrar_impacto(objeto.global_position, "hacha")

	var golpes_actuales = int(objeto.get_meta("golpes", 0)) + 1
	var meta = int(objeto.get_meta("meta_golpes", golpes_tronco_meta))
	objeto.set_meta("golpes", golpes_actuales)
	golpes_tronco = golpes_actuales
	objeto.get_node("Resistencia").value = 100 - golpes_actuales * 100.0 / meta
	mensaje("Cortando tronco: %d/%d golpes" % [golpes_actuales, meta])

	if golpes_actuales >= meta:
		objeto.get_node("Obstaculo/CollisionShape2D").set_deferred("disabled", true)
		objeto.remove_from_group("interactuable")
		objeto.hide()
		troncos_cortados += 1
		tronco_cortado = troncos_cortados >= troncos_necesarios
		if tronco_cortado:
			mensaje("¡Camino despejado! Ya puedes llegar a la roca rodeada de troncos.")
		else:
			mensaje("¡Tronco despejado! (%d/%d). Busca los demás troncos." % [troncos_cortados, troncos_necesarios])
	actualizar_interfaz()

func entrenar(objeto):
	if not misiones.fabricar:
		mensaje("Primero fabrica las tres herramientas en la mesa.")
		return
	if herramienta != "espada":
		mensaje("Para practicar, equipa la ESPADA con la tecla 3 y pulsa E junto al muñeco.")
		return
	if tiempo_golpe > 0 or golpes_espada >= golpes_espada_meta:
		return
	if energia < Progreso.costo_energia(4):
		avisar_agotamiento()
		return
	tiempo_golpe = 0.45
	energia -= Progreso.costo_energia(4)
	presentacion.sonar_evento("espada")
	jugador.mostrar_corte(objeto.global_position)
	CombateVisual.impacto($Mapa,objeto.position,"-1",Color("#ffe0a5"),objeto)
	CombateVisual.hitstop($Mapa,0.045)
	golpes_espada += 1
	objeto.get_node("Resistencia").value = 100 - golpes_espada * 100.0 / golpes_espada_meta
	mensaje("Entrenamiento: %d/%d golpes" % [golpes_espada, golpes_espada_meta])
	if golpes_espada >= golpes_espada_meta:
		presentacion.sonar_evento("mision")
		mensaje("¡ESPADA DOMINADA! Ya puedes usar el HACHA y el PICO. Ganaste 1 pan.")
		comida += 1
	actualizar_interfaz()

func golpes_necesarios(golpes_base: int, nombre: String) -> int:
	return ceili(golpes_base * 100.0 / inventario.calidades[nombre])

func avisar_agotamiento():
	mensaje("No tienes suficiente estamina.")
	tutorial("estamina", "RECUPERA ENERGÍA", "Descansa con Doña Rosa para recuperar toda la energía. Si tienes pan, puedes usar 4 para recuperar hasta 40 puntos.")

func colocar_piedra():
	if not lotes_en_mochila.is_empty():
		mensaje("Entrega los materiales de la mochila en la mesa.")
		return
	if not carga_es_bloque:
		mensaje("Extrae una roca en la cantera al sureste y tráela hasta aquí.")
		return
	if not tronco_cortado:
		mensaje("Despeja los 3 troncos con el HACHA antes de colocar piedras (%d/%d)." % [troncos_cortados, troncos_necesarios])
		return
	if golpes_espada < golpes_espada_meta:
		mensaje("Te falta practicar: equipa la ESPADA con 3 y pulsa E junto al muñeco tres veces (%d/3)." % golpes_espada)
		return
	modal = true
	jugador.bloqueado = true
	colocacion.get_node("Titulo").text = "PIEDRA %d DE 3" % (piedras_colocadas + 1)
	colocacion.get_node("Detalle").text = "Coloca la piedra en el hueco. Aumentará un 10% la obra."
	var nombres = ["Izquierda", "Centro", "Derecha"]
	for i in range(3):
		var opcion = colocacion.get_node(nombres[i])
		if i == hueco_actual():
			opcion.text = "HUECO"
			opcion.icon = null
		else:
			opcion.text = nombres[i].to_upper()
			opcion.icon = preload("res://nivel_1/assets/objetos/bloque.png")
	colocacion.show()

func hueco_actual():
	# El hueco cambia para cada piedra: centro, izquierda y derecha.
	return [1, 0, 2][mini(piedras_colocadas, 2)]

func elegir_hueco(indice):
	if indice == hueco_actual():
		confirmar_piedra()
	else:
		colocacion.get_node("Detalle").text = "Esa posición está ocupada. Prueba otro espacio."

func cerrar_colocacion():
	colocacion.hide()
	modal = false
	jugador.bloqueado = false

func confirmar_piedra():
	if not jugador.cargando or piedras_colocadas >= 3:
		return
	colocacion.hide()
	soltar_carga()
	presentacion.sonar("colocar")
	piedras_colocadas += 1
	# Cada piedra equivale a diez puntos del atrio completo (no del nivel).
	construccion = piedras_colocadas * 10
	var nombre_bloque = "BloqueColocado"
	if piedras_colocadas > 1:
		nombre_bloque += str(piedras_colocadas)
	$Mapa.get_node(nombre_bloque).show()
	Progreso.piedras_colocadas = piedras_colocadas
	Progreso.construccion = construccion
	mensaje("¡Piedra colocada! Atrio al %d%%." % construccion)
	if piedras_colocadas < 3:
		modal = false
		jugador.bloqueado = false
		actualizar_interfaz()
		return
	misiones.construir = true
	experiencia += 40
	presentacion.sonar_evento("mision")
	terminado = true
	presentacion.cerrar_nivel_en_hora()
	Progreso.hora_ficticia = 22 * 60
	Progreso.mochila_obtenida = mochila_obtenida
	Progreso.herramientas = inventario.herramientas.duplicate()
	Progreso.calidades = inventario.calidades.duplicate()
	Progreso.materiales = inventario.materiales.duplicate()
	Progreso.herramienta_equipada = herramienta
	Progreso.vida = vida
	Progreso.energia = energia
	Progreso.experiencia = experiencia
	Progreso.comida = comida
	actualizar_interfaz()
	mostrar_aviso("¡NIVEL 1 COMPLETADO!", "El atrio ya está al 30%.|DOÑA ROSA: Has trabajado bien, muchacho. Si alguien te ofrece ayuda entre las sombras, ten cuidado con lo que prometes.|CANTUÑA: La noche apenas comienza. Todavía queda trabajo.", "Ir al nivel 2", "final")

func mostrar_aviso(titulo, texto, boton, modo):
	modo_aviso = modo
	modal = true
	jugador.bloqueado = true
	aviso.get_node("Titulo").text = titulo
	paginas_aviso.clear()
	for pagina in str(texto).split("|"):
		paginas_aviso.append(pagina)
	configurar_pagina_aviso(paginas_aviso.pop_front())
	letras = 0.0
	aviso.get_node("Texto").visible_characters = 0
	boton_aviso = boton
	aviso.get_node("Continuar").text = "ESPACIO · mostrar texto"
	aviso.get_node("Skip").hide()
	aviso.show()

func configurar_pagina_aviso(pagina: String):
	var titulo = str(aviso.get_node("Titulo").text)
	if pagina.begins_with("CANTUÑA: "):
		titulo = "CANTUÑA"
		pagina = pagina.trim_prefix("CANTUÑA: ")
	elif pagina.begins_with("DON PEDRO: "):
		titulo = "DON PEDRO"
		pagina = pagina.trim_prefix("DON PEDRO: ")
	elif pagina.begins_with("DOÑA ROSA: "):
		titulo = "DOÑA ROSA"
		pagina = pagina.trim_prefix("DOÑA ROSA: ")
	aviso.get_node("Titulo").text = titulo
	aviso.get_node("Texto").text = pagina
	actor_aviso = null
	if titulo == "DOÑA ROSA":
		actor_aviso = $Mapa/Rosa
	elif titulo == "CANTUÑA":
		actor_aviso = jugador
	elif titulo == "DON PEDRO":
		actor_aviso = $Mapa/DonPedro
	elif titulo == "JULIAN":
		actor_aviso = $Mapa/Bodyguard
	aviso.position = Vector2(142,372) if is_instance_valid(actor_aviso) else Vector2(142,118)
	aviso.size = Vector2(580,264 if is_instance_valid(actor_aviso) else 390)
	aviso.get_node("Retrato").visible = titulo == "DOÑA ROSA"
	aviso.get_node("Texto").offset_left = 128 if titulo == "DOÑA ROSA" else 28
	aviso.get_node("Texto").offset_bottom = 190 if is_instance_valid(actor_aviso) else 298
	var seguir = aviso.get_node("Continuar")
	seguir.position.y = 202 if is_instance_valid(actor_aviso) else 326

func cerrar_aviso():
	jugador.sonar_confirmacion()
	var texto = aviso.get_node("Texto")
	if letras < texto.text.length():
		letras = texto.text.length()
		texto.visible_characters = -1
		aviso.get_node("Continuar").text = "ESPACIO · siguiente" if not paginas_aviso.is_empty() else "ESPACIO · " + boton_aviso.to_lower()
		return
	if not paginas_aviso.is_empty():
		configurar_pagina_aviso(paginas_aviso.pop_front())
		letras = 0.0
		texto.visible_characters = 0
		aviso.get_node("Continuar").text = "ESPACIO · mostrar texto"
		return
	saltar_aviso()

func saltar_aviso():
	if not efectos_iniciados:
		presentacion.sonar("musica")
		efectos_iniciados = true
	if modo_aviso == "final":
		modal = false
		jugador.bloqueado = false
		jugador.velocity = Vector2.ZERO
		get_tree().paused = false
		Progreso.cofres_abiertos.clear()
		get_tree().call_deferred("change_scene_to_file", "res://nivel_2/escenas/nivel_2.tscn")
		return
	aviso.hide()
	modal = false
	jugador.bloqueado = false

func mensaje(texto):
	ui.get_node("Mensaje").text = texto
	ui.get_node("Mensaje").show()
	ui.get_node("MensajeFondo").show()
	mensaje_tiempo = 3.0
	ui.get_node("MensajeFondo").modulate.a = 1.0
	ui.get_node("Mensaje").modulate.a = 1.0

func texto_materiales():
	return "Madera: %d   Piedra: %d   Cuerda: %d" % [inventario.materiales["madera"], inventario.materiales["piedra"], inventario.materiales["cuerda"]]

func actualizar_interfaz():
	jugador.mostrar_equipo(herramienta)
	ui.get_node("Vida").value = vida
	ui.get_node("Energia").value = energia
	ui.get_node("Construccion").value = construccion
	$Mapa/Atrio/Construccion.value = construccion
	$Mapa/Atrio/ProgresoTexto.text = "OBRA: %d%%" % construccion
	ui.get_node("ExperienciaBarra").value = experiencia
	ui.get_node("Experiencia").text = "Exp. 1/3: %d/100" % experiencia
	alerta_vida.actualizar_estrellas(float(experiencia))
	presentacion.actualizar_inventario(
		inventario,
		comida,
		herramienta,
		jugador.get_node("Carga").texture if jugador.cargando else null,
		mochila_obtenida,
		lotes_en_mochila.size()
	)
	var texto = "[b]%d/3 completadas[/b]\n" % misiones.cantidad_completada()
	texto += misiones.texto_mision("1. Recolectar materiales", misiones.recolectar) + "\n"
	if not misiones.recolectar:
		if not cuerdas_entregadas:
			texto += "   " + objetivo_pendiente() + "\n"
			if encargo_flores:
				texto += "   Flores %d/3\n" % flores
		else:
			if not $Mapa/CofreCuerda.get_meta("abierto", false):
				texto += "   Abre el cofre de Rosa\n"
			texto += "   Madera %d/6 · Piedra %d/6\n   Cuerda %d/2\n" % [inventario.materiales["madera"], inventario.materiales["piedra"], inventario.materiales["cuerda"]]
	elif not misiones.fabricar:
		texto += "2. Fabricar herramientas (%d/3)\n" % inventario.herramientas.size()
	else:
		texto += misiones.texto_mision("2. Fabricar herramientas", true) + "\n"
		texto += "3. Preparar la obra\n"
		texto += "   " + misiones.texto_mision("ESPADA: muñeco %d/3" % golpes_espada, golpes_espada >= golpes_espada_meta) + "\n"
		texto += "   " + misiones.texto_mision("HACHA: troncos %d/%d" % [troncos_cortados, troncos_necesarios], troncos_cortados >= troncos_necesarios) + "\n"
		texto += "   " + misiones.texto_mision("PICO: piedras %d/3" % piedras_extraidas, piedras_extraidas >= 3) + "\n"
		texto += "   " + misiones.texto_mision("ATRIO: colocar %d/3" % piedras_colocadas, misiones.construir) + "\n"
	if not lotes_en_mochila.is_empty():
		texto += "   Mochila: %d/3. Sigue la guía.\n" % lotes_en_mochila.size()
	elif carga_es_bloque:
		texto += "   Lleva el bloque al atrio.\n"
	ui.get_node("Misiones").text = texto




func destino_mision() -> Node2D:
	if modal or terminado:
		return null
	if not encargo_flores or (flores >= 3 and not cuerdas_entregadas):
		return $Mapa/Rosa
	var candidatos: Array = []
	if flores < 3:
		for n in $Mapa.get_children():
			if n.get_meta("tipo","") == "flor":
				candidatos.append(n)
		return Orientacion.cercano(jugador,candidatos)
	if carga_es_bloque:
		return $Mapa/Atrio
	if not lotes_en_mochila.is_empty() and (not mochila_obtenida or lotes_en_mochila.size() >= 3):
		return $Mapa/Mesa
	if not misiones.fabricar:
		# La mochila ahorra viajes; la guía no obliga a regresar con un solo lote.
		if not mochila_obtenida and $Mapa/Cofre1.visible and not $Mapa/Cofre1.get_meta("abierto",false):
			return $Mapa/Cofre1
		if $Mapa/CofreCuerda.visible and not $Mapa/CofreCuerda.get_meta("abierto",false):
			return $Mapa/CofreCuerda
		if $Mapa/Cuerdas.visible and inventario.materiales["cuerda"] < 2:
			return $Mapa/Cuerdas
		var necesarios = {"madera":0,"piedra":0,"cuerda":0}
		for receta in inventario.recetas:
			if receta not in inventario.herramientas:
				for tipo in necesarios:
					necesarios[tipo] += int(inventario.recetas[receta][tipo])
		var en_camino = {"madera":0,"piedra":0,"cuerda":0}
		for lote in lotes_en_mochila:
			var tipo_lote = str(lote.get_meta("tipo",""))
			if en_camino.has(tipo_lote):
				en_camino[tipo_lote] += int(lote.get_meta("cantidad",1))
		for n in $Mapa.get_children():
			var tipo = str(n.get_meta("tipo",""))
			if tipo == "cofre_cuerda" and inventario.materiales["cuerda"] < necesarios["cuerda"] and not n.get_meta("abierto",false):
				candidatos.append(n)
			elif necesarios.has(tipo) and inventario.materiales[tipo] + en_camino[tipo] < necesarios[tipo]:
				candidatos.append(n)
		var recurso = Orientacion.cercano(jugador,candidatos)
		return recurso if recurso != null else $Mapa/Mesa
	if golpes_espada < golpes_espada_meta:
		return $Mapa/Muneco
	for n in $Mapa.get_children():
		if n.get_meta("tipo","") == ("tronco" if troncos_cortados < troncos_necesarios else "roca"):
			candidatos.append(n)
	return Orientacion.cercano(jugador,candidatos)

# SHIFT: un impulso corto, sin repetir por mantener la tecla.
func usar_dash() -> void:
	if terminado or modal or jugador.dash_recarga > 0.0 or jugador.bloqueado:
		return
	var costo = Progreso.costo_energia(3.0)
	if energia < costo:
		mensaje("No tienes energía para el dash. Come pan con 4 o descansa.")
		return
	if jugador.iniciar_dash():
		energia -= costo
		actualizar_interfaz()
