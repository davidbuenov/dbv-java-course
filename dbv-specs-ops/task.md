# Backlog - dbv-java-course

## Contexto del Proyecto (Context Snapshot)
* **Objetivo**: curso interactivo de Java para quien empieza a programar en la universidad: diseñar, programar y supervisar a la IA
* **Estado actual**: `/dbv-spec` cerrada y validada (2026-12-30). Siguiente fase: `/dbv-plan`
* **Última decisión técnica**: v1 con los capítulos 0 a 13 y Java 25 (`docs/SPECIFICATIONS.md` §7)
* **Próximo paso**: `/dbv-plan` de la Fase 0, solo las pruebas previas P1 y P2

## Checklist de Tareas

- [x] **Analizar el curso de Rust, el temario y el método** — `docs/conocimiento/` (raíz)
- [x] **Instalar dbv-specs-ops 3.5.0 y activar el nivel Recomendado**
- [x] **Especificación validada por el autor**

### Fase 0 · Pruebas previas (código desechable, fuera de `src/`)
- [ ] **P1 · Java incluido en la app empaquetada** — REQ-08, RNF-05. Primero en Mac; Windows y Linux por CI. Incluye licencia de redistribución
- [ ] **P2 · Editor con varios ficheros** — REQ-09

### Fase 1 · Base y capítulo piloto
- [ ] **`/dbv-plan` completo de la v1**, con los resultados de P1 y P2
- [ ] **Traer la base de código de Rust, limpia** — está en `../dbv-rust-course`, solo lectura. Qué se copia y qué no: `docs/conocimiento/01-curso-de-rust.md`
- [ ] **D7 · Definir los personajes** — con el autor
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

> **Last update / Última actualización:** 2026-12-30
> **Exact point / Punto exacto:** especificación validada, repositorio creado, sin código de la app
> **Pending / Pendiente:** pruebas previas P1 y P2
> **Next step / Próximo paso:** `/dbv-plan` de la Fase 0; no copiar código de Rust hasta cerrar esas pruebas
