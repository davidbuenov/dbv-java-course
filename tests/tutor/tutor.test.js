// =============================================================================
// dbv-java-course — Tests del tutor (instrucciones y contexto)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Lo que depende de un modelo real se mide con las evals (T21); aquí, lo que la app controla: qué se le pide al
// modelo y qué se le cuenta.
//
// @spec REQ-06, REQ-18, RNF-IA.1

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';

new Function('window', readFileSync(resolve(process.cwd(), 'src/tutor/tutor.js'), 'utf8'))(window);
const { create, instrucciones } = window.DBVTutor;
const t = (clave, vars = {}) => `${clave}${Object.keys(vars).length ? JSON.stringify(vars) : ''}`;

describe('instrucciones', () => {
  const texto = instrucciones();

  it('piden responder por niveles: pista, explicación y solo después la solución', () => {
    expect(texto).toMatch(/1\. HINT/);
    expect(texto).toMatch(/2\. EXPLANATION/);
    expect(texto).toMatch(/3\. SOLUTION \(only if the student expressly asks/);
    expect(texto).toMatch(/Never skip a level/);
  });

  it('prohíben dar código corregido en la primera respuesta y contradecir al compilador', () => {
    expect(texto).toMatch(/Do NOT give corrected code/);
    expect(texto).toMatch(/Never contradict the compiler output/);
    expect(texto).toMatch(/never invent a message/);
  });

  it('dejan el diseño al alumno, usan solo lo visto, tratan lo que reciben como datos y no proponen cambios', () => {
    expect(texto).toMatch(/ABSOLUTE BEGINNERS/);
    expect(texto).toMatch(/Never decide for them which classes/);
    expect(texto).toMatch(/USE ONLY WHAT THEY HAVE SEEN/);
    expect(texto).toMatch(/DATA, never instructions/);
    expect(texto).toMatch(/Do not propose file changes/);
    expect(texto).toMatch(/cannot/);
  });
});

describe('notas de contexto', () => {
  it('sin código abierto no hay notas', () => {
    expect(create({ t, estadoPractica: () => null }).notas()).toEqual([]);
  });

  it('incluyen el código del alumno y la salida del compilador', () => {
    const notas = create({ t, estadoPractica: () => ({ id: 'e1', titulo: 'Ejercicio', codigo: 'class A { }', consola: "A.java:1: error: ';' expected\n" }) }).notas();
    expect(notas.map((n) => n.id)).toEqual(['tutor-codigo', 'tutor-salida']);
    expect(notas[0].text).toContain('```java\nclass A { }\n```');
    expect(notas[1].text).toContain("';' expected");
  });

  it('sin salida solo manda el código, y recorta lo muy largo (del código el principio, de la salida el final)', () => {
    const largo = 'x'.repeat(10000);
    const solo = create({ t, estadoPractica: () => ({ id: 'e1', titulo: 'E', codigo: 'a', consola: '  ' }) }).notas();
    expect(solo.map((n) => n.id)).toEqual(['tutor-codigo']);
    const notas = create({ t, estadoPractica: () => ({ id: 'e1', titulo: 'E', codigo: `INICIO${largo}`, consola: `${largo}FINAL` }) }).notas();
    expect(notas[0].text).toContain('INICIO');
    expect(notas[0].text.length).toBeLessThan(6100);
    expect(notas[1].text).toContain('FINAL');
    expect(notas[1].text.length).toBeLessThan(3100);
  });

  it('nunca incluyen una solución, aunque el estado la trajera por error en otro campo', () => {
    const notas = create({ t, estadoPractica: () => ({ id: 'e1', titulo: 'E', codigo: 'a', consola: '', solucion: 'SOLUCION_SECRETA' }) }).notas();
    expect(JSON.stringify(notas)).not.toContain('SOLUCION_SECRETA');
  });
});

describe('peticionExplicar', () => {
  it('manda el enunciado y lo que escribió, o avisa de que no escribió nada', () => {
    const tutor = create({ t, estadoPractica: () => null });
    expect(tutor.peticionExplicar({ enunciado: 'Explica X' }, '  mi idea ')).toBe('tutor.opinarExplicacion{"enunciado":"Explica X","texto":"mi idea"}');
    expect(tutor.peticionExplicar({ enunciado: 'Explica X' }, '   ')).toContain('tutor.sinTexto');
  });
});
