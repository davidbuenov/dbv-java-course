// =============================================================================
// dbv-java-course — Descarga el JDK 25 y crea el Java reducido de la app
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: node scripts/preparar-java.mjs [--cds]
// Cada sistema crea el suyo con su propio JDK: desde el JDK 24, Temurin no trae los jmods de otros sistemas (JEP 493).
//
// @spec REQ-08, RNF-05

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { chmodSync, copyFileSync, existsSync, mkdirSync, readFileSync, readdirSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export const VERSION = 'jdk-25.0.5.1+2';
export const MODULOS = ['java.base', 'jdk.compiler'];
const RAIZ = resolve(fileURLToPath(import.meta.url), '../..');
const SISTEMAS = { darwin: 'mac', linux: 'linux', win32: 'windows' };
const PROCESADORES = { arm64: 'aarch64', x64: 'x64' };

/** Compara el contenido con el SHA-256 publicado. */
export function comprobarSuma(datos, esperada) {
  const real = createHash('sha256').update(datos).digest('hex');
  return real === esperada ? { ok: true, value: real } : { ok: false, error: `SHA-256 distinto: ${real}, se esperaba ${esperada}` };
}

/** Tamaño real de una carpeta, sin contar dos veces los enlaces simbólicos. */
export function tamano(carpeta) {
  return readdirSync(carpeta, { recursive: true, withFileTypes: true })
    .filter((e) => e.isFile())
    .reduce((suma, e) => suma + statSync(join(e.parentPath, e.name)).size, 0);
}

/** `jlink` deja las licencias en solo lectura y Tauri no puede sobrescribirlas al compilar por segunda vez. */
export function permitirEscritura(carpeta) {
  for (const e of readdirSync(carpeta, { recursive: true, withFileTypes: true }).filter((x) => x.isFile())) {
    const ruta = join(e.parentPath, e.name);
    chmodSync(ruta, statSync(ruta).mode | 0o200);
  }
}

/** En Windows, el `tar` del sistema: el de Git Bash no abre `.zip` y toma la unidad `D:` por un servidor. */
export function rutaTar(plataforma = process.platform, entorno = process.env) {
  return plataforma === 'win32' ? `${entorno.SystemRoot ?? 'C:\\Windows'}\\System32\\tar.exe` : 'tar';
}

async function pedir(url) {
  const respuesta = await fetch(url);
  if (!respuesta.ok) throw new Error(`${url}: HTTP ${respuesta.status}`);
  return respuesta;
}

async function descargarJdk() {
  const so = SISTEMAS[process.platform];
  const cpu = PROCESADORES[process.arch];
  const url = `https://api.adoptium.net/v3/assets/release_name/eclipse/${encodeURIComponent(VERSION)}?os=${so}&architecture=${cpu}&image_type=jdk`;
  const paquete = (await (await pedir(url)).json()).binaries[0].package;
  const destino = join(RAIZ, 'descargas');
  const fichero = join(destino, paquete.name);
  mkdirSync(destino, { recursive: true });
  if (!existsSync(fichero)) writeFileSync(fichero, Buffer.from(await (await pedir(paquete.link)).arrayBuffer()));
  const suma = comprobarSuma(readFileSync(fichero), paquete.checksum);
  if (!suma.ok) {
    rmSync(fichero);
    throw new Error(suma.error);
  }
  const jdk = join(destino, 'jdk');
  rmSync(jdk, { recursive: true, force: true });
  mkdirSync(jdk);
  execFileSync(rutaTar(), ['-xf', fichero, '-C', jdk, '--strip-components=1'], { stdio: 'inherit' });
  return so === 'mac' ? join(jdk, 'Contents', 'Home') : jdk;
}

async function principal(argv) {
  const jdk = await descargarJdk();
  const salida = join(RAIZ, 'src-tauri', 'recursos', 'java');
  rmSync(salida, { recursive: true, force: true });
  mkdirSync(join(salida, '..'), { recursive: true });
  const exe = process.platform === 'win32' ? '.exe' : '';
  const opciones = ['--add-modules', MODULOS.join(','), '--strip-debug', '--no-header-files', '--no-man-pages', '--compress', 'zip-6', '--output', salida];
  if (argv.includes('--cds')) opciones.push('--generate-cds-archive');
  execFileSync(join(jdk, 'bin', `jlink${exe}`), opciones, { stdio: 'inherit' });
  permitirEscritura(salida);
  copyFileSync(join(jdk, 'NOTICE'), join(salida, 'NOTICE'));
  execFileSync(join(salida, 'bin', `java${exe}`), ['--version'], { stdio: 'inherit' });
  console.log(`Java reducido: ${(tamano(salida) / 1e6).toFixed(1)} MB en ${salida}`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  try { await principal(process.argv.slice(2)); } catch (e) { console.error(`preparar-java: ${e.message}`); process.exitCode = 1; }
}
