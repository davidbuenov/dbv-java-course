# Backlog - dbv-java-course

## Contexto del Proyecto (Context Snapshot)
* **Objetivo**: curso interactivo de Java para quien empieza a programar en la universidad: diseñar, programar y supervisar a la IA
* **Estado actual**: app y curso completos en borrador, en la rama `v1` sin subir (2026-12-31)
* **Última decisión técnica**: contrato común entre Rust y la ventana en `tests/contrato/`
* **Próximo paso**: el autor revisa capítulos; subir `v1` y mirar los flujos `curso` y `app`

## Checklist de Tareas

- [x] **Conocimiento de partida, metodología y especificación validada**
- [x] **Fase 0 en Mac y Windows** — P1 y P2; resultados en `docs/conocimiento/04-resultados-fase-0.md`
- [ ] **Fase 0 en Linux** — REQ-08. Falló en CI al abrir la pantalla; arreglo sin ejecutar en `app.yml`

### Fase 1 · Base
- [x] Base de la app adaptada a Java — REQ-04, REQ-07 a REQ-12, REQ-19, REQ-20
- [x] Verificador y revisor del curso — REQ-02, REQ-13
- [x] Retos nuevos — REQ-06, REQ-14 a REQ-16
- [x] Bancos de interfaz con Java y axe — RNF-02, RNF-03
- [x] App empaquetada y autoprobada en Mac — REQ-08, RNF-05
- [x] Evaluaciones del tutor adaptadas — REQ-18
- [ ] Repetir las evaluaciones del tutor con un modelo mayor y varias pasadas — REQ-18
- [ ] **Subir `v1` y revisar el CI** — autor

### Fase 2 · Contenido
- [x] Capítulos 0 a 29, apéndices y glosario en borrador — REQ-01, REQ-05, REQ-15, REQ-17
- [ ] **Revisión del autor, capítulo a capítulo** (`curso/estado.json`) — REQ-03
- [ ] **Notas del profe** (`#nota-profe`) — solo las escribe el autor
- [ ] **Validar los requisitos heredados REQ-21 a REQ-23** — autor

### Antes de publicar
- [ ] Normas de uso de la marca «Java» de Oracle — D6
- [ ] Lista manual de `docs/ACCESIBILIDAD.md`, con lectores de pantalla — RNF-03
- [ ] Probar la app a mano en Mac, Windows y Linux — RNF-01
- [ ] Publicar las fuentes de Temurin junto a cada versión — licencia
- [ ] Firma, notarización de Mac y MSIX de la v1

## 📚 Ciclos cerrados

- [Aún no hay ciclos cerrados]

## Deuda Técnica

- El texto oculto para lectores de pantalla de los diagramas no se ha probado con un lector real.
- La consola parte las líneas largas y el `^` de `javac` puede quedar desalineado.

---

## 🔄 Context Snapshot / Snapshot de Contexto

> **Last update / Última actualización:** 2026-12-31
> **Exact point / Punto exacto:** todo el contenido escrito y verificado con Java; app empaquetada en Mac; todo en la rama `v1`, con commits locales
> **Pending / Pendiente:** revisión del autor, CI de `v1` y Linux
> **Next step / Próximo paso:** subir la rama `v1` y leer los flujos `curso` y `app`
