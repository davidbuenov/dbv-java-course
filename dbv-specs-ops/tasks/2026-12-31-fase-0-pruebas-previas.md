---
dependencies:
  - "Eclipse Temurin 25.0.5.1+2 (JDK completo de cada plataforma, solo para construir)"
  - "tauri 2.13.1 y @tauri-apps/cli 2.13.1"
  - "codemirror 6.0.2, @codemirror/lang-java 6.0.3, @codemirror/state 6.7.6 y @codemirror/view 6.44.5"
  - "esbuild 0.28.2"
  - "tempfile 3.27.0"
  - "Repositorio en GitHub con Actions (pasos 5 y 6)"
risks:
  - "Tauri no firma lo que va en resources: java y sus bibliotecas se firman aparte"
  - "El empaquetador de AppImage puede fallar o alterar las bibliotecas de Java"
  - "Sin certificado de Apple no se puede probar la notarización real"
  - "Los nombres de clase con tildes o en paquetes pueden fallar según el sistema de ficheros"
rollback_strategy: "Todo el código vive en prototipos/fase0 y en su workflow, dentro de la rama fase-0-pruebas. Esa rama no se fusiona: a master solo pasan los resultados. Si algo falla, se borra la rama y el proyecto queda como estaba."
---

# Plan de la Fase 0: pruebas previas P1 y P2

> **Estado:** hecho en Mac; pasos 5 y 6 (Linux y Windows) pendientes del CI · **Fecha:** 2026-12-30 · **Modo:** Orquestador
> **Requisitos:** REQ-08, REQ-09 y RNF-05. Se prueban en parte REQ-11, RNF-01 y RNF-02.

## Qué hay que saber al terminar

- **P1:** ¿la app instalada compila y ejecuta Java en Windows, macOS y Linux sin Java en el equipo y sin red? ¿Cuánto pesa? ¿Se puede redistribuir?
- **P2:** ¿un ejercicio con tres clases públicas se edita en pestañas, se compila junto y lleva cada error a su pestaña y su línea?

Queda fuera: contenido, retos, tutor, personajes, diseño visual, entrada por teclado, mensajes de error en español y cualquier código del curso de Rust. Este se consulta, no se copia ni se modifica.

## Enfoque

Una sola app Tauri mínima y desechable en `prototipos/fase0/`. P2 usa el ejecutor de P1.

La app acepta `--autoprueba <salida.json>`: compila y ejecuta un ejercicio con el Java incluido, escribe el resultado y se cierra. Así se prueba la app **empaquetada** en los tres sistemas sin pulsar botones. El programa de prueba imprime su `java.home`, que tiene que estar dentro de la app. Eso descarta que haya usado el Java del equipo o del servidor de CI.

## Pasos de P1 · Java incluido en la app (REQ-08, RNF-05)

1. **Preparar el Java reducido.** Un script descarga el JDK 25 de Adoptium a una carpeta del prototipo, comprueba su SHA-256 y crea el Java reducido con `jlink` (`java.base` y `jdk.compiler`). No instala nada en el sistema.
   - *Aceptación:* compila y ejecuta; quedan anotados el tamaño y el tiempo de arranque, con y sin archivo CDS.
2. **App mínima y ejecutor.** Localiza el Java en los recursos de la app, usa una carpeta temporal por ejecución, entorno vacío y límite de tiempo.
   - *Aceptación:* test de Rust en verde con un programa correcto, uno que no compila y uno que no termina.
3. **Empaquetar en Mac (Apple Silicon).** `.app` y `.dmg`.
   - *Aceptación:* la autoprueba pasa con la red bloqueada, el `PATH` mínimo del Finder, la app en una carpeta con espacios y tildes, y la marca de cuarentena puesta. `.dmg` por debajo de 100 MB.
4. **Firma en Mac.** Firma local (*ad hoc*) de cada binario de Java y después de la app, con *hardened runtime* y los permisos mínimos.
   - *Aceptación:* `codesign --verify --strict` pasa y la autoprueba también. Queda anotado qué permisos hacen falta. La notarización real queda **sin probar**: en este Mac no hay certificado.
5. **Linux por CI.** `.deb` y `.AppImage` en `ubuntu-22.04`, con autoprueba sin red sobre cada paquete instalado.
   - *Aceptación:* los dos pasan y ninguno supera 100 MB. Si falla solo el `.AppImage`, se anota y se propone alternativa.
6. **Windows por CI.** MSIX hecho con `makeappx`, registrado e iniciado en `windows-latest`, con una carpeta de usuario que lleve espacios y tildes.
   - *Aceptación:* la autoprueba pasa dentro del MSIX, no aparece ninguna ventana de consola y el paquete no supera 100 MB.
7. **Licencia.** Revisar las licencias que `jlink` deja en `legal/` para los módulos incluidos y los términos de Temurin.
   - *Aceptación:* lista de lo que hay que entregar con la app (textos, avisos, acceso al código fuente) y borrador de su entrada en `THIRD-PARTY-NOTICES.md`. No sustituye a una revisión jurídica.

