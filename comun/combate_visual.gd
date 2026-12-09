extends RefCounted

# Retroalimentación exclusivamente visual; no altera daño ni tiempos.
static func impacto(mapa: Node2D, pos: Vector2, texto: String, color: Color, objetivo: Node2D = null) -> void:
	# Evita una nube de avisos al bloquear varios proyectiles a la vez.
	if texto == "BLOQUEO":
		var ahora = Time.get_ticks_msec()
		if ahora - int(mapa.get_meta("ultimo_aviso_bloqueo", -1000)) < 280:
			return
		mapa.set_meta("ultimo_aviso_bloqueo", ahora)
	var etiqueta = Label.new()
	etiqueta.text = texto
	etiqueta.position = pos+Vector2(-49,-61)
	etiqueta.size = Vector2(98,25)
	etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiqueta.add_theme_font_size_override("font_size",17)
	etiqueta.add_theme_color_override("font_color",color)
	etiqueta.add_theme_color_override("font_outline_color",Color("#211b20"))
	etiqueta.add_theme_constant_override("outline_size",5)
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	etiqueta.z_index = 15
	var material = CanvasItemMaterial.new()
	material.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	etiqueta.material = material
	mapa.add_child(etiqueta)
	var t = etiqueta.create_tween().set_parallel(true)
	t.tween_property(etiqueta,"position:y",etiqueta.position.y-27,0.62)
	t.tween_property(etiqueta,"modulate:a",0.0,0.35).set_delay(0.27)
	t.chain().tween_callback(etiqueta.queue_free)
	if is_instance_valid(objetivo):
		var sprite = objetivo.get_node_or_null("Sprite2D") as Sprite2D
		if sprite != null:
			sprite.self_modulate = Color(1.6,1.6,1.6)
			var destello = sprite.create_tween()
			destello.tween_property(sprite,"self_modulate",Color.WHITE,0.15)

static func desaparecer(n: Node2D, duracion: float = 0.45) -> void:
	humo(n,duracion+0.25,true)

# Nubes pixeladas pequeñas, con un sonido por grupo para evitar saturación.
static func humo(n: Node2D, duracion: float = 0.8, liberar: bool = false) -> void:
	if not is_instance_valid(n):
		return
	var padre = n.get_parent() as Node2D
	if padre == null:
		return
	var centro = n.position + Vector2(0,-12)
	var ahora = Time.get_ticks_msec()
	if ahora - int(padre.get_meta("ultimo_humo",-1000)) > 350:
		padre.set_meta("ultimo_humo",ahora)
		var audio = AudioStreamPlayer2D.new()
		audio.bus = "Efectos"
		audio.stream = preload("res://comun/humo_suave.wav")
		audio.volume_db = -8.0
		audio.max_distance = 800.0
		padre.add_child(audio)
		audio.position = centro
		audio.finished.connect(audio.queue_free)
		audio.play()
	for i in range(8):
		var part = Polygon2D.new()
		var a = float(5+i%3*2)
		part.polygon = PackedVector2Array([Vector2(-a,-a*0.5),Vector2(-a*0.5,-a*0.5),Vector2(-a*0.5,-a),Vector2(a*0.5,-a),Vector2(a*0.5,-a*0.5),Vector2(a,-a*0.5),Vector2(a,a*0.5),Vector2(a*0.5,a*0.5),Vector2(a*0.5,a),Vector2(-a*0.5,a),Vector2(-a*0.5,a*0.5),Vector2(-a,a*0.5)])
		part.color = [Color(0.49,0.46,0.53,0.32),Color(0.68,0.63,0.69,0.38),Color(0.79,0.73,0.77,0.28)][i%3]
		part.position = centro + Vector2.from_angle(i*2.399)*float(i%3*4)
		part.z_index = 12
		padre.add_child(part)
		var rumbo = Vector2.from_angle(i*2.399)*float(9+i%3*4)+Vector2(0,-22)
		var t = part.create_tween().set_parallel(true)
		t.tween_property(part,"position",part.position+rumbo,duracion)
		t.tween_property(part,"scale",Vector2.ONE*1.35,duracion)
		t.tween_property(part,"modulate:a",0.0,duracion*0.82).set_delay(duracion*0.18)
		t.chain().tween_callback(part.queue_free)
	var salida = n.create_tween()
	salida.tween_property(n,"modulate:a",0.0,duracion*0.70)
	if liberar:
		salida.tween_callback(n.queue_free)
	else:
		salida.tween_callback(n.hide)

# Hitstop local: detiene simulación y movimiento sin tocar Engine.time_scale.
static func hitstop(mapa: Node2D, duracion: float = 0.055) -> void:
	mapa.set_meta("hitstop",maxf(float(mapa.get_meta("hitstop",0.0)),duracion))

static func congelado(mapa: Node2D, delta: float) -> bool:
	var restante = float(mapa.get_meta("hitstop",0.0))
	if restante <= 0.0:
		return false
	mapa.set_meta("hitstop",maxf(0.0,restante-delta))
	return true
