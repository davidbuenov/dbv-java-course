// =============================================================================
// dbv-java-course — Lo que todo capítulo del curso tiene que tener
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-01, REQ-02, REQ-03, REQ-14, REQ-15, REQ-17

import { readdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';

// Lee las fuentes Typst: no necesita Typst. Que el código dice la verdad lo comprueba `npm run verificar`.
const BASE = resolve(process.cwd(), 'curso/es/capitulos');
const capitulos = readdirSync(BASE).sort().map((dir) => {
  const texto = readFileSync(resolve(BASE, dir, 'capitulo.typ'), 'utf8');
  return { dir, texto, id: /#capitulo\(\s*"([^"]+)"/.exec(texto)?.[1], numero: Number(/numero:\s*(\d+)/.exec(texto)?.[1] ?? NaN), bloque: /bloque:\s*"([^"]+)"/.exec(texto)?.[1] };
});
const lecciones = capitulos.filter((c) => !Number.isNaN(c.numero));

describe('capítulos', () => {
  it('la carpeta lleva el número y el id, y los números son seguidos desde el 0', () => {
    for (const c of lecciones) expect(c.dir).toBe(`${String(c.numero).padStart(2, '0')}-${c.id}`);
    expect(lecciones.map((c) => c.numero)).toEqual(lecciones.map((_, i) => i));
  });

  it('cada lección tiene diálogo, resumen, algo que resolver y dice qué enseña', () => {
    for (const c of lecciones) {
      expect(c.texto, c.dir).toMatch(/#dialogo\(/);
      expect(c.texto, c.dir).toMatch(/#resumen\[/);
      expect((c.texto.match(/#(?:reto|ejercicio)\(/g) ?? []).length, c.dir).toBeGreaterThanOrEqual(3);
      expect(c.texto, c.dir).toMatch(/ensena:/);
    }
  });

  it('cada bloque del curso tiene al menos un reto «¿Te fías?» (REQ-15)', () => {
    for (const bloque of new Set(lecciones.map((c) => c.bloque))) {
      expect(lecciones.filter((c) => c.bloque === bloque).some((c) => /#reto\("[^"]+",\s*"fias"/.test(c.texto)), bloque).toBe(true);
    }
  });

  it('desde el capítulo 1, cada lección dice qué pedir a la IA y qué no todavía (REQ-17)', () => {
    for (const c of lecciones.filter((x) => x.numero > 0)) expect(c.texto, c.dir).toMatch(/#pide-ia\(\s*\[[^\]]{20,}[\s\S]*?\],\s*\[[^\]]{20,}/);
  });

  it('todos tienen su estado de revisión en estado.json: solo lo cambia el autor (REQ-03)', () => {
    const estados = JSON.parse(readFileSync(resolve(process.cwd(), 'curso/estado.json'), 'utf8'));
    expect(Object.keys(estados).sort()).toEqual(capitulos.map((c) => c.id).sort());
  });

  it('nadie firma por el autor: una nota del profe solo en capítulos que él ha revisado', () => {
    const estados = JSON.parse(readFileSync(resolve(process.cwd(), 'curso/estado.json'), 'utf8'));
    for (const c of capitulos.filter((x) => estados[x.id] === 'borrador')) expect(c.texto, c.dir).not.toMatch(/#nota-profe/);
  });
});
