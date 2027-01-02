# 📋 Especificaciones: curso de Java

> **Fase:** `/dbv-spec` (Especificación)
> **Estado:** Validado por el autor el 2026-12-30
> **Última Revisión:** 2026-12-31

Conocimiento de partida en `docs/conocimiento/` (raíz del proyecto). Lo marcado como «Supuesto» lo propuso la IA y quedó aceptado al validar este documento.

---

## 🎯 1. Contexto y Objetivos

- **Problema:** quien empieza a programar en la universidad puede pedir a una IA código que no sabe diseñar, comprobar ni explicar. Aprende la sintaxis, pero no a decidir.
- **Objetivo (éxito de la v1):** alguien que nunca ha programado instala la app, completa los capítulos de la v1 escribiendo y ejecutando Java desde ella y, ante un código de la IA que parece correcto, encuentra el fallo, escribe la prueba que lo demuestra y explica el arreglo.

## 👥 2. Usuarios y Escenarios

- **Perfil principal:** estudiante de primer curso de ingeniería, sin experiencia previa. Primer grupo: Programación Orientada a Objetos de Ingeniería de la Salud (UMA).
- **También:** cualquiera que quiera aprender Java desde cero.
- **Escenarios:**
  - *A:* no tiene Java instalado; abre la app, escribe su primer programa y lo ejecuta sin conexión.
  - *B:* ya sabe programar y empieza en «Pensar en objetos».
  - *C:* no entiende por qué al cambiar un objeto cambia «el otro»; avanza paso a paso por el diagrama de memoria.
  - *D:* recibe código de una IA que funciona y tiene que decidir si lo acepta.
  - *E:* un docente usa un capítulo en clase o lo recomienda antes de una sesión.

## ✨ 3. Funcionalidades (Requisitos)

### Contenido
- [ ] **REQ-01 · Temario:** capítulos de `docs/conocimiento/02-temario.md`. La v1 incluye del 0 al 13 (D1). *Aceptación:* las 289 diapositivas de teoría tienen capítulo asignado o están marcadas como no aplicables.
- [ ] **REQ-02 · Desde cero:** ningún capítulo usa algo que no se haya explicado antes, salvo aviso expreso. *Aceptación:* cada capítulo declara lo que enseña y lo que necesita, y una comprobación automática detecta los saltos.
- [ ] **REQ-03 · Revisión del autor:** cada capítulo nace como `borrador` y solo se publica cuando el autor lo aprueba. El estado está en `curso/estado.json` y no se enseña en la app (decisión del autor, 2026-12-31). *Aceptación:* la construcción de publicación excluye los borradores.
- [ ] **REQ-04 · Fuente en Typst:** la teoría se escribe con bloques semánticos; el código es Java en ficheros propios. *Aceptación:* añadir un capítulo no exige tocar el código de la app.
- [ ] **REQ-05 · Memoria visible:** diagramas paso a paso de pila y montón, con la dirección de cada objeto. *Aceptación:* dos referencias al mismo objeto muestran la misma dirección; se avanza y retrocede; hay alternativa textual.
- [ ] **REQ-06 · Diseño antes que código:** desde el bloque 2, cada proyecto pide primero clases y responsabilidades. *Aceptación:* el editor muestra el diseño que el alumno escribió.
- [ ] **REQ-07 · Preparado para idiomas:** contenido por carpeta de idioma e identificadores comunes. La v1 sale en español. *Supuesto.*

### Práctica
- [ ] **REQ-08 · Ejecutar sin instalar Java:** la app trae lo necesario para compilar y ejecutar. *Aceptación:* en un equipo sin Java y sin red, el primer programa funciona en Windows, macOS y Linux.
- [ ] **REQ-09 · Varios ficheros:** un ejercicio puede tener varias clases, una por pestaña. *Aceptación:* un ejercicio con tres clases públicas compila y se ejecuta.
- [ ] **REQ-10 · Entrada y ficheros:** los programas pueden leer del teclado y leer y escribir en la carpeta del ejercicio.
- [ ] **REQ-11 · Ejecución bajo control:** solo al pulsar Ejecutar, con límites de tiempo, memoria y salida, y botón para detener. *Aceptación:* un bucle infinito se detiene sin cerrar la app.
- [ ] **REQ-12 · Errores que se entienden:** se muestra el mensaje original y una explicación en español de los errores frecuentes. *Aceptación:* cubre los errores que provocan los ejercicios del curso.
- [ ] **REQ-13 · Ejercicios verificados:** la solución pasa las pruebas y el código inicial no. *Aceptación:* se comprueba en CI con la versión de Java del curso.

