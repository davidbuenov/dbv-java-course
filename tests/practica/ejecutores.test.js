// =============================================================================
// dbv-java-course — Tests del ejecutor local (lado de la ventana)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-08, REQ-10, REQ-11

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it, vi } from 'vitest';

new Function('window', readFileSync(resolve(process.cwd(), 'src/practica/ejecutores.js'), 'utf8'))(window);
const { local, traducirResultado } = window.DBVEjecutores;
const t = (clave, vars = {}) => Object.values(vars).reduce((x, v) => `${x}|${v}`, clave);
const crudo = (mas) => ({ success: true, phase: 'run', stdout: '', stderr: '', exitCode: 0, timedOut: false, cancelled: false, truncated: false, limitSecs: 10, live: false, files: [], ...mas });

describe('traducirResultado', () => {
  it('entiende lo que manda Rust de verdad (el mismo JSON que comprueba runner_tests.rs)', () => {
    const deRust = JSON.parse(readFileSync(resolve(process.cwd(), 'tests/contrato/no-compila.json'), 'utf8'));
    expect(traducirResultado(deRust, t)).toMatchObject({ exito: false, noCompila: true, error: "Main.java:4: error: ';' expected\n", ficheros: [{ ruta: 'notas.txt', texto: 'hola' }] });
  });

  it('distingue no compilar, pasarse de tiempo y terminar con error', () => {
    expect(traducirResultado(crudo(), t)).toMatchObject({ exito: true, noCompila: false, detalle: '' });
    expect(traducirResultado(crudo({ success: false, phase: 'compile', stderr: 'x' }), t)).toMatchObject({ noCompila: true, detalle: '' });
    expect(traducirResultado(crudo({ success: false, timedOut: true, exitCode: null }), t)).toMatchObject({ noCompila: false, detalle: 'practica.tiempoAgotado|10' });
    expect(traducirResultado(crudo({ success: false, exitCode: 1, truncated: true }), t).detalle).toBe('practica.salidaRecortada\npractica.codigoSalida|1');
  });
});

describe('local', () => {
  it('manda los ficheros a Rust, sin nada de más, y escucha la salida solo mientras corre', async () => {
    const dejar = vi.fn();
    const invoke = vi.fn(async (orden) => (orden === 'runner_run' ? crudo({ stdout: 'hola' }) : { version: '25.0.5', bundled: true }));
    const e = local({ invoke, t, listen: async () => dejar });
    await e.detectar();
    expect([e.disponible(), e.incluido(), e.version()]).toEqual([true, true, '25.0.5']);
    const r = await e.ejecutar({ ficheros: [{ ruta: 'A.java', texto: 'x', soloLectura: true }], principal: 'A', alSalida: () => {} });
    expect(invoke).toHaveBeenLastCalledWith('runner_run', { files: [{ ruta: 'A.java', texto: 'x' }], main: 'A', tests: false });
    expect(r.value.salida).toBe('hola');
    expect(dejar).toHaveBeenCalled();
  });

  it('un fallo del backend se devuelve como error; sin Java no está disponible', async () => {
    const e = local({ invoke: async () => { throw new Error('nada'); }, t });
    expect(await e.detectar()).toBeNull();
    expect(e.disponible()).toBe(false);
    expect((await e.ejecutar({ ficheros: [], principal: 'A' })).ok).toBe(false);
    await expect(e.detener()).resolves.toBeUndefined();
  });
});
