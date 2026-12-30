# 🧠 Memory & Context

> **Frontera de uso (Memory vs. Tasks):**
> - `task.md` → progreso **operativo**: checklist de tareas, Snapshot de Contexto (el paso exacto siguiente), y estado de la sesión.
> - `memory.md` → contexto **cualitativo y temático**: conocimiento persistente, decisiones técnicas profundas, lecciones, y el área del producto en foco (no el paso específico).
> Si hay info que sirva para los dos, prioriza: datos con fecha/paso exacto → `task.md`; razonamiento/por-qué/lecciones → `memory.md`.
>
> *Instrucción para la IA: Consulta este archivo al inicio de cada sesión para recuperar el hilo técnico. Actualiza las secciones correspondientes cuando el workflow lo indique (triggers en `/dbv-plan`, `/dbv-build`, `/dbv-test` y gate en `/dbv-ship`).*

## 🎯 Contexto Activo
- **Estado actual del desarrollo:** Solo documentación: metodología, especificación validada y conocimiento de partida. No hay app ni capítulos.
- **Fase 0:** resultados en `docs/conocimiento/04-resultados-fase-0.md` (raíz).
- **Foco inmediato:** Pruebas previas P1 (Java incluido en la app) y P2 (editor con varios ficheros).

## 🏗️ Log de Decisiones Técnicas (ADR Ligero)
*Registro de por qué se tomaron ciertas rutas (ej. cambios en librerías, arquitectura o patrones). Formato: `- **AAAA-MM-DD - Título:** decisión y motivo.`*

- **2026-12-30 - Especificación validada por el autor:** decisiones D1 a D5 en `docs/SPECIFICATIONS.md` §7.
- **2026-12-30 - Documentar antes de copiar código:** la carpeta empieza con especificación y conocimiento. El alcance y el temario condicionan qué parte de Rust se copia.
- **2026-12-30 - Incluir Java en la app:** un Java reducido con `jlink` ocupa 46 MB (27 MB comprimido) y compila y ejecuta sin instalar nada. Probado en Mac fuera de la app; falta P1.
- **2026-12-30 - Adaptar el código de Rust sin crear un motor común:** ver `docs/ARCHITECTURE.md`.
- **2026-12-30 - Personajes:** siguen el profesor y su hijo del curso de Rust, con la misma personalidad y expertos en Java (decisión del autor; sustituye a la pareja nueva).
- **2026-12-30 - Capítulo piloto, el 10 (referencias y memoria):** reúne ejecutor, diagramas y retos nuevos.

## ⚠️ Lecciones Aprendidas / Errores Evitados
*Notas sobre bugs específicos, configuraciones que fallaron o refactors intentados para no repetirlos.*

- **`jlink` y Tauri:** `jlink` deja `legal/` en solo lectura y la segunda compilación de Tauri falla con «Permission denied». Hay que dar permiso de escritura tras crear el Java reducido.
- **Firma de Java en Mac:** los binarios de Temurin ya vienen firmados por Eclipse con los permisos de la JVM. No volver a firmarlos.
- **Repositorio SHA-256:** el de GitHub usa SHA-256, que está en vista previa. `actions/checkout` necesita la v6.0.3 o posterior.
- **Leer las guías que cita cada fase:** en la Fase 0 se construyeron varios pasos seguidos y no se abrió `docs/ACCESSIBILITY.md` al probar la interfaz. Al hacerlo apareció un fallo de foco real. Paso a paso: construir, probar con su guía y anotar.
- **Heredadas del curso de Rust:** en `docs/conocimiento/01-curso-de-rust.md` (raíz), sección «Lecciones que se heredan».

## 🚫 Rejection Memory (Caminos Descartados)
*Enfoques probados o evaluados y descartados (una arquitectura que no superó el Architect Review, un arreglo o un refactor que hubo que revertir). La IA la lee antes de proponer un enfoque en `/dbv-plan`, `/dbv-test`, `/dbv-code-simplify` y `/dbv-maintain` para no repetirlos. Es evidencia, no una orden: si el contexto cambia, se reabre explicándolo. El número es el máximo + 1 y nunca se reutiliza; una entrada que deja de aplicar se tacha y se anota por qué. Formato: `- **REJECTED-NN** (AAAA-MM-DD) · Ámbito: <dónde aplica> — Intento: <qué se probó> → Motivo: <evidencia del fallo> → En su lugar: <alternativa>`.*

- **REJECTED-01** (2026-12-31) · Ámbito: Java incluido en la app — Intento: generar el archivo CDS con `jlink --generate-cds-archive` → Motivo: ahorra unas centésimas de segundo y añade 28 MB en disco (7,5 MB comprimidos), medido en Mac → En su lugar: Java reducido sin CDS.

## 🗺️ Mapa de Relaciones
*Breve descripción de cómo interactúan los módulos actuales para ayudar a la IA a navegar el código.*

- [Aún no hay código]

---

## 🧹 Política de Mantenimiento

*Aplicar en cada `/dbv-ship` de tipo Major, o cuando este fichero supere las 200 líneas activas **o ~16 KB** (Hot/Warm/Cold, ver `<context_management>` de `MASTER_PROMPT.md`):*

- **Consolida** decisiones relacionadas en una sola entrada.
- **Archiva** los ADRs antiguos y las lecciones ya internalizadas en el código: muévelos a `memory.archive.md` (créalo si no existe) y deja en este fichero una línea por ADR: `- (AAAA-MM-DD) <título>: decisión → motivo clave (detalle en memory.archive.md)`.
- **Elimina** entradas que describan decisiones revertidas o ya obsoletas.
- **Objetivo:** mantener `memory.md` por debajo de ~200 líneas y ~16 KB activos para que la IA pueda leerlo íntegramente en cada sesión sin pérdida de atención.