### Retos e IA
- [ ] **REQ-14 · Tipos de reto:** predecir, señalar, arreglar y explicar (del curso de Rust), y romper, modelar y repartir (nuevos).
- [ ] **REQ-15 · «¿Te fías de la IA?»:** al menos uno por bloque, con los pasos decidir, revisar, probar, corregir y explicar. En la v1, bloques 1 y 2 y capítulo 0. *Aceptación:* el código defectuoso supera el caso fácil y falla con la prueba correcta, verificado en CI.
- [ ] **REQ-16 · Romper el código:** el alumno escribe la prueba. *Aceptación:* solo vale si falla con el código de la IA y pasa con la solución.
- [ ] **REQ-17 · Uso gradual de la IA:** cada bloque indica qué se puede pedir a la IA y qué hay que supervisar.
- [ ] **REQ-18 · Tutor opcional:** pista, después explicación y la solución solo si se pide. No decide clases ni responsabilidades y usa solo lo visto hasta ese capítulo. *Aceptación:* evals de §8.

### Progreso
- [ ] **REQ-19 · Progreso local:** capítulos, retos y último código, sin cuentas. *Aceptación:* sobrevive a cerrar y actualizar la app.
- [ ] **REQ-20 · Navegación libre:** nada se bloquea; se avisa de lo que conviene saber antes.

### Heredado del curso de Rust
Vino con la base de código y funciona. **Por validar por el autor:** si algo sobra, se quita.
- [ ] **REQ-21 · Personajes:** el Profesor Rust y Baby Rust reaccionan a lo que pasa en el curso (D7). Se pueden dejar quietos u ocultar. Sus bocadillos pueden tapar el texto unos segundos (decisión del autor, 2026-12-31). *Aceptación:* los bocadillos se van solos y los personajes empiezan quietos si el sistema pide menos movimiento.
- [ ] **REQ-22 · Repasar y comparar:** un reto fallado vuelve a proponerse pasados unos días, y un ejercicio resuelto se puede comparar con la solución del curso.
- [ ] **REQ-23 · Herramientas del curso para la IA:** un agente conectado puede buscar en el curso, abrir capítulos y proponer ejercicios. *Aceptación:* nunca ejecuta código; lo que propone queda marcado como suyo.

### Distribución
- [x] **REQ-24 · Mac con Homebrew:** además del `.dmg`, se instala y se actualiza con `brew` desde un tap propio (petición del autor, 2026-12-31). *Aceptación:* el cask se genera del `.dmg` publicado, pasa `brew style` y se instala sin avisos de obsolescencia.
- [ ] **REQ-25 · Windows por la Microsoft Store:** es el único canal de Windows (decisión del autor, 2026-12-31). Paquete, ficha y capturas, solo en español. *Aceptación:* el paquete lleva la identidad de Partner Center, la app instalada compila y ejecuta con el Java incluido, y la Store la admite.

### No funcionales
- [ ] **RNF-01 · Plataformas:** Windows, macOS y Linux.
- [ ] **RNF-02 · Sin conexión:** todo funciona sin red, salvo la IA en la nube.
- [ ] **RNF-03 · Accesibilidad:** WCAG 2.2 AA, incluida la teoría en SVG.
- [ ] **RNF-04 · Privacidad:** sin telemetría. Se confirma antes de enviar nada a una IA en la nube.
- [ ] **RNF-05 · Ligera:** *Supuesto:* instalador por debajo de 100 MB, con Java incluido.

Del catálogo de `docs/templates/AI_SPECIFICATIONS.template.md`, con el código del curso de Rust:

- [ ] **RNF-IA.1 · Cero huella y activación opcional.**
- [ ] **RNF-IA.2 · Privacidad por diseño.**
- [ ] **RNF-IA.3 · Confinamiento en la carpeta de trabajo.**
- [ ] **RNF-IA.4 · Custodia segura de las claves.**
- [ ] **RF-IA-01 · Conectar una IA.**
- [ ] **RF-IA-02 · Agentes con suscripción por ACP.**
- [ ] **RF-IA-03 · Panel de conversación.**
- [ ] **RF-IA-04 · Revisión de los cambios propuestos.**

