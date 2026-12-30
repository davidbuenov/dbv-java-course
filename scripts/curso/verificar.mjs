// =============================================================================
// dbv-java-course — Verificador: lo que afirma el curso, comprobado con Java
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: node scripts/curso/verificar.mjs [--salida src/curso] [--solo <capitulo>] [--sin-cache]
//
// Lee los manifiestos que deja `npm run curso` y comprueba, con el Java que lleva la app:
//   - ejercicio y «arreglar»: la solución pasa las pruebas y el código inicial no.
//   - predecir y señalar: coinciden con lo que dicen `javac` y el programa.
//   - romper: la prueba de referencia falla con el código de la IA y pasa con el correcto; la de partida no lo consigue.
//   - «¿Te fías de la IA?»: su código pasa la prueba fácil y no las del curso; solo el arreglo bueno las pasa.
//   - modelar y repartir: cada opción tiene su consecuencia escrita.
//   - código `ejecutable` de la teoría: compila, termina como se dice e imprime lo que se enseña.
//   - todo error de compilación o excepción que el curso provoca tiene su explicación en español.
// Los resultados se guardan: solo se repite lo que cambia.
//
// @spec REQ-12, REQ-13, REQ-14, REQ-15, REQ-16

import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { availableParallelism } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import '../../src/lenguaje/java.js';
import '../../src/lenguaje/errores.js';
import { COMPROBAR, hayJava, JAVA, probar } from './java.mjs';

const ok = (value) => ({ ok: true, value });
const err = (error) => ({ ok: false, error });
const { separar, leerErrores } = globalThis.DBVJava;
const { explicarCompilacion, explicarExcepcion, leerExcepcion } = globalThis.DBVErroresJava;

export const normalizar = (texto) => String(texto).replace(/\r\n/g, '\n').split('\n').map((l) => l.trimEnd()).join('\n').trim();
const corto = (r) => normalizar(`${r.stdout}\n${r.stderr}`).slice(0, 900);

/** Línea del texto completo en la que cae el primer error de `javac`, o `null`. */
export function lineaDelPrimerError(codigo, stderr) {
  const primero = leerErrores(stderr)[0];
  const fichero = separar(codigo).find((f) => f.ruta === primero?.ruta);
  return fichero ? fichero.desde + primero.linea - 1 : null;
}

/** Mensajes de error sin explicación en el catálogo (src/lenguaje/errores.js). */
function sinExplicar(r, codigo) {
  let faltan = [];
  if (!r.compila) faltan = leerErrores(r.stderr).filter((e) => !explicarCompilacion(e.mensaje)).map((e) => e.mensaje);
  else if (!r.exito) {
    const parada = leerExcepcion(r.stderr, separar(codigo));
    if (parada && !explicarExcepcion(parada.tipo)) faltan = [parada.tipo];
  }
  return faltan.map((m) => `error sin explicación en el catálogo: «${m}»`);
}

/** Sustituye las líneas `desde..hasta` (desde 1) de un texto. */
export function cambiarLineas(texto, [desde, hasta], nuevo) {
  const lineas = texto.split('\n');
  lineas.splice(desde - 1, hasta - desde + 1, ...(nuevo === '' ? [] : nuevo.split('\n')));
  return lineas.join('\n');
}

