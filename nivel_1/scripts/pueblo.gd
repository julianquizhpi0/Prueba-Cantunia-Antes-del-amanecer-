extends RefCounted

# NPC compartidos por los tres niveles, con el mismo estilo de sprites.
# Se reposicionan para evitar solaparse con la mesa, el atrio y los cofres.
static func crear(mapa: Node2D) -> Array[Node2D]:
	var resultado: Array[Node2D] = []
	var vecinos = [
		["Bodyguard", "BODYGUARD", "bodyguard", Vector2(920, 165)],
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
