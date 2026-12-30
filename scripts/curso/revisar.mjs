// =============================================================================
// dbv-java-course — Revisión del contenido: referencias entre capítulos y orden de lo que se explica
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: node scripts/curso/revisar.mjs [--raiz curso] [--salida src/curso]
//
// Comprueba, para cada idioma, que toda referencia «capítulo N» apunta a un capítulo que existe y que ningún capítulo usa
// algo que aún no se ha explicado (conceptos.mjs). Que la revisión la haya hecho una persona no se puede comprobar con un
// script: el estado de cada capítulo lo cambia el autor en `curso/estado.json`.
//
// @spec REQ-02, REQ-03

import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { comprobarConceptos } from './conceptos.mjs';
import { leerEstados } from './construir.mjs';

const ok = (value) => ({ ok: true, value });
const err = (error) => ({ ok: false, error });

/** Números que aparecen tras «capítulo(s)» («capítulos 5 y 15» da 5 y 15). */
export function referencias(texto) {
  return [...texto.matchAll(/[Cc]ap[ií]tulos?\s+(\d+)(?:\s+y\s+(\d+))?/g)].flatMap((m) => [Number(m[1]), ...(m[2] ? [Number(m[2])] : [])]);
}

export function revisar({ raiz, salida }) {
  const estados = leerEstados(raiz);
  const problemas = estados.ok ? [] : [estados.error];
  for (const idioma of readdirSync(raiz, { withFileTypes: true }).filter((d) => d.isDirectory() && d.name !== 'comun').map((d) => d.name)) {
    const base = join(raiz, idioma, 'capitulos');
    const datos = (existsSync(base) ? readdirSync(base).sort() : []).map((dir) => {
      const texto = readFileSync(join(base, dir, 'capitulo.typ'), 'utf8');
      return { dir, texto, id: /#capitulo\(\s*"([^"]+)"/.exec(texto)?.[1] ?? dir, numero: Number(/numero:\s*(\d+)/.exec(texto)?.[1] ?? NaN) };
    });
    const numeros = new Set(datos.map((d) => d.numero));
    for (const d of datos) {
      for (const n of new Set(referencias(d.texto))) if (!numeros.has(n)) problemas.push(`${idioma}/${d.dir}: referencia a «capítulo ${n}», que no existe`);
    }
    const manifiestos = datos.map((d) => join(salida, idioma, d.id, 'manifest.json'));
    const faltan = manifiestos.filter((m) => !existsSync(m));
    if (faltan.length) problemas.push(`faltan ${faltan.length} capítulo(s) por construir: ejecuta antes «npm run curso»`);
    else problemas.push(...comprobarConceptos(manifiestos.map((m) => JSON.parse(readFileSync(m, 'utf8')))).map((p) => `${idioma}/${p}`));
  }
  return problemas.length ? err(problemas.join('\n')) : ok(null);
}

function principal(argv) {
  const opcion = (nombre, defecto) => (argv.includes(nombre) ? argv[argv.indexOf(nombre) + 1] : defecto);
  const hecho = revisar({ raiz: resolve(opcion('--raiz', 'curso')), salida: resolve(opcion('--salida', 'src/curso')) });
  console.log(hecho.ok ? 'revisar: referencias y orden correctos' : `revisar: problemas\n${hecho.error}`);
  return hecho.ok ? 0 : 1;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) process.exitCode = principal(process.argv.slice(2));
