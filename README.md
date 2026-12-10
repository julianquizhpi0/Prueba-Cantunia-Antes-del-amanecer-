# Cantuña — El pacto de medianoche

Adaptación jugable de la leyenda oral quiteña de Cantuña y el atrio de San Francisco. PyWeekend XIX, ESPOL.

## Ejecutar
Importar `project.godot` en Godot 4.7.2 y ejecutar con F5. El menú inicia una partida desde el nivel 1. F6 sobre la escena de cada capítulo permite probarla por separado; `fase_prueba` permite ensayar fases del nivel 3 desde el Inspector.

## Controles
WASD o flechas: movimiento; SHIFT: dash; E: interactuar/atacar; ESPACIO: diálogo y forja; 1/2/3: herramientas; 4: comer pan; F: linterna; T: escudo (nivel 3); ESC: pausa. En el final, mantener E o ESPACIO para colocar la última piedra.

## Equipo
- Julian Ricardo Quizhpi Macias (capitán) — julianquizhpi0
- Katheryn Giuliana Vargas Yepez — Katheryn-v
- Steven Paul Flores Farias — Sf229103-droid
- Johstyn Hans Figueroa Valarezo — johstynf-del

Repositorio de la prueba preliminar: https://github.com/julianquizhpi0/Cantuna-preview-level-1_2
Juego preliminar: https://julianquizhpi0.github.io/Cantuna-preview-level-1_2/ (no representa necesariamente esta versión editable).

Créditos culturales y de recursos en `LICENCIAS.md`. Desarrollo con asistencia de IA. La procedencia del sprite aportado por el equipo y los permisos del concurso deben confirmarse. El motor Godot se distribuye bajo MIT: https://godotengine.org/license/.

Esta versión contiene el proyecto fuente, no una exportación web nueva. Antes de entregar, probar ambos caminos, exportar Web con Thread Support desactivado y comprobar el funcionamiento en GitHub Pages.

## Versión V25 — configuración actual
- Movimiento base: 240 px/s en los tres niveles. Dash con SHIFT: 118 px, 0,18 s, recarga 1,15 s y coste base de 3. Se conserva la carga lenta de la última piedra.
- Nivel 1: mismas misiones y fabricación de 3/3/4 golpes; guía de mochila y rutas compactas.
- Nivel 2: reloj de 210 s, Lucifer a las 22:35, obra automática 0,175 por trabajador, bloque extra +12 puntos. Rechazo: 8 enemigos, 3 bloques (caen en las derrotas 2, 4 y 7), intervalo base de aparición 4 s. Ambas rutas terminan al 85% con sus objetivos completos.
- Nivel 3: preparación, 8 servidores en dos oleadas (incluidos los dos magos), duelo directo contra Lucifer y amanecer. Se elimina por completo la fase de cristales, sus refuerzos y sus objetivos. El duelo conserva 160 de vida, 100 s y la ruptura de escudo al 50%. Daño de espada contra Lucifer: 7,75 + 3 × calidad/100 (15 golpes con calidad 100%, 16 con calidad 75%). Empieza a las 03:30 y termina como máximo a las 06:00. `fase_prueba` permite elegir Preparación (0), Oleadas (1), Duelo final (2). Experiencia: preparación 15%, oleadas 40%, duelo 45%.
- Julian (nodo interno Bodyguard) defiende una zona ampliada junto a la iglesia y regresa a su nuevo puesto (920, 225). Se detiene al acercarse Cantuña. No ataca aliados, magos ni Lucifer. Se conservan las cuatro dificultades, el menú de pausa, el audio independiente, la calidad de herramientas y los tres desenlaces con registro persistente.
- Se mantienen las opciones de reintentar fase o duelo del nivel 3 y avanzar al nivel 3 desde la victoria del nivel 2. Los 15 minutos son un objetivo de playtesting, no una duración garantizada.
