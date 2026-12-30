# 🏗 Arquitectura Técnica: curso de Java

> **Fase:** propuesta de `/dbv-spec`; se detalla en `/dbv-plan`
> **Estado:** Borrador (depende de las pruebas previas P1 a P3)
> **Última Revisión:** 2026-12-30

## 🛠 Stack Tecnológico

| Capa | Tecnología | Motivo |
| --- | --- | --- |
| App | Tauri v2 | La del curso de Rust, ya publicada |
| Interfaz | HTML, CSS y JS sin bundler (IIFE) | Patrón de las apps DBV |
| Contenido | Typst a SVG y manifiesto JSON | Reutiliza el constructor de Rust |
| Ejecución | Java reducido con `jlink`, incluido en la app | REQ-08, RNF-02 |
| Editor | CodeMirror 6 con soporte de Java | REQ-09. Versión por fijar en `/dbv-plan` |
| IA | Módulo compartido de `dbv-tauri-starter` | RF-IA |

## 📂 Estructura propuesta

```text
curso/
  comun/                      estilos y bloques semánticos
  es/capitulos/NN-nombre/
    capitulo.typ              teoría, retos, qué enseña y qué necesita
    ejercicios/<id>/
      inicial/*.java
      solucion/*.java
      pruebas/*.java
      ia/*.java               solo en «¿Te fías de la IA?»: código con el fallo
scripts/curso/                construir y verificar
src/                          interfaz
src/lenguaje/                 todo lo específico de Java
src-tauri/src/ejecutor/       javac y java, con límites
docs/conocimiento/            punto de partida
```

## 🔑 Decisiones propuestas

- **Partir del código de Rust y adaptarlo**, con lo específico de Java en `src/lenguaje/` y `src-tauri/src/ejecutor/`. No se crea todavía un motor común: con dos cursos funcionando se verá qué es de verdad compartido.
- **Base limpia:** se copia el código sin capítulos, historial, claves ni compilados. Los textos de Rust se eliminan en el primer paso.
- **Ejecutor:** usa el Java incluido; si falta, uno instalado, buscado en rutas absolutas. Carpeta temporal por ejecución.
- **Pruebas sin JUnit:** una clase de comprobación propia y pequeña evita una dependencia. JUnit se enseña en la ampliación.
- **Verificación en CI:** la solución pasa, el inicial falla, y el código de los retos de IA pasa el caso fácil y falla el difícil.
- **Identificadores estables:** `capitulo/ejercicio`, sin idioma.

## ▶️ Cómo se arranca

Todavía no hay app. El prototipo de la Fase 0 (rama `fase-0-pruebas`), desde `prototipos/fase0/`:

```sh
npm ci --ignore-scripts
npm run java                      # descarga el JDK 25 y crea el Java reducido
npm run tauri -- dev              # abre la app (no ejecutado)
npm run tauri -- build            # empaqueta la app
npm test && npm run test:interfaz # pruebas del editor
cargo test --lib --manifest-path src-tauri/Cargo.toml
```

## ⚠️ Riesgos técnicos

Ver `SPECIFICATIONS.md` §4 y §6.
