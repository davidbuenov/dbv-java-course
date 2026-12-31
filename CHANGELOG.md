# Changelog

Cambios relevantes del curso de Java. Formato basado en [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/).

## [Sin publicar]

Preparación de la 0.1.1, la primera para Windows.

### Añadido
- Paquete para la Microsoft Store, `npm run tauri:windows:build` (REQ-25).
- Ficha de la Store, política de privacidad y diez capturas que se regeneran con `npm run capturas` (REQ-25).
- Web del curso: <https://davidbuenov.github.io/dbv-java-course/> (REQ-25).

### Cambiado
- La web y el README dan juntas las dos órdenes para instalar en Mac con Homebrew (REQ-24).
- El autor ha revisado los 30 capítulos, los apéndices y el glosario (REQ-03).

### Corregido
- Los enunciados y explicaciones de las tarjetas enseñaban los asteriscos en vez de la negrita (REQ-14).
- Un capítulo podía pedir leer antes otro posterior, si los dos enseñan el mismo concepto (REQ-20).
- En Windows, los errores de compilación no se explicaban en español ni se señalaban en su pestaña (REQ-12, RNF-01).

## [0.1.0] - 2026-12-31

Primera versión, solo para Mac con Apple Silicon. Es una versión preliminar:

- El autor ha revisado parte de los capítulos, no todos.
- El tutor con IA es opcional y aún falla a veces: en las pruebas acertó 11 de 13 casos con un modelo pequeño.
- La accesibilidad ha pasado las comprobaciones automáticas, pero nadie la ha probado con un lector de pantalla.
- No está notarizada por Apple. Antes de abrirla la primera vez: `xattr -cr "/Applications/DBV Java desde Cero.app"`.

El código fuente del Java incluido (Eclipse Temurin 25.0.5.1+2, GPL v2 con excepción Classpath) va adjunto a esta versión.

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
- Generador del cask de Homebrew para Mac, `npm run cask` (REQ-24).

### Cambiado
- El estado de revisión de cada capítulo ya no se enseña en la app; sigue en `curso/estado.json` (REQ-03).

### Corregido
- «Abrir en el editor» y «Copiar» salían lejos de su código; ahora van justo debajo de cada ejemplo (REQ-04).
- «Detener» en un reto de «romper» dejaba arrancar la segunda ejecución (REQ-11, REQ-16).
- Abrir dos códigos seguidos creaba dos editores, y un doble clic daba error si el editor aún se cargaba (REQ-09).
- Al deshacer hasta el código original quedaba guardada la versión a medias (REQ-19).

[Sin publicar]: https://github.com/davidbuenov/dbv-java-course/compare/v0.1.0...HEAD
[0.1.0]: https://github.com/davidbuenov/dbv-java-course/releases/tag/v0.1.0
