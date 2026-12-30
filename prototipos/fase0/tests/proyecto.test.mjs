// =============================================================================
// dbv-java-course — Fase 0: pruebas del modelo de ficheros con el editor real
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-08, REQ-09

import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import test from 'node:test';
import { comprobarSuma } from '../scripts/preparar-java.mjs';

await import('../src/vendor/editor.js');
await import('../src/proyecto.js');
const { crearEstado, deshacer } = globalThis.DBVEditor;
const { crearProyecto, normalizarRuta, tipoPublico } = globalThis.DBVProyecto;

const nuevo = () => crearProyecto([
  { ruta: 'A.java', texto: 'public class A {}' },
  { ruta: 'B.java', texto: 'public class B {}' },
  { ruta: 'P.java', texto: 'public class P {}', soloLectura: true },
], (texto, { soloLectura }) => crearEstado(texto, { soloLectura }));
/** Escribe al principio del fichero activo, como haría el alumno, y deja el cursor detrás. */
const escribir = (p, texto) => p.guardar(p.activo().estado.update({ changes: { from: 0, insert: texto }, selection: { anchor: texto.length }, userEvent: 'input.type' }).state);
const texto = (p, ruta) => p.textos().find((f) => f.ruta === ruta).texto;

test('cambiar de pestaña conserva texto y cursor (REQ-09)', () => {
  const p = nuevo();
  escribir(p, '// a\n');
  p.abrir('B.java');
  escribir(p, '// bb\n');
  p.abrir('A.java');
  assert.equal(texto(p, 'A.java'), '// a\npublic class A {}');
  assert.equal(texto(p, 'B.java'), '// bb\npublic class B {}');
  assert.equal(p.activo().estado.selection.main.head, 5);
});

test('deshacer solo afecta al fichero abierto (REQ-09)', () => {
  const p = nuevo();
  escribir(p, '// a\n');
  p.abrir('B.java');
  assert.equal(deshacer({ state: p.activo().estado, dispatch: () => {} }), false);
  escribir(p, '// b\n');
  p.abrir('A.java');
  assert.equal(deshacer({ state: p.activo().estado, dispatch: (tr) => p.guardar(tr.state) }), true);
  assert.equal(texto(p, 'A.java'), 'public class A {}');
  assert.equal(texto(p, 'B.java'), '// b\npublic class B {}');
});

test('añadir crea la clase con su paquete y rechaza duplicados (REQ-09)', () => {
  const p = nuevo();
  assert.equal(p.anadir('clinica/Señal').ok, true);
  assert.equal(p.activo().ruta, 'clinica/Señal.java');
  assert.match(texto(p, 'clinica/Señal.java'), /^package clinica;\n\npublic class Señal \{/);
  assert.equal(p.anadir('a').ok, false);
  assert.equal(p.anadir('../Fuera').ok, false);
  assert.equal(p.lista().length, 4);
});

test('renombrar y borrar respetan la solo lectura y dejan un fichero (REQ-09)', () => {
  const p = nuevo();
  assert.equal(p.renombrar('A.java', 'B').ok, false);
  assert.equal(p.renombrar('A.java', 'a').ok, true);
  assert.equal(p.renombrar('P.java', 'Q').ok, false);
  assert.equal(p.borrar('P.java').ok, false);
  assert.equal(p.borrar('a.java').ok, true);
  assert.equal(p.activo().ruta, 'B.java');
  const solo = crearProyecto([{ ruta: 'A.java', texto: '' }], crearEstado);
  assert.equal(solo.borrar('A.java').ok, false);
});

test('avisa si el fichero y la clase pública no se llaman igual (REQ-09)', () => {
  const p = nuevo();
  assert.deepEqual(p.avisos(), []);
  p.renombrar('A.java', 'Otra');
  assert.deepEqual(p.avisos().map((a) => a.ruta), ['Otra.java']);
});

test('la clase pública se busca solo en el código de primer nivel (REQ-09)', () => {
  assert.equal(tipoPublico('// public class No {}\n/* public class No {} */\npublic final class Si {}'), 'Si');
  assert.equal(tipoPublico('class A { public static class Dentro {} public enum E {} }'), undefined);
  assert.equal(tipoPublico('class A { String s = "public class No {"; }\npublic record Señal(int x) {}'), 'Señal');
  assert.equal(tipoPublico('public sealed interface Forma permits Circulo {}'), 'Forma');
  assert.equal(tipoPublico('public class A { public class B {} }'), 'A');
});

test('las tildes quedan en un solo carácter y se rechazan nombres imposibles (REQ-09)', () => {
  assert.equal(normalizarRuta('Sen\u0303al').value, 'Señal.java');
  for (const malo of ['', '1A', 'a b', '../A', '/A', 'a//B', 'Con', 'A.txt']) assert.equal(normalizarRuta(malo).ok, false, malo);
});

test('una descarga alterada se rechaza (REQ-08)', () => {
  const datos = Buffer.from('jdk');
  assert.equal(comprobarSuma(datos, createHash('sha256').update(datos).digest('hex')).ok, true);
  assert.equal(comprobarSuma(Buffer.from('otro'), createHash('sha256').update(datos).digest('hex')).ok, false);
});
