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
brew install --cask davidbuenov/dbv-java-course/dbv-java-course &&
xattr -cr "/Applications/DBV Java desde Cero.app"
```

Para actualizar: `brew upgrade --cask dbv-java-course` y otra vez la segunda orden.

El CI del tap instala el cask en un Mac limpio, pasa la autoprueba y lo desinstala en cada cambio. **Sin comprobar:** `brew upgrade`, hasta que haya una segunda versión.

## Windows: Microsoft Store (REQ-25)

Es el único canal de Windows. El paquete se genera en un PC con Windows y el SDK de Windows (`makeappx.exe`):

```sh
npm run java
npm run tauri:windows:build
```

Construye el curso de publicación y la app, sin rutas personales dentro del ejecutable, y deja en `src-tauri/target/msix/`:

- `dbv-java-course_X.Y.Z.0.msixbundle`: **el que se sube**.
- `dbv-java-course_X.Y.Z.0_x64.msix`: el que va dentro.

No van firmados: los firma la Store. La versión sale de `tauri.conf.json` y la identidad, de `packaging/msix/identidad.json`.

### Antes de cada envío

1. Iconos: `node scripts/publicar/comprobar-iconos.mjs`, y abrirlos para verlos.
2. Capturas: `npm run capturas` y mirarlas una a una. Quedan en `docs/screenshots/`.
3. Ficha: revisar [store/ficha.es.md](../store/ficha.es.md) y ejecutar `node store/contar.mjs`.
4. Probar el paquete con el modo de desarrollador activado:
   - Registrarlo: `Add-AppxPackage -Register src-tauri\target\appx\x64\AppxManifest.xml`.
   - Abrirlo desde Inicio: ejecutar un ejemplo, resolver un ejercicio, cerrar, volver a abrir y ver que recuerda el progreso.
   - Quitarlo antes de volver a empaquetar: `Get-AppxPackage davidbuenov.DBVJavadesdeCero | Remove-AppxPackage`.
5. Pasar el *Windows App Certification Kit* (pide permisos de administrador).
6. Si cambia la versión de Temurin, adjuntar sus fuentes a una Release y cambiar el enlace de la ficha: lo pide la GPL.

### En Partner Center

1. **Iniciar envío** y subir el `.msixbundle` en Paquetes.
2. Propiedades, edades, precio y ficha en español, copiando de `store/ficha.es.md`.
3. Opciones de envío: notas para la certificación y justificación de `runFullTrust`, en inglés, al final de la misma ficha.
4. La política de privacidad tiene que responder: GitHub Pages activado en la rama `master`, carpeta `docs/`.

### Estado de la 0.1.1 (2026-12-31)

- [x] Nombre reservado e identidad comprobada con Partner Center.
- [x] Paquete generado (52,7 MB), registrado en Windows 11 y autoprueba correcta con el Java incluido.
- [x] Ficha, capturas y política de privacidad escritas.
- [ ] Prueba a mano de la app instalada.
- [ ] Windows App Certification Kit.
- [x] GitHub Pages activado, con la web y la política de privacidad.
- [ ] Normas de la marca «Java» de Oracle revisadas (D6).
- [ ] Enviado a la Store.
