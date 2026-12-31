# 🧠 Memory & Context

> **Frontera de uso (Memory vs. Tasks):**
> - `task.md` → progreso **operativo**: checklist de tareas, Snapshot de Contexto (el paso exacto siguiente), y estado de la sesión.
> - `memory.md` → contexto **cualitativo y temático**: conocimiento persistente, decisiones técnicas profundas, lecciones, y el área del producto en foco (no el paso específico).
> Si hay info que sirva para los dos, prioriza: datos con fecha/paso exacto → `task.md`; razonamiento/por-qué/lecciones → `memory.md`.
>
> *Instrucción para la IA: Consulta este archivo al inicio de cada sesión para recuperar el hilo técnico. Actualiza las secciones correspondientes cuando el workflow lo indique (triggers en `/dbv-plan`, `/dbv-build`, `/dbv-test` y gate en `/dbv-ship`).*

## 🎯 Contexto Activo
- **Estado actual del desarrollo:** app y contenido completos en borrador (0 a 29, apéndices y glosario), en la rama principal.
- **Foco inmediato:** revisión del autor capítulo a capítulo (REQ-03) y CI en los tres sistemas.

## 🏗️ Log de Decisiones Técnicas (ADR Ligero)
*Registro de por qué se tomaron ciertas rutas (ej. cambios en librerías, arquitectura o patrones). Formato: `- **AAAA-MM-DD - Título:** decisión y motivo.`*

- **2026-12-30 - Especificación validada por el autor:** decisiones D1 a D5 en `docs/SPECIFICATIONS.md` §7.
- **2026-12-30 - Documentar antes de copiar código:** la carpeta empieza con especificación y conocimiento. El alcance y el temario condicionan qué parte de Rust se copia.
- **2026-12-30 - Incluir Java en la app:** un Java reducido con `jlink` ocupa 46 MB (27 MB comprimido) y compila y ejecuta sin instalar nada. Probado en Mac fuera de la app; falta P1.
- **2026-12-30 - Adaptar el código de Rust sin crear un motor común:** ver `docs/ARCHITECTURE.md`.
- **2026-12-30 - Personajes:** siguen el profesor y su hijo del curso de Rust, con la misma personalidad y expertos en Java (decisión del autor; sustituye a la pareja nueva).
- **2026-12-30 - Capítulo piloto, el 10 (referencias y memoria):** reúne ejecutor, diagramas y retos nuevos.
- **2026-12-31 - D6, D7, D9 y D10:** nombre, personajes, sin Mac Intel y redacción continua. En `docs/SPECIFICATIONS.md` §7.
- **2026-12-31 - Un programa es un solo texto:** varios ficheros separados por `// Nombre.java`. Así el progreso, el tutor y la IA siguen manejando un texto.
- **2026-12-31 - Hilo de ejemplos «El almacén de Lola»:** préstamo de material de apoyo (sillas, muletas) desde el capítulo 7 hasta el proyecto final. Sustituye al hospital y al festival de la asignatura.
- **2026-12-31 - Conceptos declarados por capítulo:** `ensena`, `necesita` y `adelanta` en `#capitulo`; `scripts/curso/conceptos.mjs` los detecta en el código y falla si algo se usa antes de explicarse (REQ-02).
- **2026-12-31 - Los bancos de interfaz ejecutan Java de verdad:** simular la respuesta de Rust escondió un fallo grave (ver Lecciones).

- **2026-12-31 - Publicación:** repositorio público; Mac por `.dmg` y Homebrew, sin notarizar y sin quitar la cuarentena por el usuario; Windows, por la Microsoft Store desde un PC. Pasos en `docs/PUBLICACION.md`.
- **2026-12-31 - Capítulos revisados:** el autor ha dado por revisados los 32 (capítulos, apéndices y glosario); entran todos en la publicación.
- **2026-12-31 - Ficha de la Store solo en español:** la app no está en inglés. Solo van en inglés las notas para la certificación, que lee Microsoft.

## ⚠️ Lecciones Aprendidas / Errores Evitados
*Notas sobre bugs específicos, configuraciones que fallaron o refactors intentados para no repetirlos.*

