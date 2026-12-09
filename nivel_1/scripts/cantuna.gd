extends CharacterBody2D

# Valores modificables desde el Inspector de Godot.
@export var velocidad = 160.0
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
	var direccion = global_position - desde
	if direccion.length_squared() < 1.0:
		direccion = Vector2.DOWN
	retroceso = direccion.normalized() * fuerza

func _physics_process(delta):
	if float(get_parent().get_meta("hitstop",0.0)) > 0.0:
		return
	tiempo_corte = maxf(0.0, tiempo_corte - delta)
	actualizar_equipo_visual()
	if bloqueado:
		retroceso = Vector2.ZERO
		velocity = Vector2.ZERO
		dibujo.frame = fila * 3
		return
	var direccion = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_W):
		direccion.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		direccion.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		direccion.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		direccion.x += 1
	direccion = direccion.limit_length(1.0)
	var rapidez = velocidad
	if cargando:
		rapidez *= 0.78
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
