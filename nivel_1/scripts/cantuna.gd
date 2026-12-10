extends CharacterBody2D

# Valores modificables desde el Inspector de Godot.
@export var velocidad = 240.0
@export var distancia_dash = 118.0 # Algo menos de dos baldosas de 64 px.
@export var duracion_dash = 0.18
@export var recarga_dash = 1.15
var dash_restante = 0.0
var dash_recarga = 0.0
var direccion_dash = Vector2.DOWN
var rastro_timer = 0.0
var bloqueado = false
var cargando = false
var fila = 0
var tiempo_animacion = 0.0
@onready var dibujo = $Sprite2D
var equipo_visual: Sprite2D
var equipo_visible = ""
var ocultar_equipo = false
var tiempo_corte = 0.0
var retroceso = Vector2.ZERO
var audio_dialogo: AudioStreamPlayer
var audio_dash: AudioStreamPlayer

func _ready():
	equipo_visual = Sprite2D.new()
	equipo_visual.name = "HerramientaEquipada"
	equipo_visual.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	equipo_visual.scale = Vector2(0.92, 0.92)
	equipo_visual.z_index = 1
	add_child(equipo_visual)
	equipo_visual.hide()
	audio_dialogo = AudioStreamPlayer.new()
	audio_dialogo.bus = "Efectos"
	audio_dialogo.stream = preload("res://nivel_1/assets/audio/complementos/confirmar_dialogo.wav")
	audio_dialogo.volume_db = -9.5
	add_child(audio_dialogo)
	audio_dash = AudioStreamPlayer.new()
	audio_dash.bus = "Efectos"
	audio_dash.stream = preload("res://comun/dash.wav")
	audio_dash.volume_db = -15.0
	add_child(audio_dash)

func sonar_confirmacion():
	# Canal independiente: los efectos de combate no cortan el sonido de diálogo.
	if is_instance_valid(audio_dialogo):
		audio_dialogo.play()

# Los tres niveles usan el mismo dibujo de la herramienta seleccionada.
func mostrar_equipo(nombre: String):
	if nombre == equipo_visible:
		return
	equipo_visible = nombre
	if nombre in ["pico", "hacha", "espada"]:
		equipo_visual.texture = load("res://nivel_1/assets/objetos/" + nombre + ".png")
	else:
		equipo_visual.texture = null
	actualizar_equipo_visual()

# Anclajes a la altura de la mano: abajo, izquierda, derecha, arriba.
func actualizar_equipo_visual():
	if not is_instance_valid(equipo_visual):
		return
	var lado = clampi(fila, 0, 3)
	var posiciones = [Vector2(17, -8), Vector2(-19, -11), Vector2(19, -11), Vector2(17, -23)]
	var angulos = [0.22, -0.18, 0.18, -0.12]
	var paso = sin(tiempo_animacion * 14.0) * 1.5 if velocity.length() > 8.0 else 0.0
	equipo_visual.position = posiciones[lado] + Vector2(0, paso)
	equipo_visual.flip_h = lado == 1
	equipo_visual.rotation = angulos[lado]
	if tiempo_corte > 0.0 and equipo_visible in ["espada", "pico", "hacha"]:
		var avance = 1.0 - tiempo_corte / 0.19
		equipo_visual.rotation += lerpf(-1.1, 0.85, avance) * (-1.0 if lado == 1 else 1.0)
	equipo_visual.z_index = -1 if lado == 3 else 1
	equipo_visual.visible = equipo_visual.texture != null and not ocultar_equipo

