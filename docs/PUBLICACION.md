# Publicar una versión

## Mac: `.dmg` y Homebrew (REQ-24)

Solo para Apple Silicon. La app no está notarizada: quien la instale tiene que ejecutar una vez `xattr -cr "/Applications/DBV Java desde Cero.app"`, o pulsar «Abrir igualmente» en Ajustes del Sistema → Privacidad y seguridad. Tiene que decirlo también la página de descarga.

1. El repositorio, o al menos sus Releases, tiene que ser **público**: Homebrew descarga el `.dmg` sin iniciar sesión.
2. Construir sin rutas de la carpeta personal dentro del ejecutable:
   `RUSTFLAGS="--remap-path-prefix=$PWD=/dbv-java-course --remap-path-prefix=$HOME=/~" npx tauri build --bundles app,dmg`.
   Abrir el `.dmg` y pasar la autoprueba de la app que lleva: en el informe, `"ok": true` (el código de salida no sirve).
   Publicar la Release `vX.Y.Z` con ese `.dmg` y **las fuentes de Temurin de la misma versión** (`OpenJDK25U-jdk-sources_….tar.gz`, de Adoptium): lo pide la GPL del Java incluido.
3. Bajar el `.dmg` de la Release ya publicada, devolverle los espacios al nombre y generar el cask:
   `npm run cask -- --dmg "DBV Java desde Cero_X.Y.Z_aarch64.dmg"`. Si la Release cambia, se vuelve a generar: la suma ya no coincidiría.
4. Copiar `dbv-java-course.rb` a `Casks/` en el repositorio público `homebrew-dbv-java-course`.
5. Probarlo desde fuera: `brew install --cask davidbuenov/dbv-java-course/dbv-java-course`. No puede salir ningún aviso «deprecated», y la app tiene que abrirse.

Al alumno se le dan estas órdenes:

```sh
brew install --cask davidbuenov/dbv-java-course/dbv-java-course
xattr -cr "/Applications/DBV Java desde Cero.app"
```

Para actualizar: `brew upgrade --cask dbv-java-course` y otra vez la segunda orden.

El CI del tap instala el cask en un Mac limpio, pasa la autoprueba y lo desinstala en cada cambio. **Sin comprobar:** `brew upgrade`, hasta que haya una segunda versión.

## Windows

El MSIX y la Microsoft Store se preparan en un PC con Windows. Antes, `dbv-specs-ops/docs/MARKETPLACE_PUBLISHING.md`.
