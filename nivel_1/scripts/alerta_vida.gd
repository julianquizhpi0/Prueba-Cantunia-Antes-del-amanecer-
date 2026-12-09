extends CanvasLayer

# Aviso compartido por los tres niveles. No interfiere con el HUD ni con la entrada.
var borde: ColorRect
var aviso: Label
var sonido: AudioStreamPlayer
var intensidad = 0.0
var aviso_tiempo = 0.0
var recarga = 0.0
var critico = false

func _ready() -> void:
	layer = 4
	borde = ColorRect.new()
	borde.size = Vector2(864,648)
	borde.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader = Shader.new()
	shader.code = "shader_type canvas_item; render_mode unshaded; uniform float intensidad = 0.0; void fragment(){ vec2 p = UV - vec2(0.5); vec2 a = abs(p) * 2.0; float rect_borde = smoothstep(0.55, 1.0, max(a.x, a.y)); float radial = smoothstep(0.40, 0.88, length(p) * 1.65); float mascara = clamp(max(rect_borde, radial), 0.0, 1.0); COLOR = vec4(0.02,0.02,0.03, mascara * intensidad); }"
	var material_borde = ShaderMaterial.new()
	material_borde.shader = shader
	borde.material = material_borde
	add_child(borde)
	aviso = Label.new()
	aviso.position = Vector2(16,137)
	aviso.size = Vector2(832,25)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aviso.text = "¡VIDA BAJA! COME CON 4 O BUSCA DESCANSO"
	aviso.add_theme_font_size_override("font_size",16)
	aviso.add_theme_color_override("font_color",Color("#ffd0b1"))
	aviso.add_theme_color_override("font_outline_color",Color("#2d171a"))
	aviso.add_theme_constant_override("outline_size",5)
	aviso.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(aviso)
	aviso.hide()
	sonido = AudioStreamPlayer.new()
	sonido.bus = "Efectos"
	sonido.stream = preload("res://nivel_1/assets/audio/complementos/vida_baja.wav")
	sonido.volume_db = -14.0
	add_child(sonido)

func actualizar(vida: float, delta: float, silencio: bool = false) -> void:
	var baja = vida > 0.0 and vida <= 25.0
	if not baja and vida >= 32.0:
		critico = false
		recarga = 0.0
	recarga = maxf(0.0,recarga-delta)
	aviso_tiempo = maxf(0.0,aviso_tiempo-delta)
	if baja and not silencio and (not critico or recarga <= 0.0):
		critico = true
		recarga = 12.0
		aviso_tiempo = 3.0
		sonido.play()
	var meta = 0.74 * (1.0-clampf(vida/38.0,0.0,1.0)) if vida < 38.0 else 0.0
	intensidad = move_toward(intensidad,meta,delta*0.85)
	borde.material.set_shader_parameter("intensidad",intensidad if not silencio else 0.0)
	aviso.visible = baja and aviso_tiempo > 0.0 and not silencio

# Las tres estrellas identifican el avance global sin arrastrar el porcentaje anterior.
var estrellas_hud: Array[TextureRect] = []
var etapa = 1

func crear_estrellas(padre: Control, pos: Vector2, nivel: int) -> void:
	etapa = nivel
	for i in range(3):
		var estrella = TextureRect.new()
		estrella.texture = preload("res://nivel_1/assets/ui/estrella.png")
		estrella.position = pos + Vector2(i*18,0)
		estrella.size = Vector2(15,15)
		estrella.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		estrella.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		estrella.mouse_filter = Control.MOUSE_FILTER_IGNORE
		padre.add_child(estrella)
		estrellas_hud.append(estrella)
	actualizar_estrellas(0.0)

func actualizar_estrellas(puntos: float) -> void:
	for i in range(estrellas_hud.size()):
		var ganada = i < etapa-1 or (i == etapa-1 and puntos >= 100.0)
		estrellas_hud[i].modulate = Color("#ffd38b") if ganada else (Color.WHITE if i == etapa-1 else Color(0.38,0.38,0.38,0.72))