# Fragmentos de madera o piedra y movimiento de la herramienta al golpear.
func mostrar_impacto(destino: Vector2, tipo: String):
	mostrar_corte(destino)
	var centro = Node2D.new()
	centro.z_index = 8
	get_parent().add_child(centro)
	centro.global_position = destino + Vector2(0, -10)
	var colores = [Color("#a96d39"), Color("#e3ba78"), Color("#80502b")] if tipo == "hacha" else [Color("#b7b9b4"), Color("#ece6ce"), Color("#777d83")]
	var anim = centro.create_tween().set_parallel(true)
	for i in range(9):
		var part = Polygon2D.new()
		var tam = float(randi_range(3, 6))
		part.polygon = PackedVector2Array([Vector2.ZERO, Vector2(tam,0), Vector2(tam,tam), Vector2(0,tam)])
		part.color = colores[i % colores.size()]
		centro.add_child(part)
		var destino_part = Vector2(randf_range(-32,32),randf_range(-35,-8))
		anim.tween_property(part,"position",destino_part,0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		anim.tween_property(part,"modulate:a",0.0,0.32)
	anim.chain().tween_callback(centro.queue_free)

# La misma animación se usa en el muñeco, los diablillos y Lucifer.
# Solo se llama después de validar alcance, energía y tiempo entre golpes.
func mostrar_corte(destino: Vector2):
	var direccion = destino - global_position
	if direccion.length_squared() < 1.0:
		direccion = Vector2.DOWN
	if absf(direccion.x) > absf(direccion.y):
		fila = 1 if direccion.x < 0.0 else 2
	else:
		fila = 3 if direccion.y < 0.0 else 0
	dibujo.frame = fila * 3
	tiempo_corte = 0.19
	var arco = Line2D.new()
	arco.z_index = 6
	arco.width = 4.0
	arco.default_color = Color("#dfc396") if equipo_visible == "hacha" else (Color("#d5e0e0") if equipo_visible == "pico" else Color("#ffedbb"))
	var material_luz = CanvasItemMaterial.new()
	material_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	arco.material = material_luz
	# El arco queda en el lugar del golpe, no se desplaza con Cantuña.
	get_parent().add_child(arco)
	arco.global_position = global_position + Vector2(0, -12)
	var angulo = direccion.angle()
	for i in range(9):
		arco.add_point(Vector2.from_angle(angulo - 0.85 + float(i) * 0.21) * 43.0)
	var efecto = arco.create_tween()
	efecto.tween_property(arco, "modulate:a", 0.0, 0.19)
	efecto.tween_callback(arco.queue_free)
	actualizar_equipo_visual()

func empujar(desde: Vector2, fuerza: float):
	cancelar_dash()
	var direccion = global_position - desde
	if direccion.length_squared() < 1.0:
		direccion = Vector2.DOWN
	retroceso = direccion.normalized() * fuerza

# Dash de una pulsación: el nivel descuenta energía solo si comienza.
func iniciar_dash() -> bool:
	if bloqueado or dash_recarga > 0.0 or dash_restante > 0.0:
		return false
	var direccion = direccion_movimiento()
	if direccion == Vector2.ZERO:
		var direcciones = [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]
		direccion = direcciones[clampi(fila,0,3)]
	direccion_dash = direccion.normalized()
	dash_restante = duracion_dash
	dash_recarga = recarga_dash
	retroceso = Vector2.ZERO
	rastro_timer = 0.0
	audio_dash.pitch_scale = randf_range(0.96, 1.04)
	audio_dash.play()
	return true

func cancelar_dash() -> void:
	dash_restante = 0.0
	velocity = Vector2.ZERO

func direccion_movimiento() -> Vector2:
	var direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_W):
		direccion.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direccion.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direccion.x += 1
	return direccion.limit_length(1.0)

func rastro_dash() -> void:
	var sombra = Sprite2D.new()
	sombra.texture = dibujo.texture
	sombra.hframes = dibujo.hframes
	sombra.vframes = dibujo.vframes
	sombra.frame = dibujo.frame
	sombra.scale = dibujo.scale
	sombra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sombra.modulate = Color(0.86,0.90,1.0,0.26)
	sombra.z_index = 2
	get_parent().add_child(sombra)
	sombra.global_position = dibujo.global_position
	var t = sombra.create_tween()
	t.tween_property(sombra,"modulate:a",0.0,0.20)
	t.tween_callback(sombra.queue_free)

