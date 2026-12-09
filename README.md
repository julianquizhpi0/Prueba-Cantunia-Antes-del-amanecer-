# Cantuña — El pacto de medianoche

Adaptación jugable de la leyenda oral quiteña de Cantuña y el atrio de San Francisco. PyWeekend XIX, ESPOL.

## Ejecutar
Importar `project.godot` en Godot 4.7.2 y ejecutar con F5. El menú inicia una partida desde el nivel 1. F6 sobre la escena de cada capítulo permite probarla por separado; `fase_prueba` permite ensayar fases del nivel 3 desde el Inspector.

## Controles
WASD o flechas: movimiento; E: interactuar/atacar; ESPACIO: diálogo y forja; 1/2/3: herramientas; 4: comer pan; F: linterna; T: escudo (nivel 3); ESC: pausa. En el final, mantener E o ESPACIO para colocar la última piedra.

## Equipo
- Julian Ricardo Quizhpi Macias (capitán) — julianquizhpi0
- Katheryn Giuliana Vargas Yepez — Katheryn-v
- Steven Paul Flores Farias — Sf229103-droid
- Johstyn Hans Figueroa Valarezo — johstynf-del

Repositorio de la prueba preliminar: https://github.com/julianquizhpi0/Cantuna-preview-level-1_2
Juego preliminar: https://julianquizhpi0.github.io/Cantuna-preview-level-1_2/ (no representa necesariamente esta versión editable).

Créditos culturales y de recursos en `LICENCIAS.md`. Desarrollo con asistencia de IA. La procedencia del sprite aportado por el equipo y los permisos del concurso deben confirmarse. El motor Godot se distribuye bajo MIT: https://godotengine.org/license/.

Esta versión contiene el proyecto fuente, no una exportación web nueva. Antes de entregar, probar ambos caminos, exportar Web con Thread Support desactivado y comprobar el funcionamiento en GitHub Pages.

## Versión V19
Al iniciar una partida, elige Fácil, Medio, Difícil o DEMON MODE. Medio conserva los valores de combate V18 excepto el equilibrio general del pan y el bloque adicional de la ruta aceptada. Las dificultades modifican daño, energía, intervalos de ataques comunes, escudo y recursos; no cambian las misiones ni el reloj. Música y efectos/ambiente se ajustan por separado en Configuración. Las preferencias se guardan en `user://preferencias.cfg`. Los bordes dorados indican herramientas excelentes (100%) y los grises herramientas normales (75%). El bloque extra de la roca de la maldición aporta hasta 8 puntos porcentuales de construcción al entregarlo, sin superar 85%. Se incluye ambientación original inspirada en Quito y sonidos nuevos de piedra. No hay ajuste de temblores de cámara.


## Versión V20
ESC abre la pausa con controles independientes de música y efectos/ambiente, y un botón de restablecimiento. Los ajustes se comparten con el menú principal y se guardan en las mismas preferencias. El menú DESENLACES muestra tres finales desbloqueables y la mayor dificultad alcanzada en cada uno. El registro se guarda en `user://desenlaces.cfg`, separado de la partida; iniciar una nueva no lo borra. La derrota se registra al completar la escena final de Lucifer, no al perder una fase normal. En Web, el registro depende del almacenamiento local del navegador. No se modifican las mecánicas ni las dificultades de V19.
