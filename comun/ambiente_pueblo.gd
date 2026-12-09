extends Node2D

# Decoración no interactiva. No modifica el reloj ni las misiones.
var mapa: Node2D
var jugador: Node2D
var faroles: Array[PointLight2D] = []
var arboles: Array[Sprite2D] = []
var bases: Array[float] = []
var pedro: Node2D
var rosa: Node2D
var guardia: Node2D
var origen_guardia: Vector2
var tiempo = 0.0
var noche = 0.0
var amanecer = 0.0
var actividad = true
var linterna_encendida = false

func preparar(m: Node2D, j: Node2D) -> void:
	mapa = m
	jugador = j
	var adornos = preload("res://comun/decoracion_quito.gd").new()
	mapa.add_child(adornos)
	z_index = 3
	var material_luz = CanvasItemMaterial.new()
	material_luz.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = material_luz
	pedro = mapa.get_node_or_null("DonPedro") as Node2D
	rosa = mapa.get_node_or_null("Rosa") as Node2D
	guardia = mapa.get_node_or_null("Bodyguard") as Node2D
	if guardia != null:
		origen_guardia = guardia.position
	for nodo in mapa.get_children():
		if str(nodo.name).begins_with("Arbol"):
			var sprite = nodo.get_node_or_null("Sprite2D") as Sprite2D
			if sprite != null:
				arboles.append(sprite)
		if nodo.is_in_group("faroles"):
			for luz in nodo.get_children():
				if luz is PointLight2D:
					faroles.append(luz)
					bases.append(luz.energy)

func actualizar(delta: float, oscuridad: float, luz: bool, final: bool, ocupado: bool) -> void:
	tiempo += delta
	noche = clampf(oscuridad,0,1)
	amanecer = move_toward(amanecer,1.0 if final else 0.0,delta*0.5)
	linterna_encendida = luz
	actividad = not ocupado and not final
	for i in range(faroles.size()):
		if is_instance_valid(faroles[i]):
			faroles[i].energy = bases[i]*(1.0+0.075*sin(tiempo*2.1+i*1.9))*(1.0-amanecer)
	for i in range(arboles.size()):
		arboles[i].rotation = sin(tiempo*1.4+i)*0.018
	if is_instance_valid(pedro):
		var s = pedro.get_node_or_null("Sprite2D") as Sprite2D
		if s != null:
			s.rotation = sin(tiempo*lerpf(5.0,2.6,noche))*0.035 if actividad else 0.0
	if is_instance_valid(rosa):
		var s = rosa.get_node_or_null("Sprite2D") as Sprite2D
		if s != null:
			s.rotation = sin(tiempo*lerpf(3.0,1.5,noche))*0.025 if actividad else 0.0
	if is_instance_valid(guardia):
		var s = guardia.get_node_or_null("Sprite2D") as Sprite2D
		if s != null:
			s.scale = Vector2(2.0,2.0 + sin(tiempo*2.4)*0.055) if actividad else Vector2(2,2)
	queue_redraw()

func _draw() -> void:
	if mapa == null:
		return
	# Mariposas de pocos píxeles, alrededor del puesto y las flores.
	if noche<0.65:
		for i in range(6):
			var centro = Vector2(220,700) if i<3 else Vector2(650,430)
			var p = centro+Vector2(sin(tiempo*0.8+i*2.1)*70,cos(tiempo*1.1+i*1.8)*40)
			var ala = 2.0+2.0*absf(sin(tiempo*13+i))
			var c = Color(1,0.8,0.36,0.85*(1-noche)) if i%2==0 else Color(0.95,0.76,0.84,0.85*(1-noche))
			draw_rect(Rect2(p-Vector2(ala,2),Vector2(ala,4)),c)
			draw_rect(Rect2(p+Vector2(1,-2),Vector2(ala,4)),c)
			draw_rect(Rect2(p,Vector2(1,4)),Color("#6e5133"))
	# Hojas dispersas por el viento, de día y al amanecer.
	for i in range(12):
		var p = Vector2(fmod(i*137.0+tiempo*12.0,1400.0),fmod(i*83.0+sin(tiempo+i)*10.0+960.0,960.0))
		draw_rect(Rect2(p,Vector2(3,2)),Color(0.67,0.77,0.32,0.38*(1-noche)))
	if noche>0.15:
		for i in range(42):
			var p = Vector2(70+fmod(i*193.0,1300.0),80+fmod(i*107.0,800.0))+Vector2(sin(tiempo*0.65+i)*28,cos(tiempo*0.9+i)*18)
			var brillo = (0.5+0.5*sin(tiempo*1.7+i*2.0))*noche*(1-amanecer)
			draw_circle(p,5,Color(0.78,0.91,0.32,brillo*0.25))
			draw_rect(Rect2(p-Vector2.ONE,Vector2(3,3)),Color(0.92,1,0.55,brillo))
		if linterna_encendida:
			for i in range(9):
				var p = jugador.position+Vector2(sin(tiempo*0.8+i*2.7)*75,cos(tiempo*0.6+i*3.1)*65)
				draw_rect(Rect2(p,Vector2(2,2)),Color(1,0.91,0.69,0.25*(1-amanecer)))
	# Yunque permanente al lado de la posición original del herrero.
	var yunque = Vector2(373,795)
	draw_rect(Rect2(yunque+Vector2(-13,8),Vector2(27,8)),Color("#5a4330"))
	draw_rect(Rect2(yunque+Vector2(-7,-2),Vector2(15,11)),Color("#444a4b"))
	draw_rect(Rect2(yunque+Vector2(-14,-5),Vector2(25,6)),Color("#8a9699"))
	draw_colored_polygon(PackedVector2Array([yunque+Vector2(10,-5),yunque+Vector2(19,-5),yunque+Vector2(10,1)]),Color("#8a9699"))
	if actividad and is_instance_valid(guardia) and fmod(tiempo,4.8)<0.23:
		var brillo = guardia.position+Vector2(18,-10)
		draw_line(brillo-Vector2(3,0),brillo+Vector2(3,0),Color(1,0.93,0.75,0.8),1)
		draw_line(brillo-Vector2(0,3),brillo+Vector2(0,3),Color(1,0.93,0.75,0.8),1)
	# Herrería y flores: gestos pequeños, sin mover los puntos de interacción.
	if actividad:
		if is_instance_valid(pedro):
			var mano = pedro.position+Vector2(14,-10)
			var base = pedro.position+Vector2(38,5)
			var ritmo = tiempo*lerpf(5.0,2.6,noche)
			var extremo = mano+Vector2.from_angle(lerpf(-1.0,0.38,(sin(ritmo)+1.0)*0.5))*25
			draw_line(mano,extremo,Color("#b18a58"),3)
			draw_rect(Rect2(extremo-Vector2(5,3),Vector2(10,6)),Color("#c4c8c5"))
			if sin(ritmo)>0.90:
				for i in range(3):
					draw_rect(Rect2(base+Vector2(-5+i*6,-7-i*5),Vector2(2,2)),Color("#ffd37a"))
		if is_instance_valid(rosa):
			var p = rosa.position+Vector2(19,-12+sin(tiempo*3)*3)
			draw_line(p,p+Vector2(0,7),Color("#7fa95a"),2)
			draw_rect(Rect2(p-Vector2(2,2),Vector2(5,4)),Color("#e9a6b8"))
