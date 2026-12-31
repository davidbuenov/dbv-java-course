# Java desde Cero

> Curso interactivo de Java para quien empieza a programar en la universidad: diseñar con objetos, programar y supervisar lo que escribe una IA.
>
> **Tú diseñas. La IA ayuda. Tú respondes de cada línea.**
>
> Web: <https://davidbuenov.github.io/dbv-java-course/>

Es una aplicación de escritorio. La 0.1.0 sale para Mac con Apple Silicon. Lleva Java 25 dentro: no hay que instalar nada más y funciona sin conexión.

**Estado:** el autor ha revisado todos los capítulos. Lo pendiente está en [task.md](dbv-specs-ops/task.md).

## Qué tiene

- **Capítulos con ejemplos que se ejecutan** dentro de la aplicación, dibujos de la memoria paso a paso y varias clases en pestañas.
- **Retos de ocho tipos**: predecir qué hace un programa, señalar un error, arreglarlo, modelar clases, repartir responsabilidades, explicar, romper el código de una IA con una prueba y decidir si te fías de él.
- **Errores explicados**: el mensaje original de Java, qué significa y a qué capítulo ir.
- **Tutor con IA opcional**, que da pistas antes que soluciones y no decide el diseño por el alumno.
- **El Profesor Rust y Baby Rust**, un robot oxidado y su hijo, que lo comentan todo.

## Instalar en un Mac

Hace falta un Mac con Apple Silicon (M1 o posterior). La app no está notarizada por Apple y macOS la bloquea la primera vez: la orden `xattr` permite abrirla.

**Con [Homebrew](https://brew.sh/es/)**, se copian las dos líneas juntas en el Terminal:

```sh
brew install --cask davidbuenov/dbv-java-course/dbv-java-course &&
xattr -cr "/Applications/DBV Java desde Cero.app"
```

**Sin Homebrew**, se descarga el `.dmg` de la [última versión](https://github.com/davidbuenov/dbv-java-course/releases/latest), se arrastra la app a Aplicaciones y se ejecuta solo la línea de `xattr`. También vale «Abrir igualmente» en Ajustes del Sistema → Privacidad y seguridad.

En Windows se instalará desde la Microsoft Store; el envío está en preparación. Linux llegará más adelante.

## Desarrollo

Hacen falta Node 22 o posterior, Rust y [Typst 0.15](https://typst.app/).

```sh
npm ci
npm run java        # descarga Temurin 25 y prepara el Java reducido que va dentro de la app
npm run curso       # compila los capítulos
npm run tauri dev   # abre la app
```

| Orden | Qué comprueba |
| --- | --- |
| `npm run verificar` | Todo el código del curso: que los ejemplos imprimen lo que dicen, que las soluciones pasan y que los errores están explicados |
| `npm run revisar` | Que ningún capítulo usa algo que aún no se ha explicado |
| `npm test` | La parte nativa |
| `npm run test:ai` | La interfaz y las herramientas del curso |
| `npm run test:e2e` | La interfaz en un navegador, con accesibilidad |

`npm run tauri build` genera el instalador; en Windows, `npm run tauri:windows:build` genera el paquete de la Microsoft Store y `npm run capturas`, sus capturas. Cómo se publica: [docs/PUBLICACION.md](docs/PUBLICACION.md).

## Documentos

| Documento | Para qué |
| --- | --- |
| [Especificación](dbv-specs-ops/docs/SPECIFICATIONS.md) | Qué se construye |
| [Arquitectura](dbv-specs-ops/docs/ARCHITECTURE.md) | Cómo está construido |
| [Temario y cobertura](docs/conocimiento/02-temario.md) | Capítulos y su relación con la asignatura |
| [Método y retos de IA](docs/conocimiento/03-metodo-y-retos-ia.md) | Cómo se enseña a usar y supervisar la IA |
| [Inteligencia artificial](docs/IA.md) | El tutor y las conexiones con IA |
| [Accesibilidad](docs/ACCESIBILIDAD.md) | Qué se cumple y cómo se comprueba |
| [Personajes](docs/PERSONAJES.md) | Cómo se preparan los modelos 3D |

## Fuentes

| Fuente | Autoría | Licencia | Dirección |
| --- | --- | --- | --- |
| Eclipse Temurin (OpenJDK 25) | Eclipse Adoptium, Oracle y la comunidad OpenJDK | GPL-2.0 con excepción Classpath | <https://adoptium.net/> |
| CodeMirror 6 y Lezer | Marijn Haverbeke y colaboradores | MIT | <https://codemirror.net/> |
| Inter (tipografía) | The Inter Project Authors | SIL Open Font License 1.1 | <https://rsms.me/inter/> |
| three.js | three.js authors | MIT | <https://threejs.org/> |
| Profesor Rust y Baby Rust (modelos 3D y animaciones) | David Bueno Vallejo, con Tripo AI (licencia Pro) | MIT | <https://www.tripo3d.ai/> |

Los avisos completos están en [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md). Java es una marca registrada de Oracle y/o sus filiales; este proyecto no tiene relación con Oracle.

## Autor y licencia

David Bueno Vallejo · [github.com/davidbuenov](https://github.com/davidbuenov). Licencia [MIT](LICENSE).

Desarrollado con [dbv-specs-ops](https://github.com/davidbuenov/dbv-specs-ops).
