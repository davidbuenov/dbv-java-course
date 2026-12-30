# Backlog - dbv-java-course

## Contexto del Proyecto (Context Snapshot)
* **Objetivo**: curso interactivo de Java para quien empieza a programar en la universidad: diseñar, programar y supervisar a la IA
* **Estado actual**: Fase 0 en construcción: hecha en Mac; faltan Linux y Windows (2026-12-31)
* **Última decisión técnica**: v1 con los capítulos 0 a 13 y Java 25 (`docs/SPECIFICATIONS.md` §7)
* **Próximo paso**: subir la rama y mirar el workflow `fase0`

## Checklist de Tareas

- [x] **Analizar el curso de Rust, el temario y el método** — `docs/conocimiento/` (raíz)
- [x] **Instalar dbv-specs-ops 3.5.0 y activar el nivel Recomendado**
- [x] **Especificación validada por el autor**

### Fase 0 · Pruebas previas (código desechable, fuera de `src/`)
Detalle y criterios: `implementation_plan.md`. Los números son los de sus pasos.
- [ ] **P1 · Java incluido en la app empaquetada** — REQ-08, RNF-05. Primero en Mac; Windows y Linux por CI. Incluye licencia de redistribución
  - [x] 1 · Java 25 reducido con `jlink` (REQ-08)
  - [x] 2 · App mínima, ejecutor y `--autoprueba` (REQ-08)
  - [x] 3 · Empaquetar y probar en Mac (REQ-08, RNF-05)
  - [x] 4 · Firma local en Mac (REQ-08)
  - [ ] 5 · Linux por CI: `.deb` y `.AppImage` (REQ-08) — workflow escrito, sin ejecutar
  - [ ] 6 · Windows por CI: MSIX (REQ-08) — workflow escrito, sin ejecutar
  - [x] 7 · Licencia de redistribución (REQ-08)
- [ ] **P2 · Editor con varios ficheros** — REQ-09
  - [x] 8 · Compilar varios ficheros juntos (REQ-09)
  - [x] 9 · Pestañas con estado propio (REQ-09)
  - [x] 10 · Añadir, renombrar y borrar clases (REQ-09)
  - [x] 11 · Del error a su pestaña y línea (REQ-09)
  - [x] 12 · Prueba a mano del autor (REQ-09) — «suficiente por ahora» (2026-12-31)
- [ ] **`/dbv-code-simplify` de la Fase 0** — tras el CI; revisión en tres pases
- [ ] **13 · Resultados** en `docs/conocimiento/04-resultados-fase-0.md` (raíz) — escritos los de Mac

### Fase 1 · Base y capítulo piloto
- [ ] **`/dbv-plan` completo de la v1**, con los resultados de P1 y P2
- [ ] **Traer la base de código de Rust, limpia** — está en `../dbv-rust-course`, solo lectura. Qué se copia y qué no: `docs/conocimiento/01-curso-de-rust.md`
- [ ] **D7 · Nombres de los personajes y si conservan el aspecto** — con el autor. La personalidad ya está decidida (D3)
- [ ] **P3 · Capítulo piloto, el 10** — REQ-05, REQ-13 a REQ-16

### Fase 2 · Contenido
- [ ] **Resto de capítulos de la v1, uno a uno, con revisión del autor** — REQ-01 a REQ-03

### Antes de publicar
- [ ] **D6 · Nombre público y normas de la marca «Java»**
- [ ] **D8 · Confirmar la versión de Java del laboratorio** — autor

## 📚 Ciclos cerrados

- [Aún no hay ciclos cerrados]

## Deuda Técnica

- [Ninguna por ahora]

---

## 🔄 Context Snapshot / Snapshot de Contexto

> **Last update / Última actualización:** 2026-12-31
> **Exact point / Punto exacto:** pasos 1 a 4 y 7 a 11 hechos en Mac, en la rama `fase-0-pruebas` con commit y sin subir
> **Pending / Pendiente:** pasos 5 y 6 (CI) y 13 (cierre)
> **Next step / Próximo paso:** subir la rama, leer el resultado del workflow `fase0` y corregir; no copiar código de Rust hasta cerrar esas pruebas