## Pasos de P2 · Editor con varios ficheros (REQ-09)

8. **Compilar varios ficheros.** El ejecutor recibe una lista de ficheros (ruta relativa y texto), los compila juntos y ejecuta la clase principal.
   - *Aceptación:* test con tres clases públicas, otro con una clase dentro de un paquete (lo pide el capítulo 11) y otro con tildes en el nombre (`Señal.java`). Se rechazan `../`, rutas absolutas, nombres reservados de Windows y duplicados que solo cambian en mayúsculas.
9. **Pestañas.** Un estado de CodeMirror por fichero y una sola vista. Cada pestaña conserva su texto, cursor y deshacer. Hay ficheros de solo lectura, para las pruebas.
   - *Aceptación:* tests del modelo de ficheros: cambiar de pestaña no pierde nada y deshacer no cruza ficheros.
10. **Añadir, renombrar y borrar clases.** Si el nombre del fichero y el de la clase pública no coinciden, se avisa antes de compilar.
    - *Aceptación:* tests de los tres casos y del aviso.
11. **Del error a su sitio.** La salida de `javac` se convierte en fichero, línea y mensaje. Al pulsar un error se abre su pestaña en esa línea.
    - *Aceptación:* test con errores en dos ficheros distintos. Las pestañas marcan con icono y texto cuál tiene errores.
12. **Prueba a mano del autor.** Ejercicio de tres clases, solo con teclado y después con ratón.
    - *Aceptación:* el autor dice si la forma de trabajar le vale para principiantes.

## Cierre

13. **Escribir los resultados** en `docs/conocimiento/04-resultados-fase-0.md`: cada criterio con «pasa», «falla» o «sin probar», y su evidencia. Actualizar `ARCHITECTURE.md`, `memory.md` y `task.md`. Solo esto llega a `master`.

**Si P1 falla en un sistema:** esa versión usa el Java instalado y guía la instalación (`SPECIFICATIONS.md` §6). Hay que decidirlo contigo, porque ese sistema no cumpliría REQ-08.

## CI y distribución

| Sistema | Dónde se compila en la Fase 0 | Paquete | Publicación en la v1 |
| --- | --- | --- | --- |
| macOS | Este Mac | `.dmg` | Se decide en el plan de la v1 |
| Linux | GitHub Actions, `ubuntu-22.04` | `.deb` y `.AppImage` | Se decide en el plan de la v1 |
| Windows | GitHub Actions, `windows-latest` | MSIX sin firma de la Store | Se decide en el plan de la v1 |

El workflow se lanza al subir la rama `fase-0-pruebas`. No crea ninguna Release.

## Vigencia

| Qué | Versión | Fuente | Estado |
| --- | --- | --- | --- |
| Temurin 25 LTS | 25.0.5.1+2 | [API de Adoptium](https://api.adoptium.net/v3/assets/latest/25/hotspot?vendor=eclipse) | Verificada |
| `jlink` sin `jmods` desde el JDK 24 | – | [JEP 493](https://openjdk.org/jeps/493), [Adoptium](https://adoptium.net/news/2025/03/eclipse-temurin-jdk24-JEP493-enabled) | Verificada. Cada sistema crea el suyo con su propio JDK |
| Tauri | 2.13.1 | crates.io y npm | Verificada |
| `resources` se copia, pero no entra en la lista de firma | tauri-bundler 2.11.1 | Código fuente: `copy_resources` y `macos/app.rs` | Verificada leyendo el código |
| CodeMirror y `lang-java` | 6.0.2 y 6.0.3 | npm | Verificada. Falta comprobar si resalta bien la sintaxis de Java 25 |
| Permisos de macOS para Java | – | [AdoptOpenJDK, 2020](https://blog.adoptopenjdk.net/2020/05/a-simple-guide-to-notarizing-your-java-application/) | No verificada: guía antigua. La resuelve el paso 4 |
| AppImage con Java dentro | – | Sin fuente concluyente | No verificada. La resuelve el paso 5 |

## Seguridad

- **Rutas de fichero (CWE-22):** el paso 8 valida cada ruta en Rust, no solo en la interfaz.
- **Descarga alterada (CWE-494):** SHA-256 obligatorio en el paso 1.
- **El código del alumno corre con sus permisos:** riesgo ya aceptado en `SPECIFICATIONS.md` §6. Solo se ejecuta al pulsar el botón; la autoprueba solo ejecuta su propio ejemplo.

## Supuestos

- **Mac Intel:** se prueba solo Apple Silicon. Java es distinto para cada procesador, así que la v1 necesitaría dos `.dmg` o uno que lleve los dos Java. Si Intel es imprescindible desde ya, el paso 3 se repite para x64.
- **Windows:** solo MSIX, como el curso de Rust. Si quieres también un instalador normal, se añade al paso 6.
- **Java 25:** D8 sigue abierta. Si el laboratorio usa otra versión, cambia el número del paso 1 y se repiten las pruebas.

## Preguntas abiertas

Ninguna. El repositorio de GitHub usa SHA-256 y el local se convirtió a ese formato el 2026-12-31, por decisión del autor.
