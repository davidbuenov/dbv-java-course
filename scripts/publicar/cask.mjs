#!/usr/bin/env node
// =============================================================================
// dbv-java-course — Genera el cask de Homebrew para macOS
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: npm run cask -- --dmg <ruta al .dmg de la Release> [--salida dbv-java-course.rb]
//
// Lee la versión, el nombre y el macOS mínimo de `src-tauri/tauri.conf.json` y calcula el SHA-256 del `.dmg`. Tiene que
// ser el MISMO fichero que se sube a la Release: otra construcción da otra suma y Homebrew no lo instala. El resultado
// va a `Casks/` del repositorio `homebrew-dbv-java-course` (docs/PUBLICACION.md).
//
// Sin bloques `postflight`, obsoletos desde Homebrew 7 (dbv-specs-ops/docs/NATIVE_APPS_RELEASE_CI.md §6quinquies). La app
// no está notarizada: el cask no quita la cuarentena por su cuenta, explica al usuario cómo hacerlo.
//
// @spec REQ-24

import { createHash } from 'node:crypto';
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const RAIZ = resolve(fileURLToPath(import.meta.url), '../../..');
const REPO = 'https://github.com/davidbuenov/dbv-java-course';
/** Lo que declara el cask según el macOS mínimo. Big Sur ya es el mínimo de Homebrew: basta con decir que es de Mac. */
const MACOS = { 11: ':macos', 12: 'macos: :monterey', 13: 'macos: :ventura', 14: 'macos: :sonoma', 15: 'macos: :sequoia' };
const ok = (value) => ({ ok: true, value });
const err = (error) => ({ ok: false, error });

/** GitHub cambia los espacios del nombre de un fichero subido por puntos. */
export const nombreAsset = (fichero) => fichero.replaceAll(' ', '.');

/** Texto del cask. `#{version}` y `#{appdir}` los rellena Homebrew. */
export function textoCask({ nombre, version, sha, fichero, identificador, macos }) {
  return `# Generado por scripts/publicar/cask.mjs de dbv-java-course: no se edita a mano.
cask "dbv-java-course" do
  version "${version}"
  sha256 "${sha}"

  url "${REPO}/releases/download/v#{version}/${nombreAsset(fichero).replaceAll(version, '#{version}')}"
  name "${nombre}"
  desc "Interactive Java course in Spanish, with Java included"
  homepage "${REPO}"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on ${macos}

  app "${nombre}.app"

  zap trash: [
    "~/Library/Application Support/${identificador}",
    "~/Library/Caches/${identificador}",
    "~/Library/Saved Application State/${identificador}.savedState",
    "~/Library/WebKit/${identificador}",
  ]

  caveats <<~EOS
    ${nombre} no está firmada ni notarizada por Apple. Antes de abrirla la primera vez:
      xattr -cr "#{appdir}/${nombre}.app"
  EOS
end
`;
}

/** @spec REQ-24 */
export function crearCask(dmg, conf) {
  const macos = MACOS[parseInt(conf.bundle?.macOS?.minimumSystemVersion, 10)];
  let result;
  if (!dmg || !existsSync(dmg)) result = err(`no existe el .dmg: ${dmg || '(falta --dmg)'}`);
  else if (!basename(dmg).includes(`_${conf.version}_aarch64`)) result = err(`«${basename(dmg)}» no es el .dmg de Apple Silicon de la versión ${conf.version}`);
  else if (!macos) result = err('no sé qué macOS es bundle.macOS.minimumSystemVersion');
  else {
    const sha = createHash('sha256').update(readFileSync(dmg)).digest('hex');
    result = ok(textoCask({ nombre: conf.productName, version: conf.version, sha, fichero: basename(dmg), identificador: conf.identifier, macos }));
  }
  return result;
}

function principal(argv) {
  const opcion = (n, porDefecto) => (argv.includes(n) ? argv[argv.indexOf(n) + 1] : porDefecto);
  const salida = resolve(opcion('--salida', 'dbv-java-course.rb'));
  const hecho = crearCask(opcion('--dmg', ''), JSON.parse(readFileSync(resolve(RAIZ, 'src-tauri/tauri.conf.json'), 'utf8')));
  if (hecho.ok) writeFileSync(salida, hecho.value);
  console.log(`cask: ${hecho.ok ? salida : hecho.error}`);
  return hecho.ok ? 0 : 1;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) process.exitCode = principal(process.argv.slice(2));
