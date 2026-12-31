# Changelog

Cambios relevantes del curso de Java. Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Sin publicar]

### Añadido
- Curso completo en borrador: capítulos 0 a 29, apéndices y glosario de 85 términos. En revisión por el autor (REQ-01, REQ-03).
- App de escritorio con Java 25 incluido, editor de varios ficheros, entrada por teclado y ficheros (REQ-08 a REQ-11).
- Retos nuevos: «¿Te fías de la IA?», romper, modelar y repartir (REQ-14 a REQ-16).
- Errores de Java explicados en español, con enlace al capítulo (REQ-12).
- Verificación con Java de todos los ejemplos, ejercicios y retos, y del orden en que se explican los conceptos (REQ-02, REQ-13).
- Tutor que da pistas, no diseña por el alumno y no adelanta materia, con sus evaluaciones (REQ-18).
- Bancos de interfaz que ejecutan Java de verdad y recorren todos los capítulos, con axe (RNF-03).
- CI: comprobación del curso y empaquetado en Windows, macOS y Linux.
- Fase 0, en Mac: prototipo desechable con Java 25 incluido y editor de varios ficheros, y sus resultados (REQ-08, REQ-09).
- Especificación validada de la primera versión, propuesta de arquitectura y conocimiento de partida.
- Metodología dbv-specs-ops 3.5.0 con las comprobaciones del nivel Recomendado.
- Generador del cask de Homebrew para Mac, `npm run cask` (REQ-24). Falta publicarlo.

### Cambiado
- El estado de revisión de cada capítulo ya no se enseña en la app; sigue en `curso/estado.json` (REQ-03).

### Corregido
- «Abrir en el editor» y «Copiar» salían lejos de su código; ahora van justo debajo de cada ejemplo (REQ-04).
- «Detener» en un reto de «romper» dejaba arrancar la segunda ejecución (REQ-11, REQ-16).
- Abrir dos códigos seguidos creaba dos editores, y un doble clic daba error si el editor aún se cargaba (REQ-09).
- Al deshacer hasta el código original quedaba guardada la versión a medias (REQ-19).
