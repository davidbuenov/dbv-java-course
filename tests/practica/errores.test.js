// =============================================================================
// dbv-java-course — Tests de los errores explicados
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-12

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it, vi } from 'vitest';
import '../../src/lenguaje/java.js';
import '../../src/lenguaje/errores.js';

new Function('window', 'document', readFileSync(resolve(process.cwd(), 'src/practica/errores.js'), 'utf8'))(window, document);
const { analizar, panel } = window.DBVErrores;
const t = (clave, vars = {}) => Object.values(vars).reduce((x, v) => `${x}|${v}`, clave);
const varios = (n) => Array.from({ length: n }, (_, i) => `A.java:${i + 1}: error: ';' expected\n`).join('');

describe('panel de errores', () => {
  it('con muchos enseña tres y el resto a petición, con el foco en el cuarto', () => {
    const p = panel({ t, irA: vi.fn(), abrirCapitulo: vi.fn() });
    document.body.replaceChildren(p.nodo);
    p.mostrar(analizar({ noCompila: true, error: varios(5) }, [{ ruta: 'A.java' }]));
    expect(p.nodo.querySelectorAll('li')).toHaveLength(3);
    [...p.nodo.querySelectorAll('button')].at(-1).click();
    expect(p.nodo.querySelectorAll('li')).toHaveLength(5);
    expect(document.activeElement.closest('li')).toBe(p.nodo.querySelectorAll('li')[3]);
    p.ocultar();
    expect(p.nodo.classList.contains('hidden')).toBe(true);
  });

  it('un mensaje fuera del catálogo se enseña tal cual, como texto', () => {
    const p = panel({ t, irA: vi.fn(), abrirCapitulo: vi.fn() });
    p.mostrar(analizar({ noCompila: true, error: 'A.java:1: error: <b>raro</b>\n' }, [{ ruta: 'A.java' }]));
    expect(p.nodo.textContent).toContain('<b>raro</b>');
    expect(p.nodo.querySelector('b')).toBeNull();
  });

  it('un programa que termina bien no deja errores', () => {
    expect(analizar({ noCompila: false, error: '' }, [])).toEqual([]);
  });
});
