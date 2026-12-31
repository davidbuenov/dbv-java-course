# Resultados de la Fase 0

Pruebas previas P1 (Java incluido) y P2 (varios ficheros). Estado a 2026-12-31: **parcial**. Faltan Linux y Windows. El código es desechable y vive en `prototipos/fase0/`, en la rama `fase-0-pruebas`.

## P1 · Java incluido en la app

| Comprobación | Resultado | Evidencia |
| --- | --- | --- |
| Java 25 reducido (`java.base` y `jdk.compiler`) | Pasa | 47 MB en disco. Temurin 25.0.5.1+2 |
| Compila y ejecuta dentro de la app, en Mac Apple Silicon | Pasa | Autoprueba desde el `.dmg`: `java.home` está dentro de la app |
| Sin red, `PATH` mínimo, carpeta con espacios y tildes | Pasa | Autoprueba con la red bloqueada |
| Con marca de cuarentena | Pasa, con un límite | Iniciada desde la terminal. **Sin probar:** el aviso de macOS al abrirla por primera vez desde el Finder |
| Tamaño (máximo 100 MB) | Pasa | `.dmg` de 31 MB; `.app` de 55 MB |
| Firma local en Mac | Pasa | `codesign --verify --deep --strict` |
| Notarización de Apple | Sin probar | No hay certificado en este Mac |
| Linux: `.deb` y `.AppImage` | Sin probar | Workflow escrito, sin ejecutar |
| Windows: MSIX | Sin probar | Workflow escrito, sin ejecutar. Que no aparezca una consola hay que verlo a mano |
| Mac Intel | Sin probar | Fuera de la v1 por decisión del autor (2026-12-31) |

Tiempos en este Mac: compilar tres clases, unos 0,3 s; ejecutar, unos 0,04 s.

### Lo que hemos aprendido

- **Los binarios de Temurin ya vienen firmados** por Eclipse, con *hardened runtime* y los permisos que necesita la JVM. No hay que volver a firmarlos: la app se firma por fuera y Java conserva su firma.
- **Sin archivo CDS:** ahorra centésimas de segundo y añade 28 MB en disco (7,5 MB comprimidos).
- **`jlink` deja las licencias en solo lectura** y la segunda compilación de Tauri falla con «Permission denied». El script de preparación les da permiso de escritura.
- **Entorno vacío al ejecutar:** así `JAVA_TOOL_OPTIONS` o `CLASSPATH` del equipo no cambian el resultado. En Linux hay que fijar `LC_ALL=C.UTF-8`, por los nombres con tildes (pendiente de confirmar en CI).

### Licencia de redistribución

Lectura propia de los textos incluidos, no una revisión jurídica.

- Temurin se distribuye con GPL v2 y la excepción Classpath, que permite incluirlo en una app con otra licencia. `javac` también lleva la excepción: lo dice la cabecera de su código.
- La app sigue con licencia MIT. Java va como programa aparte y sin modificar.
- **Hay que entregar con la app:** la carpeta `legal/` completa y el fichero `NOTICE` de Temurin. `jlink` copia la primera; el script copia el segundo.
- **Hay que dar acceso al código fuente** de esa misma versión. Lo más seguro es publicar su fichero de fuentes (121 MB) junto a cada versión de la app.
- «Java» es marca de Oracle, y «Eclipse Temurin», de la Eclipse Foundation. Afecta al nombre público (D6).

Borrador para `THIRD-PARTY-NOTICES.md`:

> **Eclipse Temurin 25.0.5.1+2 (OpenJDK).** GPL v2 con excepción Classpath. La app incluye un subconjunto sin modificar, creado con `jlink` (`java.base`, `jdk.compiler` y los módulos que necesitan). Licencias y avisos: carpetas `java/legal` y `java/NOTICE` de la app. Código fuente: `OpenJDK25U-jdk-sources_25.0.5.1_2.tar.gz`, publicado junto a esta versión.

## P2 · Editor con varios ficheros

| Comprobación | Resultado | Evidencia |
| --- | --- | --- |
| Tres clases públicas compilan juntas | Pasa | Prueba del ejecutor y de la interfaz |
| Clases en paquetes y nombres con tilde | Pasa en Mac | Prueba del ejecutor |
| Rutas peligrosas o repetidas | Pasa | Se rechazan en Rust: `../`, rutas absolutas, nombres reservados de Windows y diferencias solo de mayúsculas |
| Cada pestaña conserva texto, cursor y deshacer | Pasa | Pruebas del modelo con CodeMirror |
| Añadir, renombrar y borrar clases | Pasa | Pruebas del modelo. En la interfaz se prueba añadir y cancelar un borrado |
| Aviso si fichero y clase pública no se llaman igual | Pasa | Pruebas del modelo |
| Pulsar un error abre su pestaña y su línea | Pasa | Prueba de interfaz con dos ficheros |
| Uso con teclado y axe (WCAG 2.2 AA) | Pasa en Edge | Cuatro estados sin fallos, también a 320 px de ancho. **Sin probar:** lector de pantalla, texto al 200 % y el motor web de Mac |
| Un bucle infinito se detiene | Pasa | Prueba del ejecutor |
| ¿Sirve para principiantes? | Suficiente por ahora | Prueba a mano del autor, 2026-12-31 |

### Para el diseño de la v1

- En Java 25, un descuido como escribir fuera de la clase produce un segundo error confuso: «compact source file does not have main method». La explicación de errores (REQ-12) debe cubrirlo.
- `.cm-content` de CodeMirror necesita `tabindex="0"` para que axe reconozca que recibe el foco.

## CI del 31 de diciembre de 2026 (Windows y Linux)

| Sistema | Resultado |
| --- | --- |
| Windows | Pasa. El MSIX instalado compila y ejecuta con su propio Java |
| Linux, `.deb` | Falla al arrancar la app: GTK no abre la pantalla virtual. Las pruebas del ejecutor pasan |
| Linux, `.AppImage` | Sin probar: el trabajo se paró en el paso anterior |

Causa probable del fallo de Linux, sin confirmar: `TMPDIR` tenía un espacio y `xvfb-run` guarda ahí su autorización. `.github/workflows/app.yml` lo pone después de `xvfb-run`; falta ejecutarlo.