const COMPROBADORES = {
  async ejercicio(b, probarCon) {
    const [bien, inicial] = await Promise.all([probarCon([b.solucion, b.tests], 'Pruebas'), probarCon([b.inicial, b.tests], 'Pruebas')]);
    return [
      ...(bien.exito ? [] : [`la solución no pasa las pruebas\n${corto(bien)}`]),
      ...(inicial.exito ? ['el código inicial ya pasa las pruebas: no hay nada que resolver'] : sinExplicar(inicial, b.inicial)),
    ];
  },
  async predecir(b, probarCon) {
    const r = await probarCon([b.codigo]);
    const problemas = r.exito ? [] : sinExplicar(r, b.codigo);
    if ('compila' in b.respuesta && r.compila !== b.respuesta.compila) problemas.push(`dice que ${b.respuesta.compila ? '' : 'no '}compila y es al revés\n${corto(r)}`);
    if ('imprime' in b.respuesta && !r.exito) problemas.push(`el programa no termina bien\n${corto(r)}`);
    else if ('imprime' in b.respuesta && normalizar(r.stdout) !== normalizar(b.respuesta.imprime)) problemas.push(`imprime «${normalizar(r.stdout)}» y el curso dice «${normalizar(b.respuesta.imprime)}»`);
    return problemas;
  },
  async senalar(b, probarCon) {
    const r = await probarCon([b.codigo]);
    const linea = r.compila ? null : lineaDelPrimerError(b.codigo, r.stderr);
    const problemas = r.compila ? ['el código compila: no hay línea que señalar'] : sinExplicar(r, b.codigo);
    if (!r.compila && linea !== b.respuesta.linea) problemas.push(`javac señala la línea ${linea} y el curso dice ${b.respuesta.linea}\n${corto(r)}`);
    return problemas;
  },
  async romper(b, probarCon) {
    const [iaCae, bienPasa, partidaIA, partidaBien] = await Promise.all([[b.ia, b.prueba], [b.solucion, b.prueba], [b.ia, b.inicial], [b.solucion, b.inicial]].map((p) => probarCon(p, 'MiPrueba')));
    return [
      ...(iaCae.compila && !iaCae.exito ? [] : [`la prueba de referencia no delata al código de la IA\n${corto(iaCae)}`]),
      ...(bienPasa.exito ? [] : [`la prueba de referencia falla con el código correcto\n${corto(bienPasa)}`]),
      ...(partidaIA.compila && partidaBien.compila ? [] : [`la prueba de partida no compila\n${corto(partidaIA)}`]),
      ...(!partidaIA.exito && partidaBien.exito ? ['la prueba de partida ya delata a la IA: no hay nada que hacer'] : []),
    ];
  },
  async fias(b, probarCon) {
    const conFallo = Boolean(b.arreglos?.length);
    const [facil, ia, bien, bienFacil] = await Promise.all([[b.ia, b.facil], [b.ia, b.tests], [b.solucion, b.tests], [b.solucion, b.facil]].map((p) => probarCon(p, 'Pruebas')));
    const arreglos = await Promise.all((b.arreglos ?? []).map((a) => probarCon([cambiarLineas(b.ia, b.lineas, a.texto), b.tests], 'Pruebas')));
    return [
      ...(facil.exito ? [] : [`el código de la IA no pasa ni la prueba fácil\n${corto(facil)}`]),
      ...(ia.exito === conFallo ? [conFallo ? 'el código de la IA pasa las pruebas del curso: no hay fallo' : `el código de la IA debería ser correcto\n${corto(ia)}`] : []),
      ...(bien.exito && bienFacil.exito ? [] : [`la solución no pasa las pruebas\n${corto(bien)}`]),
      ...(conFallo && b.arreglos.filter((a) => a.bien).length !== 1 ? ['tiene que haber exactamente un arreglo bueno'] : []),
      ...arreglos.flatMap((r, i) => (r.exito === Boolean(b.arreglos[i].bien) ? [] : [`el arreglo ${i + 1} ${r.exito ? 'pasa' : 'no pasa'} las pruebas y se dice lo contrario\n${corto(r)}`])),
    ];
  },
  async clasificar(b) {
    const { opciones = [], piezas = [] } = b;
    return [
      ...(opciones.length > 1 && piezas.length > 1 ? [] : ['faltan opciones o piezas']),
      ...piezas.flatMap((p) => [
        ...(p.acepta?.length && p.acepta.every((a) => opciones.includes(a)) ? [] : [`«${p.texto}»: lo que acepta no está entre las opciones`]),
        ...opciones.filter((o) => !p.porque?.[o]).map((o) => `«${p.texto}»: falta la consecuencia de elegir «${o}»`),
      ]),
    ];
  },
};

/** Problemas de un reto o ejercicio del manifiesto (lista vacía si todo cuadra). */
export async function verificarBloque(bloque, probarCon) {
  const { modalidad } = bloque;
  let clase = modalidad;
  if (bloque.tipo === 'ejercicio' || modalidad === 'arreglar') clase = 'ejercicio';
  else if (modalidad === 'modelar' || modalidad === 'repartir') clase = 'clasificar';
  const problemas = COMPROBADORES[clase] && (bloque.respuesta || !['predecir', 'senalar'].includes(clase)) ? await COMPROBADORES[clase](bloque, probarCon) : [];
  if (['predecir', 'senalar'].includes(clase) && !bloque.respuesta) problemas.push('falta la respuesta');
  return problemas.map((p) => `${bloque.id}: ${p}`);
}

