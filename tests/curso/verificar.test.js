// =============================================================================
// dbv-java-course — Tests de la verificación de los ejercicios con el Java del curso
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Se omiten si no está el Java del curso (`npm run java`).
//
// @spec REQ-04, REQ-12, REQ-13, REQ-15, REQ-16

import { describe, expect, it } from 'vitest';
import { hayJava } from '../../scripts/curso/java.mjs';
import { cambiarLineas, lineaDelPrimerError, probador, verificarBloque, verificarCodigo } from '../../scripts/curso/verificar.mjs';

const conJava = hayJava() ? it : it.skip;
const { probarCon } = probador();
const clase = (cuerpo) => `public class Doble {\n    static int doble(int x) {\n        ${cuerpo}\n    }\n}\n`;
const pruebas = (nombre, a, b) => `public class ${nombre} {\n    public static void main(String[] args) {\n        Comprobar.igual(${a}, Doble.doble(${b}));\n    }\n}\n`;
const principal = (cuerpo) => `public class Hola {\n    public static void main(String[] args) {\n        ${cuerpo}\n    }\n}\n`;
const BIEN = clase('return x * 2;');
const MAL = clase('return x + 2;'); // acierta solo con 2
const problemas = async (b) => (await verificarBloque({ id: 'x', tipo: 'reto', ...b }, probarCon)).join('\n');

describe('texto', () => {
  it('la línea de un error se cuenta sobre el programa entero, con varios ficheros', () => {
    const programa = '// A.java\nclass A {}\n// B.java\nclass B {\n    int x = "a";\n}\n';
    expect(lineaDelPrimerError(programa, 'B.java:2: error: incompatible types: String cannot be converted to int\n')).toBe(5);
    expect(lineaDelPrimerError(programa, 'todo bien')).toBeNull();
  });

  it('cambiarLineas sustituye un tramo, y con un texto vacío lo quita', () => {
    expect(cambiarLineas('a\nb\nc', [2, 2], 'x\ny')).toBe('a\nx\ny\nc');
    expect(cambiarLineas('a\nb\nc', [1, 2], '')).toBe('c');
  });
});

describe('verificarBloque con Java', () => {
  conJava('ejercicio: la solución pasa y el inicial no', async () => {
    const e = { tipo: 'ejercicio', inicial: MAL, solucion: BIEN, tests: pruebas('Pruebas', 6, 3) };
    expect(await problemas(e)).toBe('');
    expect(await problemas({ ...e, solucion: MAL })).toContain('la solución no pasa');
    expect(await problemas({ ...e, inicial: BIEN })).toContain('ya pasa las pruebas');
  }, 60_000);

  conJava('predecir y señalar dicen la verdad', async () => {
    const p = { modalidad: 'predecir', codigo: principal('System.out.println(6 * 7);') };
    expect(await problemas({ ...p, respuesta: { imprime: '42' } })).toBe('');
    expect(await problemas({ ...p, respuesta: { imprime: '41' } })).toContain('imprime «42»');
    expect(await problemas({ ...p, respuesta: { compila: false } })).toContain('al revés');
    const s = { modalidad: 'senalar', codigo: principal('int x = "a";') };
    expect(await problemas({ ...s, respuesta: { linea: 3 } })).toBe('');
    expect(await problemas({ ...s, respuesta: { linea: 2 } })).toContain('señala la línea 3');
  }, 60_000);

  conJava('romper: la prueba de referencia delata a la IA y respeta al código correcto', async () => {
    const r = { modalidad: 'romper', ia: MAL, solucion: BIEN, inicial: pruebas('MiPrueba', 4, 2), prueba: pruebas('MiPrueba', 6, 3) };
    expect(await problemas(r)).toBe('');
    expect(await problemas({ ...r, prueba: r.inicial })).toContain('no delata');
    expect(await problemas({ ...r, inicial: r.prueba })).toContain('ya delata');
  }, 60_000);

  conJava('fias: pasa lo fácil, falla de verdad y solo un arreglo es bueno', async () => {
    const f = { modalidad: 'fias', ia: MAL, solucion: BIEN, facil: pruebas('Pruebas', 4, 2), tests: pruebas('Pruebas', 6, 3), lineas: [3, 3], arreglos: [{ texto: '        return x * 2;', bien: true }, { texto: '        return x + 4;' }] };
    expect(await problemas(f)).toBe('');
    expect(await problemas({ ...f, arreglos: [{ ...f.arreglos[0], bien: false }, f.arreglos[1]] })).toContain('exactamente un arreglo');
    expect(await problemas({ ...f, ia: BIEN })).toContain('no hay fallo');
    expect(await problemas({ ...f, ia: BIEN, arreglos: undefined, lineas: undefined })).toBe('');
  }, 60_000);

  it('repartir y modelar: cada opción mala tiene su consecuencia', async () => {
    const r = { modalidad: 'repartir', opciones: ['A', 'B'], piezas: [{ texto: 'uno', acepta: ['A'], porque: { B: 'x' } }, { texto: 'dos', acepta: ['B'], porque: { A: 'x', B: 'y' } }] };
    expect(await problemas(r)).toContain('«uno»: falta la consecuencia de elegir «A»');
    expect(await problemas({ ...r, piezas: [{ texto: 'uno', acepta: ['C'], porque: {} }] })).toContain('no está entre las opciones');
  });
});

describe('verificarCodigo con Java', () => {
  const ver = async (c) => (await verificarCodigo({ id: 'c', ejecutable: true, ...c }, probarCon)).join('\n');
  conJava('el código ejecutable termina bien e imprime lo que enseña el curso', async () => {
    const codigo = principal('System.out.println("hola");');
    expect(await ver({ codigo, salida: 'hola' })).toBe('');
    expect(await ver({ codigo, salida: 'adiós' })).toContain('el curso enseña «adiós»');
    expect(await ver({ codigo: principal('int x = "a";') })).toContain('no compila');
    expect(await ver({ codigo: principal('int x = 1 / 0;') })).toContain('termina con error');
    expect(await ver({ codigo: principal('int x = 1 / 0;'), falla: true })).toBe('');
    expect(await ver({ ejecutable: false, codigo: 'cualquier cosa' })).toBe('');
  }, 60_000);
});

describe('probador', () => {
  it('no repite lo ya ejecutado ni recuerda un tiempo agotado', async () => {
    let veces = 0;
    const p = probador({ ejecutar: async () => { veces += 1; return { agotado: veces === 1 }; } });
    await p.probarCon(['a']); await p.probarCon(['a']); await p.probarCon(['a']);
    expect(veces).toBe(2);
  });
});
