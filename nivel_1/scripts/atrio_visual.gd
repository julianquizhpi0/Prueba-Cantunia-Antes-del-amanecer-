extends RefCounted

const BLOQUE = preload("res://nivel_1/assets/objetos/bloque.png")

# Doce posiciones dentro del atrio. Se reutilizan al cambiar el progreso.
static func actualizar(mapa: Node2D, cantidad: int) -> void:
	var atrio = mapa.get_node_or_null("Atrio") as Node2D
	if atrio == null:
		return
	var grupo = atrio.get_node_or_null("PiedrasDeObra") as Node2D
	if grupo == null:
		for nombre in ["BloqueColocado", "BloqueColocado2", "BloqueColocado3"]:
			var original = mapa.get_node_or_null(nombre) as CanvasItem
			if original != null:
				original.hide()
		grupo = Node2D.new()
		grupo.name = "PiedrasDeObra"
		atrio.add_child(grupo)
		for i in range(12):
			var piedra = Sprite2D.new()
			piedra.texture = BLOQUE
			piedra.scale = Vector2.ONE * 1.18
			piedra.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			piedra.position = Vector2(-42 + (i % 4) * 28, -24 + floori(i / 4.0) * 24)
			grupo.add_child(piedra)
	for i in range(grupo.get_child_count()):
		var piedra = grupo.get_child(i) as Sprite2D
		if piedra != null:
			piedra.visible = i < clampi(cantidad, 0, 12)