- **`jlink` y Tauri:** `jlink` deja `legal/` en solo lectura y la segunda compilación de Tauri falla con «Permission denied». Hay que dar permiso de escritura tras crear el Java reducido.
- **Firma de Java en Mac:** los binarios de Temurin ya vienen firmados por Eclipse con los permisos de la JVM. No volver a firmarlos.
- **Repositorio SHA-256:** el de GitHub usa SHA-256, que está en vista previa. `actions/checkout` necesita la v6.0.3 o posterior.
- **Leer las guías que cita cada fase:** en la Fase 0 se construyeron varios pasos seguidos y no se abrió `docs/ACCESSIBILITY.md` al probar la interfaz. Al hacerlo apareció un fallo de foco real. Paso a paso: construir, probar con su guía y anotar.
- **Simular el otro lado esconde desacuerdos:** Rust mandaba `phase: "compile"` y la ventana esperaba `"build"`; las pruebas de ambos pasaban y los errores de compilación no se habrían explicado nunca. El JSON acordado vive en `tests/contrato/`.
- **Texto oculto con `position: absolute`:** sin un padre con posición, enfocar algo suyo desplaza la ventana entera. Cada bloque de teoría lleva `position: relative`.
- **Enlaces en la teoría:** sin interceptarlos, la ventana de la app navega a la web y el curso desaparece.
- **Edge sin ventana en Mac:** con `--disable-gpu` no hay WebGL (personajes) y sin emular el foco no se cumple `:focus`.
- **Líneas en retos `fias` con varios ficheros:** `lineas` cuenta sobre el texto unido, con una línea más por cada `// Fichero.java`.
- **`xvfb-run` y `TMPDIR` con espacios:** el CI de la Fase 0 falló al abrir la pantalla en Linux. Causa probable, sin confirmar; `app.yml` pone `TMPDIR` después de `xvfb-run`.
- **Esperas fijas en los bancos:** con el equipo cargado fallaban sin que la app tuviera nada malo. Al arrancar y al abrir un capítulo se espera a la condición con `hasta`, y si no llega se lanza un error. En el CI, más lento, fallaron otros cuatro por lo mismo: las esperas que quedan van multiplicadas por `MARGEN` (`harness.mjs`).
- **Edge en el CI de Linux:** la imagen de GitHub trae `msedge-sandbox` sin sus permisos y Edge se cierra al abrir. `curso.yml` los corrige (`root`, `4755`); no hace falta quitar el aislamiento.
- **Rutas con enlaces simbólicos en Mac:** si la app se abre desde una (por ejemplo `/var/…`), no encuentra su Java y la autoprueba dice «no hay Java». Causa probable: Tauri no da ahí la carpeta de recursos. Desde `/Volumes` y `/Applications` funciona.
- **`practica.abrir` va en cola:** crear el editor es asíncrono; sin cola, dos clics seguidos creaban dos.
- **Un botón que existe pero no se ve no existe:** «Abrir en el editor» salía al final del tramo de teoría, lejos del código. Las pruebas lo pulsaban y pasaban; lo vio el autor al usar la app. Cada `#codigo` corta ahora la página y `curso.e2e.mjs` mide la distancia.
- **Finales de línea en Windows:** Java escribe `\r\n` y en JavaScript `.` y `$` no pasan por `\r`: no se reconocía ningún error de `javac`. El CI de Windows no lo vio porque solo pasa las pruebas de Rust y la autoprueba. Lo que lea la salida de Java separa con `/\r?\n/`.
- **Vitest y la letra de unidad en Windows:** si la carpeta de trabajo es `d:\` en minúscula, fallan todas las pruebas con «failed to find the runner». Con `D:\` pasan.
- **Heredadas del curso de Rust:** en `docs/conocimiento/01-curso-de-rust.md` (raíz), sección «Lecciones que se heredan».

## 🚫 Rejection Memory (Caminos Descartados)
*Enfoques probados o evaluados y descartados (una arquitectura que no superó el Architect Review, un arreglo o un refactor que hubo que revertir). La IA la lee antes de proponer un enfoque en `/dbv-plan`, `/dbv-test`, `/dbv-code-simplify` y `/dbv-maintain` para no repetirlos. Es evidencia, no una orden: si el contexto cambia, se reabre explicándolo. El número es el máximo + 1 y nunca se reutiliza; una entrada que deja de aplicar se tacha y se anota por qué. Formato: `- **REJECTED-NN** (AAAA-MM-DD) · Ámbito: <dónde aplica> — Intento: <qué se probó> → Motivo: <evidencia del fallo> → En su lugar: <alternativa>`.*

- **REJECTED-01** (2026-12-31) · Ámbito: Java incluido en la app — Intento: generar el archivo CDS con `jlink --generate-cds-archive` → Motivo: ahorra unas centésimas de segundo y añade 28 MB en disco (7,5 MB comprimidos), medido en Mac → En su lugar: Java reducido sin CDS.

- **REJECTED-02** (2026-12-31) · Ámbito: instrucciones del tutor — Intento: insistir («ALWAYS copy the original English message…») para que cite el error → Motivo: con `qwen3:8b` el caso siguió fallando y el total fue 9 de 13, frente a 11 (una pasada, dentro del azar) → En su lugar: medir con `--repeticiones 3` o más y con un modelo mayor antes de retocar.

## 🗺️ Mapa de Relaciones
*Breve descripción de cómo interactúan los módulos actuales para ayudar a la IA a navegar el código.*

- `capitulo.typ` → `construir.mjs` → `src/curso/<idioma>/<id>/` (SVG y `manifest.json`) → `visor.js` pinta la teoría y pide cada tarjeta a `retos.js` (`clasificar.js`, `fias.js`).
- `retos.js` abre el código en `practica.js` → `pestanas.js` y `proyecto.js` (un estado de CodeMirror por fichero) → `ejecutores.js` → `runner.rs`.
- La respuesta vuelve a `practica.js`, que la explica con `practica/errores.js` y `lenguaje/errores.js` y avisa a `progreso.js` y a `personajes.js`.
- `tutor.js` da instrucciones y contexto a `src/ai/`; `mcpBridge.js` atiende las herramientas que pide un agente por `mcp.rs`.
- `verificar.mjs` y los bancos usan `scripts/curso/java.mjs`, con las mismas opciones de Java que `runner.rs`.

---

## 🧹 Política de Mantenimiento

*Aplicar en cada `/dbv-ship` de tipo Major, o cuando este fichero supere las 200 líneas activas **o ~16 KB** (Hot/Warm/Cold, ver `<context_management>` de `MASTER_PROMPT.md`):*

- **Consolida** decisiones relacionadas en una sola entrada.
- **Archiva** los ADRs antiguos y las lecciones ya internalizadas en el código: muévelos a `memory.archive.md` (créalo si no existe) y deja en este fichero una línea por ADR: `- (AAAA-MM-DD) <título>: decisión → motivo clave (detalle en memory.archive.md)`.
- **Elimina** entradas que describan decisiones revertidas o ya obsoletas.
- **Objetivo:** mantener `memory.md` por debajo de ~200 líneas y ~16 KB activos para que la IA pueda leerlo íntegramente en cada sesión sin pérdida de atención.
