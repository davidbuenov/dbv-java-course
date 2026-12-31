# 🏗 Arquitectura Técnica: curso de Java

> **Estado:** construida en la rama `v1`; describe lo que hay
> **Última Revisión:** 2026-12-31

## 🛠 Stack Tecnológico

| Capa | Tecnología | Motivo |
| --- | --- | --- |
| App | Tauri v2 | La del curso de Rust, ya publicada |
| Interfaz | HTML, CSS y JS sin bundler (IIFE) | Patrón de las apps DBV |
| Contenido | Typst a SVG y manifiesto JSON | Reutiliza el constructor de Rust |
| Ejecución | Java reducido con `jlink`, incluido en la app | REQ-08, RNF-02 |
| Editor | CodeMirror 6 con soporte de Java | REQ-09. Empaquetado en `src/vendor/editor.js` |
| IA | Módulo compartido de `dbv-tauri-starter` | RF-IA |

## 📂 Estructura

```text
curso/
  comun/                      bloques de Typst, tipografías y Comprobar.java
  estado.json                 borrador | revisado | publicado, por capítulo
  es/capitulos/NN-nombre/
    capitulo.typ              teoría, retos, qué enseña y qué necesita
    ejercicios/<id>/
      inicial/ solucion/ pruebas/   *.java de un ejercicio
      ia/ facil/              «¿Te fías de la IA?»: código con el fallo y la prueba que pasa
scripts/curso/                construir, verificar (con Java) y revisar (orden de los conceptos)
scripts/evals/                evaluación del tutor contra un modelo real
scripts/e2e/                  bancos de interfaz en Edge, con el Java del curso
src/                          interfaz: visor, practica, retos, progreso, tutor, mcp, personajes, ui
src/lenguaje/                 lo específico de Java: ficheros de un programa y errores explicados
src/curso/                    curso construido (no se versiona)
src-tauri/src/runner.rs       ejecutor: javac y java, con límites
src-tauri/recursos/java/      Java reducido (no se versiona)
src/ai, src-tauri/src/ai      módulo compartido: se sincroniza desde dbv-tauri-starter, no se toca aquí
```

## 🔑 Decisiones

- **Base del curso de Rust, adaptada**, con lo específico de Java en `src/lenguaje/` y `runner.rs`. No hay motor común: con dos cursos funcionando se verá qué es de verdad compartido.
- **Un programa es un texto.** Varios ficheros van en un solo texto; una línea que solo dice `// Nombre.java` empieza el siguiente. La regla está en `src/lenguaje/java.js` y repetida en `runner.rs`.
- **Ejecutor:** usa el Java incluido; si falta, uno instalado, buscado en rutas absolutas. Entorno vacío y carpeta temporal por ejecución. Límites de tiempo, memoria y salida.
- **Pruebas sin JUnit:** `Comprobar` (`igual`, `cierto`, `lanza`, `imprime`, `salida`) evita una dependencia. JUnit no se enseña en este temario.
- **Verificación:** la solución pasa, el inicial falla, cada ejemplo imprime lo que dice, el código de los retos de IA pasa el caso fácil y falla el difícil, y todo error provocado tiene explicación.
- **Contrato entre Rust y la ventana:** `tests/contrato/` guarda el JSON que un lado envía y el otro lee. Lo comprueban los dos.
- **Identificadores estables** y sin idioma: `herencia-fias`, `metodos-imc`.

## ▶️ Cómo se arranca

Órdenes en el [README](../../README.md#desarrollo). La app construida se comprueba sola con `--autoprueba <salida.json>`.

## ⚠️ Riesgos técnicos

Ver `SPECIFICATIONS.md` §4 y §6.
