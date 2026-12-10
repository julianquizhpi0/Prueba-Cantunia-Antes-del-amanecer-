extends RefCounted

# NPC compartidos por los tres niveles, con el mismo estilo de sprites.
# Se reposicionan para evitar solaparse con la mesa, el atrio y los cofres.
static func crear(mapa: Node2D) -> Array[Node2D]:
	var resultado: Array[Node2D] = []
	var vecinos = [
		["Bodyguard", "JULIAN", "bodyguard", PUESTO_GUARDIA],
		["DonPedro", "DON PEDRO", "don_pedro", Vector2(335, 790)]
	]
	for datos in vecinos:
		var n = Node2D.new()
		n.name = datos[0]
		n.position = datos[3]
		n.set_meta("tipo", "vecino")
		n.set_meta("nombre", datos[1])
		mapa.add_child(n)
		var sprite = Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.texture = load("res://nivel_1/assets/personajes/" + str(datos[2]) + ".png")
		sprite.scale = Vector2(2,2)
		sprite.position.y = -12
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		n.add_child(sprite)
		var rotulo = Label.new()
		rotulo.name = "Rotulo"
		rotulo.text = datos[1]
		rotulo.position = Vector2(-72,24)
		rotulo.size = Vector2(144,20)
		rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rotulo.add_theme_font_size_override("font_size", 14)
		rotulo.add_theme_color_override("font_color",Color("#fff0ce"))
		rotulo.add_theme_color_override("font_outline_color",Color("#283022"))
		rotulo.add_theme_constant_override("outline_size",5)
		rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		n.add_child(rotulo)
		resultado.append(n)
	return resultado

static func abrir_cofre(n: Node2D) -> void:
	n.set_meta("abierto", true)
	n.get_node("Sprite2D").texture = preload("res://nivel_1/assets/objetos/cofre_abierto.png")
	Progreso.cofres_abiertos[str(n.name)] = true

static func restaurar_cofres(mapa: Node2D) -> Array[Node2D]:
	var disponibles: Array[Node2D] = []
	for nombre in ["Cofre1", "Cofre2", "Cofre3"]:
		var n = mapa.get_node_or_null(nombre) as Node2D
		if n == null:
			continue
		n.show()
		if Progreso.cofres_abiertos.has(nombre):
			abrir_cofre(n)
		else:
			n.set_meta("abierto", false)
			n.get_node("Sprite2D").texture = preload("res://nivel_1/assets/objetos/cofre_mejorado.png")
			disponibles.append(n)
	return disponibles

# Julian permanece junto a la iglesia, en un sector más amplio del noreste.
# Se conserva Bodyguard como nombre interno del nodo para no romper referencias.
const PUESTO_GUARDIA = Vector2(920,225)
const ZONA_GUARDIA = Rect2(840,100,480,380)

static func en_zona_guardia(p: Vector2) -> bool:
	return ZONA_GUARDIA.has_point(p) and (p.x <= 950.0 or p.y >= 255.0)

static func actualizar_guardia(mapa: Node2D, jugador: Node2D, amenazas: Array, delta: float) -> Node2D:
	var guardia = mapa.get_node_or_null("Bodyguard") as Node2D
	if guardia == null:
		return null
	var espera = maxf(0.0,float(guardia.get_meta("recarga_guardia",0.0))-delta)
	guardia.set_meta("recarga_guardia",espera)
	var sprite = guardia.get_node_or_null("Sprite2D") as Sprite2D
	# Dar prioridad a hablar con Cantuña; tampoco se mueve durante diálogos.
	if guardia.position.distance_to(jugador.position) < 85.0:
		if sprite != null:
			sprite.position.y = -12.0
		return null
	var blanco: Node2D = null
	var distancia = INF
	for n in amenazas:
		if not is_instance_valid(n) or not n.is_visible_in_tree() or not en_zona_guardia(n.global_position):
			continue
		var d = guardia.global_position.distance_to(n.global_position)
		if d < distancia:
			distancia = d
			blanco = n
	var destino = blanco.global_position if blanco != null else PUESTO_GUARDIA
	# Rodear el muro de la iglesia: primero bajar por la izquierda o volver por el sur.
	if guardia.position.y < 255.0 and destino.x > 950.0:
		destino = Vector2(920,265)
	elif destino.y < 255.0 and guardia.position.x > 950.0:
		destino = Vector2(920,265)
	if blanco != null and distancia <= 45.0:
		if sprite != null:
			sprite.position.y = -12.0
		if espera <= 0.0:
			guardia.set_meta("recarga_guardia",1.05)
			# Arco de golpe corto, igual de legible que los ataques de Cantuña.
			var arco = Line2D.new()
			arco.width = 3.0
			arco.default_color = Color("#d8e9ec")
			arco.z_index = 8
			mapa.add_child(arco)
			arco.global_position = guardia.global_position + Vector2(0,-10)
			var angulo = (blanco.global_position-guardia.global_position).angle()
			for i in range(7):
				arco.add_point(Vector2.from_angle(angulo-0.7+i*0.23)*33.0)
			var t = arco.create_tween()
			t.tween_property(arco,"modulate:a",0.0,0.2)
			t.tween_callback(arco.queue_free)
			return blanco
		return null
	var siguiente = guardia.position.move_toward(destino,95.0*delta)
	if en_zona_guardia(siguiente):
		var moviendo = guardia.position.distance_to(destino) > 2.0
		if sprite != null:
			if absf(destino.x-guardia.position.x)>2.0:
				sprite.flip_h = destino.x < guardia.position.x
			sprite.position.y = -12.0-absf(sin(float(Time.get_ticks_msec())*0.012))*2.5 if moviendo else -12.0
		guardia.position = siguiente
	return null
