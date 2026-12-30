// =============================================================================
// dbv-java-course — Tests de los ficheros abiertos en el editor
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-09

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { beforeEach, describe, expect, it } from 'vitest';
import '../../src/lenguaje/java.js';

new Function('window', readFileSync(resolve(process.cwd(), 'src/practica/proyecto.js'), 'utf8'))(window);
const estado = (texto) => ({ doc: { toString: () => texto } });
let p;
beforeEach(() => {
  p = globalThis.DBVProyecto.crearProyecto([{ ruta: 'Main.java', texto: 'public class Main { }' }, { ruta: 'Pruebas.java', texto: '', soloLectura: true }], estado);
});

describe('proyecto', () => {
  it('añade una clase con su esqueleto y la abre', () => {
    expect(p.anadir('Paciente').ok).toBe(true);
    expect(p.activo().ruta).toBe('Paciente.java');
    expect(p.textos().at(-1).texto).toContain('public class Paciente {');
    expect(p.anadir('clinica/Cita').value.estado.doc.toString()).toMatch(/^package clinica;/);
  });

  it('no admite dos ficheros iguales aunque cambien las mayúsculas (en Windows y macOS serían el mismo)', () => {
    expect(p.anadir('MAIN').ok).toBe(false);
    p.anadir('Paciente');
    expect(p.renombrar('Paciente.java', 'main').ok).toBe(false);
    expect(p.renombrar('Paciente.java', 'paciente').ok).toBe(true);
  });

  it('los ficheros del curso no se tocan y siempre queda uno del alumno', () => {
    expect(p.borrar('Pruebas.java').ok).toBe(false);
    expect(p.renombrar('Pruebas.java', 'Otra').ok).toBe(false);
    expect(p.borrar('Main.java').error).toContain('al menos un fichero');
  });

  it('avisa si la clase pública no se llama como el fichero', () => {
    expect(p.avisos()).toEqual([]);
    p.renombrar('Main.java', 'Hola');
    expect(p.avisos()[0]).toMatchObject({ ruta: 'Hola.java', mensaje: expect.stringContaining('Main.java') });
  });
});