/** Problemas de un código de la teoría que se ofrece para ejecutar. @spec REQ-04 */
export async function verificarCodigo(codigo, probarCon) {
  const problemas = [];
  if (codigo.ejecutable) {
    const r = await probarCon([codigo.codigo], undefined, codigo.entrada);
    if (!r.compila) problemas.push(`no compila\n${corto(r)}`);
    else if (r.exito === Boolean(codigo.falla)) problemas.push(`${r.exito ? 'termina bien y se dice que falla' : 'termina con error'}\n${corto(r)}`);
    if (codigo.falla) problemas.push(...sinExplicar(r, codigo.codigo));
    if (codigo.salida !== undefined && r.compila && normalizar(r.stdout) !== normalizar(codigo.salida)) problemas.push(`imprime «${normalizar(r.stdout)}» y el curso enseña «${normalizar(codigo.salida)}»`);
  }
  return problemas.map((p) => `${codigo.id}: ${p}`);
}

const CACHE = resolve(fileURLToPath(import.meta.url), '../../../node_modules/.cache/dbv-verificar.json');

/** `probar` que recuerda lo ya ejecutado y no lanza más de unos pocos Java a la vez. */
export function probador({ cache = {}, simultaneos = Math.max(2, Math.min(8, availableParallelism() - 3)), ejecutar = probar } = {}) {
  const usados = {};
  const espera = [];
  let libres = simultaneos;
  const base = createHash('sha256').update(existsSync(join(JAVA, 'release')) ? readFileSync(join(JAVA, 'release')) : '').update(COMPROBAR.texto).digest('hex');
  async function probarCon(partes, main, entrada) {
    const clave = createHash('sha256').update(JSON.stringify([base, partes, main, entrada])).digest('hex').slice(0, 24);
    if (!cache[clave]) {
      if (libres === 0) await new Promise((sigue) => espera.push(sigue));
      else libres -= 1;
      try {
        const r = await ejecutar(partes, { main, entrada });
        if (!r.agotado) cache[clave] = r;
        else return r; // un tiempo agotado puede ser del equipo y no del programa: no se recuerda
      } finally {
        if (espera.length) espera.shift()();
        else libres += 1;
      }
    }
    usados[clave] = cache[clave];
    return cache[clave];
  }
  return { probarCon, usados };
}

/** Verifica todos los capítulos construidos. */
export async function verificar({ salida, solo = null, conCache = true }) {
  let result = err(`no existe ${join(salida, 'indice.json')}: ejecuta antes «npm run curso»`);
  if (!hayJava()) result = err('no está el Java del curso: ejecuta antes «npm run java»');
  else if (existsSync(join(salida, 'indice.json'))) {
    const { idiomas } = JSON.parse(readFileSync(join(salida, 'indice.json'), 'utf8'));
    const { probarCon, usados } = probador({ cache: conCache && existsSync(CACHE) ? JSON.parse(readFileSync(CACHE, 'utf8')) : {} });
    const tareas = Object.entries(idiomas).flatMap(([idioma, capitulos]) => capitulos.filter((c) => !solo || c.id === solo).flatMap((c) => {
      const { bloques } = JSON.parse(readFileSync(join(salida, idioma, c.id, 'manifest.json'), 'utf8'));
      const sitio = `[${idioma}/${c.id}]`;
      return [
        ...bloques.filter((b) => (b.tipo === 'ejercicio' || b.tipo === 'reto') && b.modalidad !== 'explicar').map((b) => ({ sitio, hacer: () => verificarBloque(b, probarCon) })),
        ...bloques.flatMap((b) => b.codigos ?? []).filter((x) => x.ejecutable).map((x) => ({ sitio, hacer: () => verificarCodigo(x, probarCon) })),
      ];
    }));
    const hechas = await Promise.all(tareas.map(async ({ sitio, hacer }) => (await hacer()).map((p) => `${sitio} ${p}`)));
    if (conCache && !solo) {
      mkdirSync(resolve(CACHE, '..'), { recursive: true });
      writeFileSync(CACHE, JSON.stringify(usados));
    }
    result = ok({ problemas: hechas.flat(), comprobados: tareas.length });
  }
  return result;
}

async function principal(argv) {
  const opcion = (nombre, defecto) => (argv.includes(nombre) ? argv[argv.indexOf(nombre) + 1] : defecto);
  const hecho = await verificar({ salida: resolve(opcion('--salida', 'src/curso')), solo: opcion('--solo', null), conCache: !argv.includes('--sin-cache') });
  const problemas = hecho.ok ? hecho.value.problemas : [];
  if (!hecho.ok) console.error(`verificar: ${hecho.error}`);
  else if (problemas.length) console.error(`verificar: ${problemas.length} problema(s) en ${hecho.value.comprobados} bloque(s)\n\n${problemas.join('\n\n')}`);
  else console.log(`verificar: ${hecho.value.comprobados} bloque(s) comprobados con Java, todo correcto`);
  return hecho.ok && !problemas.length ? 0 : 1;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) process.exitCode = await principal(process.argv.slice(2));
