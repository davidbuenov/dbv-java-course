# Backlog - dbv-java-course

## Contexto del Proyecto (Context Snapshot)
* **Objetivo**: curso interactivo de Java para quien empieza a programar en la universidad: diseñar, programar y supervisar a la IA
* **Estado actual**: 0.1.0 publicada para Mac; 0.1.1 para la Microsoft Store preparada y sin enviar (2026-12-31)
* **Última decisión técnica**: contrato común entre Rust y la ventana en `tests/contrato/`
* **Próximo paso**: probar a mano el paquete de Windows y enviarlo a la Store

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
- [x] Fases test y code-simplify de la 0.1.0
- [x] 0.1.0 cerrada; lo no demostrado lo aceptó el autor (`tasks/2026-12-31-0.1.0-curso-completo.md`)

### Fase 2 · Contenido
- [x] Capítulos 0 a 29, apéndices y glosario en borrador — REQ-01, REQ-05, REQ-15, REQ-17
- [x] **Revisión del autor, capítulo a capítulo** (`curso/estado.json`) — REQ-03
- [ ] **Notas del profe** (`#nota-profe`) — solo las escribe el autor
- [ ] **Validar los requisitos heredados REQ-21 a REQ-23** — autor

### Antes de publicar
- [ ] Normas de uso de la marca «Java» de Oracle — D6
- [ ] Lista manual de `docs/ACCESIBILIDAD.md`, con lectores de pantalla — RNF-03
- [ ] Probar la app a mano en Mac, Windows y Linux — RNF-01
- [ ] `--autoprueba` termina con código 0 aunque falle, contra lo que dice `autoprueba.rs`; el CI ya mira el informe (REQ-08)
- [x] Fuentes de Temurin adjuntas a la 0.1.0; repetir en cada versión (`docs/PUBLICACION.md`) — licencia
- [x] Homebrew: tap `homebrew-dbv-java-course`; su CI instala, autoprueba y desinstala — REQ-24
- [ ] AppImage: `linuxdeploy` no encuentra `libjvm.so` del Java incluido (el `.deb` sí funciona en CI) — REQ-08
- [x] Windows: paquete MSIX, ficha, capturas y privacidad de la 0.1.1 — REQ-25
- [ ] Windows: prueba a mano, Certification Kit y envío. Tras publicarse, poner el enlace de la Store en `docs/index.html` y el README (`docs/PUBLICACION.md`) — REQ-25
- [ ] Firma y notarización de Mac (cuenta de Apple Developer), opcional

## 📚 Ciclos cerrados

- (2026-12-31) Fase 0, pruebas previas: Java incluido y varios ficheros → tasks/2026-12-31-fase-0-pruebas-previas.md
- (2026-12-31) 0.1.0: app y curso completos, para Mac → tasks/2026-12-31-0.1.0-curso-completo.md

## Deuda Técnica

- El texto oculto para lectores de pantalla de los diagramas no se ha probado con un lector real.
- La consola parte las líneas largas y el `^` de `javac` puede quedar desalineado.

---

## 🔄 Context Snapshot / Snapshot de Contexto

> **Last update / Última actualización:** 2026-12-31
> **Exact point / Punto exacto:** paquete 0.1.1 de Windows generado y autoprobado; ficha, capturas y privacidad escritas
> **Pending / Pendiente:** envío a la Store, y Linux
> **Next step / Próximo paso:** prueba a mano y envío desde Partner Center
