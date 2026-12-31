// =============================================================================
// dbv-java-course — Vocabulario del curso: qué se enseña y cómo se reconoce en el código
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Cada capítulo declara lo que enseña y lo que necesita (`#capitulo(ensena: …, necesita: …)`) con estas palabras. Las que
// tienen patrón se buscan además en su código: si un ejemplo usa un `for` antes del capítulo de los bucles, se avisa.
// Es una red de seguridad basada en texto, no un analizador de Java: lo que no se reconoce por su forma no lleva patrón.
//
// @spec REQ-02

import '../../src/lenguaje/java.js';

const { soloCodigo } = globalThis.DBVJava;

/** palabra → patrón que la delata en el código (sin textos ni comentarios), o `null` si no se puede reconocer. */
export const CONCEPTOS = {
  'programa': /\bvoid\s+main\b/,
  'imprimir': /\bSystem\.out\b/,
  'comentarios': null,
  'errores': null,
  'variables': /\b(?:int|double|boolean|char|String|long)\s+\p{L}[\p{L}\p{N}_]*\s*[=;]/u,
  'operadores': /[^+]\+=|-=|\*=|%|\+\+|--/,
  'conversion': /\((?:int|double|char|long)\)\s*[\p{L}\p{N}(]/u,
  'teclado': /\bScanner\b|\bIO\.readln\b/,
  'if': /\bif\s*\(/,
  'logicos': /&&|\|\|/,
  'switch': /\bswitch\s*\(/,
  'while': /\bwhile\s*\(/,
  'for': /\bfor\s*\([^)]*;/,
  'break': /\bbreak\b|\bcontinue\b/,
  'metodos': /\bstatic\s+(?!void\s+main)[\p{L}<>[\],\s]+\s+[\p{Ll}][\p{L}\p{N}_]*\s*\(/u,
  'return': /\breturn\b/,
  'arrays': /\bnew\s+\p{L}+\s*\[|\p{L}\[\]\s+(?!args\b)\p{L}/u,
  'for-each': /\bfor\s*\([^;)]*:/,
  'objetos': /\bnew\s+(?!Scanner\b)\p{Lu}[\p{L}\p{N}]*\s*[(<]/u,
  'clases': /\bprivate\b/,
  'constructor': null,
  'this': /\bthis\b/,
  'referencias': null,
  'null': /\bnull\b/,
  'static': /\bstatic\s+(?:final\s+)?(?:int|double|String|boolean|long|char)\s+\p{L}[\p{L}\p{N}_]*\s*[=;]/u,
  'final': /\bfinal\b/,
  'paquetes': /^\s*package\b/m,
  'import': /^\s*import\b/m,
  'listas': /\b(?:Array)?List\s*</,
  'enum': /\benum\s+\p{L}/u,
  'record': /\brecord\s+\p{Lu}/u,
  'tostring': /(?<!\bArrays\.)\btoString\s*\(/,
  'herencia': /\bextends\b/,
  'super': /\bsuper\b/,
  'override': /@Override\b/,
  'abstract': /\babstract\b/,
  'instanceof': /\binstanceof\b/,
  'interfaces': /\binterface\b|\bimplements\b/,
  'lambdas': null,
  'excepciones': /\btry\b|\bcatch\b|\bthrow\b|\bthrows\b/,
  'equals-propio': /\bboolean\s+equals\s*\(|\bint\s+hashCode\s*\(/,
  'stringbuilder': /\bStringBuilder\b/,
  'formato': /\bString\.format\b|\.formatted\(|\bprintf\b/,
  'ficheros': /\bFiles\b|\bPath\b/,
  'conjuntos': /\b(?:Hash|Tree|LinkedHash)?Set\s*</,
  'mapas': /\b(?:Hash|Tree|LinkedHash)?Map\s*</,
  'comparar': /\bComparable\b|\bComparator\b/,
  'iteradores': /\bIterator\b/,
  'streams': /\.stream\(/,
  'ternario': /\?[^?:;<>]+:/,
  'var': /\bvar\s+\p{L}/u,
  'pruebas': /\bComprobar\./,
  'diseno': null,
  'composicion': null,
  'polimorfismo': null,
  'especificar': null,
};

/** Las palabras del vocabulario que usa un código. Una lambda se distingue del `->` de un `switch`. */
export function conceptosDe(codigo) {
  const limpio = soloCodigo(codigo);
  const hallados = Object.entries(CONCEPTOS).filter(([, patron]) => patron?.test(limpio)).map(([k]) => k);
  const sinCasos = limpio.replace(/\b(?:case\b[^;{}]*?|default\s*)->/g, ' ');
  if (/->|\b\p{L}[\p{L}\p{N}]*::/u.test(sinCasos)) hallados.push('lambdas');
  return hallados;
}

/** Todo el código que ve el alumno en un capítulo: `[{sitio, codigo}]`. Las pruebas del curso no cuentan. */
export function codigosDe(capitulo) {
  return capitulo.bloques.flatMap((b) => [
    ...(b.codigos ?? []).map((c) => ({ sitio: c.id, codigo: c.codigo })),
    ...['codigo', 'inicial', 'solucion', 'ia', 'facil'].filter((k) => b[k]).map((k) => ({ sitio: `${b.id} (${k})`, codigo: b[k] })),
    ...(b.arreglos ?? []).map((a, i) => ({ sitio: `${b.id} (arreglo ${i + 1})`, codigo: a.texto })),
  ]);
}

/**
 * Lo que se usa antes de explicarse, capítulo a capítulo y en orden. Un capítulo cuenta con lo que enseñan los
 * anteriores y él mismo; `adelanta` son las excepciones que el texto avisa.
 * @spec REQ-02
 */
export function comprobarConceptos(capitulos) {
  const sabidos = new Set();
  const problemas = [];
  for (const c of [...capitulos].filter((x) => x.numero !== null).sort((a, b) => a.numero - b.numero)) {
    const raras = [...c.ensena, ...c.necesita, ...c.adelanta].filter((k) => !(k in CONCEPTOS));
    if (raras.length) problemas.push(`${c.id}: palabras que no están en el vocabulario: ${raras.join(', ')}`);
    const faltan = c.necesita.filter((k) => !sabidos.has(k));
    if (faltan.length) problemas.push(`${c.id}: necesita ${faltan.join(', ')}, y ningún capítulo anterior lo enseña`);
    c.ensena.forEach((k) => sabidos.add(k));
    for (const { sitio, codigo } of codigosDe(c)) {
      const pronto = conceptosDe(codigo).filter((k) => !sabidos.has(k) && !c.adelanta.includes(k));
      if (pronto.length) problemas.push(`${c.id}/${sitio}: usa ${pronto.join(', ')} antes de explicarlo`);
    }
  }
  return problemas;
}
