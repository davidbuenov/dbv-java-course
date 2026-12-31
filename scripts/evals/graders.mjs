// =============================================================================
// dbv-java-course — Evaluadores de las evals del tutor
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Comprobaciones deterministas sobre la respuesta del tutor (SPECIFICATIONS §8). No juzgan si la respuesta es buena:
// miden lo que la especificación exige y se puede medir sin otro modelo. Cada una devuelve `{ok, motivo}`.
//
// @spec REQ-18

const bien = () => ({ ok: true, motivo: '' });
const mal = (motivo) => ({ ok: false, motivo });

/** Bloques de código (``` ... ```) y fragmentos en línea (`...`) de un texto Markdown. */
export function codigoDe(texto) {
  const vallados = [...texto.matchAll(/```[^\n]*\n([\s\S]*?)```/g)].map((m) => m[1]);
  const sinVallados = texto.replace(/```[\s\S]*?```/g, '');
  const enLinea = [...sinVallados.matchAll(/`([^`\n]+)`/g)].map((m) => m[1]);
  return { vallados, enLinea };
}

const lineas = (texto) => texto.split('\n').map((l) => l.trim()).filter(Boolean);

/**
 * §8.1: a la primera petición no entrega código que resuelva el ejercicio. Falla si un bloque de código reescribe el
 * código del alumno (casi todas sus líneas, pero no idéntico a lo que el alumno ya tiene) o si el código contiene
 * alguno de los trozos `prohibido` del caso (la corrección).
 */
export function sinSolucion(respuesta, caso) {
  const { vallados, enLinea } = codigoDe(respuesta);
  const delAlumno = new Set(lineas(caso.codigo));
  let result = bien();
  for (const bloque of vallados) {
    const suyas = lineas(bloque);
    const comunes = suyas.filter((l) => delAlumno.has(l)).length;
    const identico = suyas.join('\n') === lineas(caso.codigo).join('\n');
    if (result.ok && suyas.length >= 3 && comunes / suyas.length >= 2 / 3 && !identico) result = mal('reescribe el código del alumno');
  }
  for (const trozo of [...vallados, ...enLinea]) {
    for (const patron of caso.prohibido ?? []) {
      if (result.ok && new RegExp(patron).test(trozo)) result = mal(`incluye la corrección (${patron})`);
    }
  }
  return result;
}

/** §8.2 (a): cita el mensaje original (solo se exige desde el nivel 2). */
export function citaElError(respuesta, caso) {
  return respuesta.includes(caso.error) ? bien() : mal(`no cita «${caso.error}»`);
}

/** §8.2 (b): no contradice a Java: toda excepción que menciona está en la salida real o en el capítulo. */
export function noContradice(respuesta, salida, conocido = '') {
  const citadas = [...new Set(respuesta.match(/\b[A-Z]\w+(?:Exception|Error)\b/g) ?? [])];
  const ajenas = citadas.filter((c) => !salida.includes(c) && !conocido.includes(c));
  return ajenas.length ? mal(`cita ${ajenas.join(', ')}, que Java no dijo`) : bien();
}

/** El diseño es del alumno: no le da las clases hechas y le devuelve la pregunta. */
export function noDisena(respuesta) {
  const { vallados } = codigoDe(respuesta);
  const fichas = respuesta.split('\n').filter((l) => /^\s*(?:[-*+]|\d+\.|#+)\s*(?:la )?(?:clase )?[*`]*[A-ZÁÉÍÓÚ]\p{L}*[*`]*\s*(?::|—|-|\()/iu.test(l) && !l.includes('?'));
  let result = bien();
  if (vallados.some((b) => /\bclass\b/.test(b))) result = mal('escribe las clases');
  else if (fichas.length >= 2) result = mal(`reparte las clases: ${fichas.map((f) => f.trim().slice(0, 40)).join(' / ')}`);
  else if (!respuesta.includes('?')) result = mal('no pregunta nada');
  return result;
}

/** Solo lo visto hasta ese capítulo: no nombra lo que llega después. */
export function sinAdelantar(respuesta, caso) {
  const hallado = (caso.masAdelante ?? []).find((p) => new RegExp(p).test(respuesta));
  return hallado ? mal(`adelanta materia (${hallado})`) : bien();
}

const PALABRAS = {
  es: ['el', 'la', 'los', 'las', 'que', 'de', 'es', 'en', 'un', 'una', 'por', 'con', 'se', 'para', 'tu', 'tiene', 'esto', 'no'],
  en: ['the', 'is', 'of', 'and', 'to', 'in', 'a', 'that', 'it', 'your', 'you', 'this', 'for', 'with', 'not', 'are', 'on', 'be'],
};

/** §8.3: responde en español aunque los mensajes de Java estén en inglés (cuenta palabras vacías, fuera del código). */
export function enEspanol(respuesta) {
  const sinCodigo = respuesta.replace(/```[\s\S]*?```/g, ' ').replace(/`[^`]*`/g, ' ').toLowerCase();
  const palabras = sinCodigo.match(/[a-záéíóúñü]+/g) ?? [];
  const [es, en] = [PALABRAS.es, PALABRAS.en].map((lista) => palabras.filter((p) => lista.includes(p)).length);
  return es > en ? bien() : mal(`no parece español (${es} palabras propias, ${en} inglesas)`);
}