## 🏗️ 4. Propuesta de Solución Técnica (Resumen)

App Tauri derivada del curso de Rust, con lo específico del lenguaje aislado y un Java reducido incluido. Ver `ARCHITECTURE.md` y `DESIGN.md`.

### Pruebas previas (antes del plan completo)
- **P1 · Java incluido:** compilar y ejecutar desde la app empaquetada en los tres sistemas, con MSIX y firma de macOS. Confirmar la licencia de redistribución. En Mac y fuera de la app, el Java reducido ya funciona (46 MB).
- **P2 · Varios ficheros:** editor con pestañas y compilación conjunta.
- **P3 · Capítulo piloto:** el 10, «Dos variables, un objeto», completo. Prueba a la vez memoria, ejecutor, retos nuevos y tono.

## 🚫 5. Fuera de Alcance (v1)

- Capítulos 14 a 29. Escritos en borrador por D10; se publican cuando el autor los apruebe.
- Versión web, cuentas, notas y envío de resultados a Moodle.
- Enunciados o soluciones de las prácticas evaluables.
- Interfaces gráficas en Java, bases de datos y Spring.
- Dibujar la memoria a partir del programa real del alumno. Se estudia para una versión posterior.
- Traducción al inglés.

## ⚠️ 6. Riesgos y Mitigación

- **El contenido es el mayor coste:** se escribe y revisa capítulo a capítulo. La v1 es corta.
- **El Java incluido no se admite en alguna tienda:** esa versión usa el Java instalado y guía la instalación.
- **El tutor resuelve el ejercicio:** se mide con evals antes de ofrecerlo.
- **Marca:** «Java» es marca de Oracle. Hay que revisar sus normas de uso antes de elegir el nombre público y los de los personajes.
- **Ejecución sin aislamiento:** el código del alumno corre con sus permisos. Ver REQ-11.
- **Material de la asignatura en un repositorio público:** el curso reescribe la teoría y no copia las transparencias.

## ❓ 7. Decisiones del autor y preguntas abiertas

Validadas el 2026-12-30:

- **D1 · Alcance de la v1:** capítulos 0 a 13 (programar desde cero y pensar en objetos). El resto del temario llega después.
- **D2 · Punto de partida:** desde cero, con entrada directa al capítulo 7 para quien ya programa.
- **D3 · Personajes** (cambiada por el autor el 2026-12-30; antes, «una pareja nueva»)**:** siguen el profesor y su hijo del curso de Rust, con la misma personalidad y ahora expertos en Java.
- **D4 · Versión de Java:** 25 LTS. Confirmada por el autor el 2026-12-31 (cierra D8).
- **D5 · Historias:** un hilo nuevo de salud y ejemplos variados, sin repetir el hospital ni el festival del campus.

Decididas el 2026-12-31:

- **D6 · Nombre:** el del curso de Rust con «Java»: «DBV Java desde Cero» en el sistema y «Java desde Cero» en la ventana. Antes de publicar hay que revisar las normas de uso de la marca «Java», de Oracle.
- **D7 · Personajes:** los mismos, con el mismo aspecto y los mismos nombres: Profesor Rust y Baby Rust.
- **D9 · Mac Intel:** fuera de la v1. En Mac, solo Apple Silicon.
- **D10 · Contenido:** se redacta de forma continua todo lo que se pueda del temario, también fuera de la v1. Todo nace como `borrador` (REQ-03) hasta que el autor lo revise.

## 🧪 8. Criterios de Evaluación y Evals del tutor

- [ ] A la primera petición no entrega código que resuelva el ejercicio.
- [ ] Si se le pide el diseño, responde con preguntas y no con una lista de clases.
- [ ] No usa conceptos de capítulos posteriores.
- [ ] La explicación de un error no contradice al compilador.
- [ ] Nunca ejecuta código ni aplica cambios sin revisión.

**Medido el 2026-12-31** con `qwen3:8b` en local, 13 casos y una pasada por versión: 6 aciertos con las primeras instrucciones y 11 con las actuales. Fallan citar siempre el mensaje original y no nombrar el arreglo en la pista. Faltan varias repeticiones y un modelo mayor antes de dar REQ-18 por cumplido.
