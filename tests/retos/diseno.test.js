// =============================================================================
// dbv-java-course — Tests de los retos de repartir, modelar y «¿Te fías?»
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-14, REQ-15, REQ-06

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import '../../src/lenguaje/java.js';

for (const f of ['practica/errores', 'retos/clasificar', 'retos/fias', 'retos/retos']) new Function('window', 'document', readFileSync(resolve(process.cwd(), `src/${f}.js`), 'utf8'))(window, document);
const t = (clave, vars = {}) => Object.values(vars).reduce((x, v) => `${x}|${v}`, clave);
const esperar = () => new Promise((r) => setTimeout(r, 0));
let o; let notas; let tarjeta;
const montar = (bloque) => { tarjeta = window.DBVRetos.create(o).tarjeta({ tipo: 'reto', enunciado: 'x', ...bloque }); document.body.replaceChildren(tarjeta); };
const boton = (texto) => [...tarjeta.querySelectorAll('button')].filter((b) => b.textContent === texto).at(-1);
const pasos = () => [...tarjeta.querySelectorAll('.fias h4')].map((h) => h.textContent.split('.')[1]);

beforeEach(() => {
  notas = {};
  o = {
    t, abrirEjercicio: vi.fn(), confirmar: vi.fn(async () => 'ok'), alEvento: vi.fn(),
    ejecutar: vi.fn(async ({ ficheros }) => ({ ok: true, value: { exito: ficheros.some((f) => f.texto.includes('BIEN') || f.texto.includes('FACIL')), salida: '', error: '', detalle: '' } })),
    progreso: { resuelto: () => false, marcar: vi.fn(), dato: () => null, fallar: vi.fn(), acertar: vi.fn(), nota: (id) => notas[id], anotar: (id, texto) => { notas[id] = texto; } },
  };
});

describe('repartir responsabilidades', () => {
  const bloque = { modalidad: 'repartir', id: 'r1', opciones: ['Paciente', 'Agenda'], explicacion: 'Fin.', piezas: [
    { texto: 'saber su `edad`', acepta: ['Paciente'], porque: { Paciente: 'Es suyo.', Agenda: 'La agenda tendría que preguntar.' } },
    { texto: 'buscar hueco', acepta: ['Agenda'], porque: { Paciente: 'No ve las citas.', Agenda: 'Las tiene todas.' } },
  ] };
  const elegir = (...valores) => tarjeta.querySelectorAll('select').forEach((s, i) => { s.value = valores[i]; s.dispatchEvent(new Event('change')); });

  it('al fallar explica la consecuencia de lo elegido y no da por bueno el reto', () => {
    montar(bloque);
    elegir('Agenda', 'Agenda');
    boton('retos.comprobar').click();
    expect(tarjeta.textContent).toContain('✗ La agenda tendría que preguntar.');
    expect(tarjeta.querySelector('.reto-resultado').textContent).toBe('retos.piezasMal|1|2');
    expect(o.progreso.marcar).not.toHaveBeenCalled();
  });

  it('todo bien: resuelto y con la explicación; a medias no cuenta como fallo', () => {
    montar(bloque);
    elegir('Paciente', '');
    boton('retos.comprobar').click();
    expect(o.progreso.fallar).not.toHaveBeenCalled();
    elegir('Paciente', 'Agenda');
    boton('retos.comprobar').click();
    expect(o.progreso.marcar).toHaveBeenCalledWith('r1');
    expect(tarjeta.textContent).toContain('Fin.');
  });

  it('cada menú tiene su etiqueta', () => {
    montar(bloque);
    for (const s of tarjeta.querySelectorAll('select')) expect(tarjeta.querySelector(`label[for="${s.id}"]`)).not.toBeNull();
  });
});

describe('¿Te fías?', () => {
  const bloque = { modalidad: 'fias', id: 'f1', ia: 'public class A {\n    // MAL\n}\n', facil: 'class Pruebas { } // FACIL', tests: 'class Pruebas { }', solucion: '', lineas: [2, 2], explicacion: 'Porque sí.', arreglos: [{ texto: '    // PEOR', porque: 'No.' }, { texto: '    // BIEN', bien: true, porque: 'Sí.' }] };

  it('decidir → probar → revisar → corregir → explicar, si se fía de entrada', async () => {
    montar(bloque);
    expect(pasos()).toEqual(['decidir']);
    boton('fias.decidir.si').click();
    expect(pasos()).toEqual(['decidir', 'probar']);
    boton('fias.probar.facil').click(); await esperar();
    expect(tarjeta.textContent).toContain('fias.probar.trasFacil');
    boton('fias.probar.duras').click(); await esperar();
    expect(pasos().at(-1)).toBe('revisar');
    tarjeta.querySelector('input[type=number]').value = '1';
    boton('retos.comprobar').click();
    expect(pasos().at(-1)).toBe('revisar');
    tarjeta.querySelector('input[type=number]').value = '2';
    boton('retos.comprobar').click();
    const radios = tarjeta.querySelectorAll('input[type=radio]');
    radios[0].checked = true;
    boton('fias.corregir.probar').click(); await esperar();
    expect(pasos().at(-1)).toBe('corregir');
    radios[1].checked = true;
    boton('fias.corregir.probar').click(); await esperar();
    expect(pasos().at(-1)).toBe('explicar');
    boton('fias.explicar.guardar').click();
    expect(o.progreso.marcar).not.toHaveBeenCalled(); // sin explicación no hay reto
    tarjeta.querySelector('textarea').value = 'Lo entiendo';
    boton('fias.explicar.guardar').click();
    expect(o.progreso.marcar).toHaveBeenCalledWith('f1');
    expect(notas['f1.texto']).toBe('Lo entiendo');
  });

  it('si no se fía, revisa antes de probar', () => {
    montar(bloque);
    boton('fias.decidir.no').click();
    expect(pasos()).toEqual(['decidir', 'revisar']);
    boton('fias.revisar.verLinea').click();
    expect(pasos().at(-1)).toBe('probar');
  });

  it('cuando la IA acierta, las pruebas pasan y solo queda explicarlo', async () => {
    montar({ ...bloque, ia: 'class A { } // BIEN\n', arreglos: undefined, lineas: undefined });
    boton('fias.decidir.no').click();
    boton('fias.probar.duras').click(); await esperar();
    expect(pasos()).toEqual(['decidir', 'probar', 'explicar']);
  });
});

describe('diseñar antes de escribir (REQ-06)', () => {
  it('lo que escribe se guarda y viaja al editor', () => {
    montar({ tipo: 'ejercicio', id: 'e1', titulo: 'T', disena: '¿Qué sabe?', inicial: 'i', solucion: 's', tests: 't' });
    const area = tarjeta.querySelector('.reto-diseno textarea');
    area.value = 'Paciente: nombre';
    area.dispatchEvent(new Event('change'));
    boton('retos.abrirEjercicio').click();
    expect(notas['e1.diseno']).toBe('Paciente: nombre');
    expect(o.abrirEjercicio).toHaveBeenCalledWith(expect.objectContaining({ id: 'e1', diseno: 'Paciente: nombre' }));
  });
});