# Polvo pixelado en el suelo: queda detrás de Cantuña y se desvanece.
# Se genera únicamente al avanzar con el dash, no al caminar normalmente.
func particulas_dash(origen: Vector2) -> void:
	var polvo = Node2D.new()
	polvo.z_index = 3
	get_parent().add_child(polvo)
	polvo.global_position = origen + Vector2(0, 3)
	var lateral = direccion_dash.orthogonal()
	# Un poco de luz propia permite ver el polvo también durante la noche.
	var luz_polvo = CanvasItemMaterial.new()
	luz_polvo.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var colores = [Color(0.83, 0.72, 0.53, 0.84), Color(0.98, 0.90, 0.73, 0.76), Color(0.68, 0.58, 0.44, 0.66)]
	var anim = polvo.create_tween().set_parallel(true)
	for indice_mota in range(9):
		var mota = Polygon2D.new()
		var tam = float(randi_range(4, 7))
		mota.polygon = PackedVector2Array([Vector2.ZERO, Vector2(tam, 0), Vector2(tam, tam), Vector2(0, tam)])
		mota.color = colores[indice_mota % colores.size()]
		mota.material = luz_polvo
		mota.position = -direccion_dash * randf_range(5.0, 15.0) + lateral * randf_range(-12.0, 12.0)
		polvo.add_child(mota)
		var destino = mota.position - direccion_dash * randf_range(20.0, 38.0) + lateral * randf_range(-19.0, 19.0) + Vector2(0, -9)
		anim.tween_property(mota, "position", destino, 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		anim.tween_property(mota, "modulate:a", 0.0, 0.32)
		anim.tween_property(mota, "scale", Vector2(0.45, 0.45), 0.32)
	# Dos líneas de velocidad cortas que desaparecen junto al polvo.
	for indice_linea in range(2):
		var linea = Line2D.new()
		linea.width = 2.0
		linea.default_color = Color(0.98, 0.91, 0.76, 0.54)
		linea.material = luz_polvo
		linea.position = lateral * (-13.0 if indice_linea == 0 else 13.0) + Vector2(0, -12)
		linea.add_point(-direccion_dash * 24.0)
		linea.add_point(-direccion_dash * 5.0)
		polvo.add_child(linea)
		anim.tween_property(linea, "position", linea.position - direccion_dash * 12.0, 0.20)
		anim.tween_property(linea, "modulate:a", 0.0, 0.20)
	anim.chain().tween_callback(polvo.queue_free)

func _physics_process(delta):
	if float(get_parent().get_meta("hitstop",0.0)) > 0.0:
		return
	dash_recarga = maxf(0.0,dash_recarga-delta)
	tiempo_corte = maxf(0.0, tiempo_corte - delta)
	actualizar_equipo_visual()
	if bloqueado:
		cancelar_dash()
		retroceso = Vector2.ZERO
		velocity = Vector2.ZERO
		dibujo.frame = fila * 3
		return
	var direccion = direccion_movimiento()
	if dash_restante > 0.0:
		direccion = direccion_dash
		var paso = minf(delta,dash_restante)
		velocity = direccion * distancia_dash / duracion_dash
		# El cuerpo físico detiene el dash ante muros, árboles y troncos.
		var origen_paso = global_position
		var choque = move_and_collide(velocity * paso)
		dash_restante = maxf(0.0,dash_restante-paso)
		rastro_timer -= delta
		if rastro_timer <= 0.0 and global_position.distance_squared_to(origen_paso) > 1.0:
			particulas_dash(origen_paso)
			rastro_dash()
			rastro_timer = 0.045
		if choque != null:
			cancelar_dash()
	else:
		var rapidez = velocidad
		if cargando:
			rapidez *= 0.88
		velocity = direccion * rapidez + retroceso
		retroceso = retroceso.move_toward(Vector2.ZERO, delta * 1100.0)
		move_and_slide()
	position.x = clampf(position.x, 18, 1422)
	position.y = clampf(position.y, 46, 900)
	# Las filas de la hoja de sprites corresponden a abajo, izquierda, derecha y arriba.
	if direccion != Vector2.ZERO:
		if abs(direccion.x) > abs(direccion.y):
			if direccion.x < 0:
				fila = 1
			else:
				fila = 2
		elif direccion.y < 0:
			fila = 3
		else:
			fila = 0
		tiempo_animacion += delta
		dibujo.frame = fila * 3 + 1 + int(tiempo_animacion * 7) % 2
	else:
		dibujo.frame = fila * 3
	$Carga.visible = cargando
	actualizar_equipo_visual()
