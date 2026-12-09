extends Node2D

# Adornos inspirados en tejidos y cerámica andina. No tienen colisión.
func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 0

func _draw() -> void:
	# Tejido colgado al frente del puesto, sin cubrir las flores.
	var p = Vector2(192, 765)
	draw_rect(Rect2(p,Vector2(28,16)),Color("#663c30"))
	draw_rect(Rect2(p+Vector2(2,2),Vector2(24,12)),Color("#a7513d"))
	for i in range(3):
		var c = p+Vector2(6+i*8,7)
		draw_colored_polygon(PackedVector2Array([c+Vector2(0,-4),c+Vector2(4,0),c+Vector2(0,4),c+Vector2(-4,0)]),Color("#e6ba73"))
		draw_rect(Rect2(c-Vector2.ONE,Vector2(2,2)),Color("#486b65"))
	for i in range(7):
		draw_rect(Rect2(p+Vector2(2+i*4,16),Vector2(2,3)),Color("#dbc392"))
	# Vasijas pequeñas en los extremos del puesto y junto al edificio.
	for centro in [Vector2(132,758),Vector2(285,760),Vector2(1262,235)]:
		draw_rect(Rect2(centro+Vector2(-8,7),Vector2(16,4)),Color(0.13,0.12,0.10,0.45))
		draw_rect(Rect2(centro+Vector2(-7,-3),Vector2(14,12)),Color("#68402e"))
		draw_rect(Rect2(centro+Vector2(-5,-8),Vector2(10,16)),Color("#b97449"))
		draw_rect(Rect2(centro+Vector2(-6,-9),Vector2(12,4)),Color("#654231"))
		draw_rect(Rect2(centro+Vector2(-5,1),Vector2(10,2)),Color("#e2b07a"))
		draw_rect(Rect2(centro+Vector2(-2,-7),Vector2(4,2)),Color("#342b24"))
