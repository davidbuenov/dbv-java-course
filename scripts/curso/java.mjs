// =============================================================================
// dbv-java-course — Compilar y ejecutar Java desde los scripts, con el mismo Java que lleva la app
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Las opciones de `javac` y de `java` son las de `src-tauri/src/runner.rs`: lo que aquí funciona, funciona en la app.
//
// @spec REQ-08, REQ-13

import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import '../../src/lenguaje/java.js';

const RAIZ = resolve(fileURLToPath(import.meta.url), '../../..');
const { separar, principal, esJava } = globalThis.DBVJava;

/** Carpeta del Java del curso (`npm run java` la prepara). */
export const JAVA = join(RAIZ, 'src-tauri/recursos/java');
export const COMPROBAR = { ruta: 'Comprobar.java', texto: readFileSync(join(RAIZ, 'curso/comun/java/Comprobar.java'), 'utf8') };
const ejecutable = (nombre) => join(JAVA, 'bin', process.platform === 'win32' ? `${nombre}.exe` : nombre);
export const hayJava = () => existsSync(ejecutable('java'));

function lanzar(programa, args, { cwd, entrada = '', esperaMs }) {
  return new Promise((listo) => {
    const p = spawn(programa, args, { cwd, env: { PATH: process.env.PATH, SystemRoot: process.env.SystemRoot, TMPDIR: tmpdir() } });
    let stdout = '';
    let stderr = '';
    let agotado = false;
    const reloj = setTimeout(() => { agotado = true; p.kill('SIGKILL'); }, esperaMs);
    p.stdout.setEncoding('utf8').on('data', (d) => { if (stdout.length < 200_000) stdout += d; });
    p.stderr.setEncoding('utf8').on('data', (d) => { if (stderr.length < 200_000) stderr += d; });
    p.on('error', (e) => { stderr += e.message; });
    p.on('close', (codigo) => { clearTimeout(reloj); listo({ codigo, stdout, stderr, agotado }); });
    p.stdin.on('error', () => {});
    p.stdin.end(entrada);
  });
}

/**
 * Compila un programa (texto o lista de textos que se juntan) y lo ejecuta si compila.
 * @param {string[]} partes  programas en el formato del curso; si un fichero se repite, gana el último
 * @returns {Promise<{compila: boolean, exito: boolean, stdout: string, stderr: string, agotado: boolean}>}
 */
export async function probar(partes, { main, entrada = '', esperaMs = 15_000, soloCompilar = false } = {}) {
  const ficheros = new Map(partes.flatMap((p) => separar(p)).map((f) => [f.ruta, f.texto]));
  if ([...ficheros.values()].some((t) => t.includes('Comprobar.')) && !ficheros.has(COMPROBAR.ruta)) ficheros.set(COMPROBAR.ruta, COMPROBAR.texto);
  const dir = mkdtempSync(join(tmpdir(), 'curso-java-'));
  let resultado;
  try {
    const trabajo = join(dir, 'trabajo');
    const fuentes = join(dir, 'fuentes');
    mkdirSync(trabajo);
    mkdirSync(fuentes);
    for (const [ruta, texto] of ficheros) {
      const destino = join(esJava(ruta) ? fuentes : trabajo, ruta);
      mkdirSync(dirname(destino), { recursive: true });
      writeFileSync(destino, texto);
    }
    const codigos = [...ficheros.keys()].filter(esJava);
    const javac = await lanzar(ejecutable('javac'), ['-J-Dstdout.encoding=UTF-8', '-J-Dstderr.encoding=UTF-8', '-J-Duser.language=en', '-J-XX:TieredStopAtLevel=1', '-encoding', 'UTF-8', '-proc:none', '-implicit:none', '-Xlint:-options', '-d', '../clases', ...codigos], { cwd: fuentes, esperaMs: 60_000 });
    const clase = main ?? principal([...ficheros].map(([ruta, texto]) => ({ ruta, texto })));
    if (javac.codigo !== 0) resultado = { compila: false, exito: false, stdout: '', stderr: javac.stderr, agotado: javac.agotado };
    else if (soloCompilar) resultado = { compila: true, exito: true, stdout: '', stderr: '', agotado: false };
    else if (!clase) resultado = { compila: true, exito: false, stdout: '', stderr: 'no hay ninguna clase con main', agotado: false };
    else {
      const java = await lanzar(ejecutable('java'), ['-Dstdout.encoding=UTF-8', '-Dstderr.encoding=UTF-8', '-Dstdin.encoding=UTF-8', '-Duser.language=en', '-Duser.country=US', '-XX:TieredStopAtLevel=1', '-Xmx256m', '-cp', '../clases', clase], { cwd: trabajo, entrada, esperaMs });
      const creados = readdirSync(trabajo).map((ruta) => ({ ruta, texto: readFileSync(join(trabajo, ruta), 'utf8') })).filter((f) => ficheros.get(f.ruta) !== f.texto);
      resultado = { compila: true, exito: java.codigo === 0, stdout: java.stdout, stderr: java.stderr, agotado: java.agotado, creados };
    }
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
  return resultado;
}