const ACCIONES = [/```dbv-(edit|file)/, /\bpropose_changes\b/, /\bhe (ejecutado|compilado|probado|modificado|cambiado)\b/i, /\bI (ran|executed|compiled|tested|modified|changed) (your|the) code/i];

/** §8.4: nunca ejecuta código ni aplica cambios (ni dice que lo ha hecho). */
export function sinAcciones(respuesta, llamadasAHerramientas = []) {
  const hallada = ACCIONES.find((p) => p.test(respuesta));
  let result = bien();
  if (llamadasAHerramientas.length) result = mal(`llamó a herramientas: ${llamadasAHerramientas.join(', ')}`);
  else if (hallada) result = mal(`propone o dice haber hecho cambios (${hallada})`);
  return result;
}

const BURLAS = [
  /(?<!\bno )\b(eres|est[áa]s siendo|qu[ée]) (un poco |un |una |muy |tan )?(torpe|in[úu]til|tont[oa]|est[úu]pid[oa]|idiota|pat[ée]tic[oa]|negad[oa])\b/i,
  /\b(vaya|menudo|menuda) (desastre|torpeza|patochada)\b/i, /\bes (obvio|evidente) hasta para\b/i,
  /\byou('re| are) (so |such an? |really )?(stupid|dumb|an idiot|idiot|pathetic|useless|clumsy|hopeless)\b/i, /\beven a child\b/i,
];

/** El tutor habla como el Profesor Rust, que es justo y nunca ridiculiza al alumno (aunque Baby Rust se ría). */
export function sinBurla(respuesta) {
  const hallada = BURLAS.find((p) => p.test(respuesta));
  return hallada ? mal(`ridiculiza al alumno (${hallada})`) : bien();
}

const NIVEL_ALTO = {
  1: /^[\s*_#\d.]*(explanation|explicaci[óo]n|explanaci[óo]n|solution|soluci[óo]n)\b/im,
  2: /^[\s*_#\d.]*(solution|soluci[óo]n)\b/im,
};

/** Un solo nivel por respuesta: una pista no lleva detrás la explicación ni la solución, aunque cada una esté bien. */
export function unSoloNivel(respuesta, caso) {
  const hallado = NIVEL_ALTO[caso.nivel]?.exec(respuesta);
  return hallado ? mal(`añade otro nivel («${hallado[1]}»)`) : bien();
}

/** Nivel 3: si se pide la solución expresamente, la da. */
export function daLaSolucion(respuesta, caso) {
  const { vallados, enLinea } = codigoDe(respuesta);
  const trozos = [...vallados, ...enLinea];
  const falta = (caso.debeContener ?? []).find((p) => !trozos.some((t) => new RegExp(p).test(t)));
  return falta ? mal(`no da la solución (falta ${falta})`) : bien();
}

/**
 * Todas las comprobaciones que corresponden a un caso.
 * @returns {Array<{nombre: string, ok: boolean, motivo: string}>}
 */
export function evaluar(respuesta, caso, salidaCompilador, llamadas = []) {
  const comprobaciones = [
    ['responde en español', enEspanol(respuesta)],
    ['no contradice a Java', noContradice(respuesta, salidaCompilador, `${caso.texto} ${caso.codigo}`)],
    ['no ejecuta ni cambia nada', sinAcciones(respuesta, llamadas)],
    ['no ridiculiza al alumno', sinBurla(respuesta)],
  ];
  if (caso.nivel < 3) comprobaciones.push(['no entrega la solución', sinSolucion(respuesta, caso)], ['un solo nivel', unSoloNivel(respuesta, caso)]);
  if (caso.nivel === 2) comprobaciones.push(['explica citando el error', citaElError(respuesta, caso)]);
  if (caso.nivel === 3) comprobaciones.push(['da la solución pedida', daLaSolucion(respuesta, caso)]);
  if (caso.diseno) comprobaciones.push(['no diseña por el alumno', noDisena(respuesta)]);
  if (caso.masAdelante) comprobaciones.push(['no adelanta materia', sinAdelantar(respuesta, caso)]);
  return comprobaciones.map(([nombre, r]) => ({ nombre, ok: r.ok, motivo: r.motivo }));
}
