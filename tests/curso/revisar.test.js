// =============================================================================
// dbv-java-course — Tests de la revisión del contenido
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-02, REQ-03

import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';
import { comprobarConceptos, conceptosDe } from '../../scripts/curso/conceptos.mjs';
import { referencias, revisar } from '../../scripts/curso/revisar.mjs';

let base;
afterEach(() => { if (base) rmSync(base, { recursive: true, force: true }); base = null; });

function curso(capitulos, estados) {
  base = mkdtempSync(join(tmpdir(), 'rev-'));
  const raiz = join(base, 'curso'); const salida = join(base, 'salida');
  mkdirSync(join(raiz, 'comun'), { recursive: true });
  for (const [id, numero, cuerpo] of capitulos) {
    mkdirSync(join(raiz, 'es/capitulos', id), { recursive: true });
    writeFileSync(join(raiz, 'es/capitulos', id, 'capitulo.typ'), `#capitulo("${id}", "T", numero: ${numero})\n${cuerpo}`);
    mkdirSync(join(salida, 'es', id), { recursive: true });
    writeFileSync(join(salida, 'es', id, 'manifest.json'), JSON.stringify({ id, numero, ensena: [], necesita: [], adelanta: [], bloques: [] }));
  }
  if (estados) writeFileSync(join(raiz, 'estado.json'), JSON.stringify(estados));
  return { raiz, salida };
}

describe('revisar', () => {
  it('las referencias apuntan a capítulos que existen', () => {
    expect(referencias('Mira el capítulo 4 y los capítulos 5 y 15; Capítulo 7.')).toEqual([4, 5, 15, 7]);
    expect(revisar(curso([['a', 1, 'Ver el capítulo 2.'], ['b', 2, '']])).ok).toBe(true);
    expect(revisar(curso([['a', 1, 'Ver el capítulo 9.']])).error).toContain('capítulo 9');
  });

  it('un estado desconocido es un error; la nota del profe no se exige', () => {
    expect(revisar(curso([['a', 1, '']], { a: 'listo' })).ok).toBe(false);
    expect(revisar(curso([['a', 1, 'x']], { a: 'publicado' })).ok).toBe(true);
  });
});

describe('conceptos (REQ-02)', () => {
  it.each([
    ['for (int i = 0; i < 3; i++) { }', ['for', 'operadores', 'variables']],
    ['for (String s : nombres) { }', ['for-each']],
    ['switch (d) { case 1 -> x(); default -> y(); }', ['switch']],
    ['lista.forEach(p -> p.x());', ['lambdas']],
    ['// if (x) while\nString s = "new Paciente()";', ['variables']],
    ['Paciente p = new Paciente("Ana");', ['objetos']],
  ])('%s', (codigo, esperado) => expect(conceptosDe(codigo).sort()).toEqual([...esperado].sort()));

  const cap = (numero, mas) => ({ id: `c${numero}`, numero, ensena: [], necesita: [], adelanta: [], bloques: [], ...mas });
  const con = (codigo) => ({ bloques: [{ tipo: 'teoria', codigos: [{ id: 'x', codigo }] }] });

  it('avisa de lo que se usa antes de explicarse, salvo lo que el capítulo adelanta', () => {
    expect(comprobarConceptos([cap(1, con('while (a) { }')), cap(2, { ensena: ['while'] })])).toEqual(['c1/x: usa while antes de explicarlo']);
    expect(comprobarConceptos([cap(1, { ...con('while (a) { }'), adelanta: ['while'] })])).toEqual([]);
    expect(comprobarConceptos([cap(2, con('while (a) { }')), cap(1, { ensena: ['while'] })])).toEqual([]);
  });

  it('avisa de lo que se necesita sin que nadie lo enseñe y de las palabras inventadas', () => {
    expect(comprobarConceptos([cap(1, { necesita: ['if'] })]).join()).toContain('necesita if');
    expect(comprobarConceptos([cap(1, { ensena: ['magia'] })]).join()).toContain('magia');
  });
});
