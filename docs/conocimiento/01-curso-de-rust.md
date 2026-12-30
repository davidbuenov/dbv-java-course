# Qué aprovechamos del curso de Rust

Análisis de `dbv-rust-course` (versión 0.1.2) hecho el 2026-12-30 leyendo el código y la documentación. No se ha compilado ni ejecutado la app para este análisis.

## Qué es

Una app de escritorio (Tauri v2) con 28 capítulos y 199 retos y ejercicios que `npm run verificar` contrasta con el compilador. La teoría se escribe en Typst y se convierte en bloques SVG con alternativa textual; entre bloques van retos, editor de código y diagramas. Incluye tutor de IA opcional, servidor MCP, progreso local, personajes en 3D y versiones en español e inglés.

## Qué se reutiliza y qué cambia

| Parte | En Java | Dónde está en Rust |
| --- | --- | --- |
| Visor, índice, progreso, paneles y temas | Igual | `src/visor`, `src/progreso`, `src/ui`, `src/theme` |
| Tutor, conexión de IA y revisión de cambios | Igual. Cambian las instrucciones del tutor | `src/ai`, `src-tauri/src/ai` |
| Accesibilidad, menús, publicación | Igual | `scripts/e2e`, `src-tauri`, `packaging` |
| Construcción del contenido | Casi igual | `scripts/curso/construir.mjs`, `curso/comun/bloques.typ` |
| Diagramas de memoria paso a paso | Se amplía: dirección de memoria en cada objeto | `#diagrama-memoria` |
| Ejecutor de código | **Se reescribe**: `javac` y `java` | `src-tauri/src/runner.rs` |
| Errores del compilador explicados | **Se reescribe** | `src/practica/errores.js`, `guiaRust.js` |
| Verificador de ejercicios | **Se reescribe** la llamada al compilador | `scripts/curso/verificar.mjs` |
| Editor | Cambia el lenguaje. **Nuevo:** varios ficheros por ejercicio | `src/practica`, `scripts/editor` |
| Textos de interfaz que nombran Rust | Se revisan (54 menciones en `src/i18n.js`) | `src/i18n.js` |
| Bloque «Vengo de…» | **Se retira**: el alumnado no viene de otro lenguaje | `src/comparaciones` |
| Personajes | Los mismos, profesor e hijo, con su personalidad y expertos en Java. Cambian los nombres y las frases | `src/personajes`, `docs/PERSONAJES.md` |
| Los 28 capítulos | **No se reutilizan**, salvo la estructura del 5, «Revisar código escrito por una IA» | `curso/es/capitulos` |

Lo específico de Rust está concentrado en el ejecutor, la carpeta `practica`, el verificador y los textos. La mayor parte de la app es independiente del lenguaje que se enseña.

## Las tres diferencias que cambian el diseño

1. **El alumnado empieza.** El curso de Rust no explica para qué sirve un `if`. Este sí: hace falta un bloque completo de programación desde cero, más pasos intermedios y ejercicios más pequeños.
2. **El diseño va antes que el código.** Aquí hay retos que no se resuelven con el compilador, como decidir qué es una clase. Se necesitan tipos de reto nuevos (ver [método](03-metodo-y-retos-ia.md)).
3. **El autor es el experto.** En Rust la garantía era el compilador, porque David estaba aprendiendo. En Java puede juzgar cada explicación, así que su revisión pasa a ser el control de calidad principal.

## Ejecutar Java sin instalar nada

El curso de Rust usa el Rust Playground cuando no hay compilador instalado. Para Java no tenemos confirmado un servicio equivalente. La alternativa es incluir un Java reducido dentro de la app.

Prueba hecha el 2026-12-30 en un Mac, con Temurin 27.0.1.1 y `jlink`:

| Opción | En disco | Comprimido |
| --- | --- | --- |
| JDK completo | 296 MB | no medido |
| Solo `java.base` y `jdk.compiler` | 46 MB | 27 MB |
| Lo anterior más los módulos de depuración | 48 MB | 28 MB |

El Java reducido compiló y ejecutó un programa sencillo. Con eso el alumno instala la app y programa sin conexión.

**Falta comprobar:** Windows y Linux, la app empaquetada (MSIX y firma de macOS), la licencia de redistribución y las clases que queden fuera de `java.base`.

Los módulos de depuración abren una posibilidad para más adelante: dibujar la memoria a partir del programa real del alumno, no de un diagrama preparado.

## Lecciones que se heredan

- Escribir y revisar **capítulo a capítulo**. En Rust se redactaron muchos borradores antes de revisar y la revisión se acumuló.
- Un capítulo empieza en `borrador` y solo se publica cuando el autor lo aprueba.
- Una app abierta desde el Finder recibe un `PATH` mínimo: hay que buscar Java en rutas absolutas.
- El código del alumno se ejecuta con los permisos del usuario, sin aislamiento. Solo se ejecuta al pulsar el botón, con límite de tiempo y de salida, y nunca a petición de la IA.
- Los menús de macOS van en la barra del sistema desde el primer ciclo.
- El tutor tiende a dar la solución demasiado pronto. En las evals con `qwen3:8b` acertó 5 de 11. Con principiantes importa más: hay que probarlo antes de ofrecerlo.
- Los mensajes de `javac` salen en inglés. Conviene enseñar a leerlos y añadir una explicación en español.

## Qué no se copia

- `target` (15 GB), `node_modules` y `.git`.
- `.env` y cualquier clave.
- `reflexiones.md` y `Revisiondavid.md`: son notas personales del autor.
- Los ficheros de IA compartidos no se modifican aquí. Se sincronizan desde `dbv-tauri-starter`.
