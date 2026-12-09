extends Node

# Conserva los datos de la partida entre escenas. Las preferencias y los desenlaces se guardan aparte.
var herramientas: Array = []
var calidades: Dictionary = {}
var materiales: Dictionary = {"madera": 0, "piedra": 0, "cuerda": 0}
var herramienta_equipada: String = "ninguna"
var vida: int = 100
var energia: int = 100
var experiencia: int = 0
var piedras_colocadas: int = 0
var construccion: int = 0
var comida: int = 0
var cofres_abiertos: Dictionary = {}
var mochila_obtenida: bool = false
var hora_ficticia: int = 18 * 60

# Datos compartidos con el nivel 2 y el futuro nivel 3.
var pacto_aceptado: bool = false
var sospecha: float = 0.0
var piedra_escondida: bool = false
var diablillos_alimentados: int = 0
var conversacion_escuchada: bool = false
var nivel2_completado: bool = false
var camino_nivel2: String = ""
var plagas_ahuyentadas: int = 0
var piedras_recuperadas: int = 0
var proteccion_pueblo: float = 100.0

var tiempo_partida: float = 0.0
var enemigos_derrotados: int = 0
var bloqueos: int = 0
var bloqueos_perfectos: int = 0
var reintentos: int = 0

func reiniciar():
	tiempo_partida = 0.0
	enemigos_derrotados = 0
	bloqueos = 0
	bloqueos_perfectos = 0
	reintentos = 0
	herramientas = []
	calidades = {}
	materiales = {"madera": 0, "piedra": 0, "cuerda": 0}
	herramienta_equipada = "ninguna"
	vida = 100
	energia = 100
	experiencia = 0
	piedras_colocadas = 0
	construccion = 0
	comida = 0
	cofres_abiertos.clear()
	mochila_obtenida = false
	hora_ficticia = 18 * 60
	pacto_aceptado = false
	sospecha = 0.0
	piedra_escondida = false
	diablillos_alimentados = 0
	conversacion_escuchada = false
	nivel2_completado = false
	camino_nivel2 = ""
	plagas_ahuyentadas = 0
	piedras_recuperadas = 0
	proteccion_pueblo = 100.0


# Ajustes de partida, independientes de los tres capítulos.
const NOMBRES_DIFICULTAD = ["FÁCIL", "MEDIO", "DIFÍCIL", "DEMON MODE"]
var dificultad: int = 1
var volumen_musica: float = 1.0
var volumen_efectos: float = 1.0

# El registro pertenece al jugador, no a la partida actual.
const ARCHIVO_DESENLACES = "user://desenlaces.cfg"
const DESENLACES = ["ingenio", "voluntad", "derrota"]
var desenlaces: Dictionary = {}

func _ready() -> void:
	var cfg = ConfigFile.new()
	if cfg.load("user://preferencias.cfg") == OK:
		dificultad = clampi(int(cfg.get_value("juego", "dificultad", 1)), 0, 3)
		volumen_musica = clampf(float(cfg.get_value("audio", "musica", 1.0)), 0.0, 1.0)
		volumen_efectos = clampf(float(cfg.get_value("audio", "efectos", 1.0)), 0.0, 1.0)
	aplicar_audio()
	cargar_desenlaces()

func guardar_preferencias() -> void:
	var cfg = ConfigFile.new()
	cfg.set_value("juego", "dificultad", dificultad)
	cfg.set_value("audio", "musica", volumen_musica)
	cfg.set_value("audio", "efectos", volumen_efectos)
	cfg.save("user://preferencias.cfg")

func aplicar_audio() -> void:
	for datos in [["Musica", volumen_musica], ["Efectos", volumen_efectos]]:
		var indice = AudioServer.get_bus_index(datos[0])
		if indice >= 0:
			AudioServer.set_bus_mute(indice, float(datos[1]) <= 0.0)
			AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(0.001, float(datos[1]))))

func nombre_dificultad() -> String:
	return NOMBRES_DIFICULTAD[dificultad]

func factor_danio() -> float:
	return [0.75, 1.0, 1.18, 1.35][dificultad]

func costo_energia(base: float) -> int:
	return maxi(1, roundi(base * [0.8, 1.0, 1.15, 1.25][dificultad]))

func factor_ataques() -> float:
	return [0.85, 1.0, 1.12, 1.24][dificultad]

func duracion_escudo() -> float:
	return [3.1, 2.8, 2.6, 2.4][dificultad]

func ventana_perfecta() -> float:
	return [0.55, 0.40, 0.32, 0.25][dificultad]

# Alterna recompensas por objeto, sin cambiar las texturas ni los premios especiales.
func panes_cofre(nombre: String) -> int:
	return 2 if nombre == "Cofre2" or dificultad == 0 else 1

func panes_suelo(base: int) -> int:
	return maxi(1, base + (1 if dificultad == 0 else (-1 if dificultad == 3 else 0)))

func calidad_color(calidad: int) -> Color:
	return Color("#efc66c") if calidad >= 100 else Color("#a4aaa8")

func calidad_texto(calidad: int) -> String:
	return "EXCELENTE" if calidad >= 100 else "NORMAL"


# -1 indica que todavía no se ha descubierto el desenlace.
func cargar_desenlaces() -> void:
	desenlaces.clear()
	var cfg = ConfigFile.new()
	if cfg.load(ARCHIVO_DESENLACES) != OK:
		return
	for id in DESENLACES:
		var valor = clampi(int(cfg.get_value("finales", id, -1)), -1, 3)
		if valor >= 0:
			desenlaces[id] = valor

func registrar_desenlace(id: String) -> void:
	if not DESENLACES.has(id):
		return
	var anterior = int(desenlaces.get(id, -1))
	desenlaces[id] = maxi(anterior, dificultad)
	var cfg = ConfigFile.new()
	for clave in DESENLACES:
		cfg.set_value("finales", clave, int(desenlaces.get(clave, -1)))
	var error = cfg.save(ARCHIVO_DESENLACES)
	if error != OK:
		push_warning("No se pudo guardar el registro de desenlaces: " + str(error))

func dificultad_desenlace(id: String) -> int:
	return int(desenlaces.get(id, -1))
