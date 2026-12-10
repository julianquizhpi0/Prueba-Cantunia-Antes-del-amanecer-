extends Node2D

# Solo señala el objetivo vigente; no cambia la lógica de las misiones.
var destino: Node2D
var es_personaje = false
var reloj = 0.0
var es_enemigo = false

func preparar(padre: Node) -> void:
	var capa = CanvasLayer.new()
	capa.layer = 8
	padre.add_child(capa)
	capa.add_child(self)

func actualizar(delta: float, objetivo: Node2D, ocultar: bool) -> void:
	reloj += delta
	destino = objetivo
	visible = not ocultar and is_instance_valid(destino) and destino.is_visible_in_tree()
	if visible:
		var tipo = str(destino.get_meta("tipo_nivel2",destino.get_meta("tipo","")))
		es_personaje = tipo in ["florista","rosa","vecino","diablillo","lucifer"] or str(destino.name) in ["Rosa","DonPedro","Bodyguard","Lucifer"] or str(destino.name).begins_with("Diablillo")
		es_enemigo = tipo == "plaga" or str(destino.name).begins_with("Enemigo") or str(destino.name).begins_with("LuciferFinal")
	queue_redraw()

static func cercano(jugador: Node2D, candidatos: Array) -> Node2D:
	var mejor: Node2D = null
	var distancia = INF
	for n in candidatos:
		if not is_instance_valid(n) or not n is Node2D or not n.is_visible_in_tree():
			continue
		var d = jugador.global_position.distance_squared_to(n.global_position)
		if d < distancia:
			distancia = d
			mejor = n
	return mejor

func _draw() -> void:
	if not is_instance_valid(destino) or not visible:
		return
	# El área jugable ocupa los primeros 864 px; el panel lateral queda libre.
	var punto = destino.get_global_transform_with_canvas().origin
	var zona = Rect2(32,102,800,448)
	var oro = Color("#ffdb87")
	if zona.has_point(punto):
		if es_enemigo:
			draw_arc(punto+Vector2(0,12),21,0,TAU,20,Color(1,0.74,0.35,0.65),2)
		elif es_personaje:
			var p = punto + Vector2(0,-61+sin(reloj*3.0)*3)
			draw_circle(p,11,Color("#34271d"))
			draw_rect(Rect2(p+Vector2(-2,-7),Vector2(4,9)),oro)
			draw_rect(Rect2(p+Vector2(-2,5),Vector2(4,3)),oro)
		else:
			var p = punto + Vector2(0,-26)
			var pulso = 0.55+0.35*sin(reloj*4.0)
			for i in range(3):
				var q = p + Vector2.from_angle(reloj*0.6+i*TAU/3)*28
				draw_line(q-Vector2(4,0),q+Vector2(4,0),Color(1,0.9,0.55,pulso),2)
				draw_line(q-Vector2(0,4),q+Vector2(0,4),Color(1,0.9,0.55,pulso),2)
	else:
		var centro = zona.get_center()
		var rumbo = (punto-centro).normalized()
		var borde = centro + rumbo * minf(400.0/maxf(absf(rumbo.x),0.001),224.0/maxf(absf(rumbo.y),0.001))
		var lateral = rumbo.orthogonal()
		draw_circle(borde,25,Color("#34271d"))
		draw_arc(borde,24,0,TAU,32,oro,2.0)
		draw_colored_polygon(PackedVector2Array([borde+rumbo*17,borde-rumbo*12+lateral*12,borde-rumbo*6,borde-rumbo*12-lateral*12]),oro)
