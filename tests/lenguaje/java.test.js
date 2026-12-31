// =============================================================================
// dbv-java-course — Tests de lo que la app sabe de Java
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-09, REQ-12

import { readdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import '../../src/lenguaje/java.js';
import '../../src/lenguaje/errores.js';

const J = globalThis.DBVJava;
const E = globalThis.DBVErroresJava;
const DOS = '// Main.java\npublic class Main {\n    public static void main(String[] args) { }\n}\n// Paciente.java\npublic class Paciente { }\n';

describe('varios ficheros en un texto', () => {
  it('separar y unir son inversas, y cada fichero sabe en qué línea empieza', () => {
    const f = J.separar(DOS);
    expect(f.map((x) => [x.ruta, x.desde])).toEqual([['Main.java', 2], ['Paciente.java', 6]]);
    expect(J.unir(f)).toBe(DOS);
  });

  it('un fichero solo toma el nombre de su clase pública y va sin línea de nombre', () => {
    const uno = 'class Ayuda { }\npublic class Hola { }\n';
    expect(J.separar(uno)).toEqual([{ ruta: 'Hola.java', texto: uno, desde: 1 }]);
    expect(J.unir(J.separar(uno))).toBe(uno);
  });

  it('un comentario cualquiera no parte el programa', () => {
    expect(J.separar('class A {\n// mira esto\n// Con espacios raros.java\n}\n')).toHaveLength(1);
  });

  it('acepta paquetes y ficheros de datos; rechaza nombres que darían problemas', () => {
    expect(J.normalizarRuta(' Paciente ').value).toBe('Paciente.java');
    expect(J.normalizarRuta('clinica/Paciente.java').value).toBe('clinica/Paciente.java');
    expect(J.normalizarRuta('citas.txt').value).toBe('citas.txt');
    for (const malo of ['../x', 'C:/x', '1Clase', 'Con', 'a b', '']) expect(J.normalizarRuta(malo).ok, malo).toBe(false);
  });
});

describe('la clase que arranca', () => {
  it('la encuentra con paquete, en otra clase o en la forma corta', () => {
    expect(J.principal(J.separar(DOS))).toBe('Main');
    expect(J.principal([{ ruta: 'a/B.java', texto: 'package a;\npublic class B { public static void main(String[] a) {} }' }])).toBe('a.B');
    expect(J.principal([{ ruta: 'Corto.java', texto: 'void main() { }' }])).toBe('Corto');
  });

  it('no se deja engañar por comentarios ni textos', () => {
    expect(J.principal([{ ruta: 'A.java', texto: 'class A { // void main()\n String s = "void main()"; }' }])).toBeNull();
  });
});

describe('errores explicados', () => {
  it('lee fichero, línea y columna de javac', () => {
    const [e] = J.leerErrores("A.java:3: error: ';' expected\n    int x = 1\n             ^\n1 error\n");
    expect(e).toMatchObject({ ruta: 'A.java', linea: 3, columna: 14, mensaje: "';' expected" });
    expect(E.explicarCompilacion(e.mensaje)).toMatchObject({ titulo: 'Falta «;»', capitulo: 'primer-programa' });
    expect(E.explicarCompilacion('algo nunca visto')).toBeNull();
  });

  it('de una excepción da la primera línea del alumno, no la de Java', () => {
    const traza = 'Exception in thread "main" java.lang.NumberFormatException: For input string: "a"\n\tat java.base/java.lang.Integer.parseInt(Integer.java:661)\n\tat Main.main(Main.java:4)\n';
    expect(E.leerExcepcion(traza, [{ ruta: 'Main.java' }])).toEqual({ tipo: 'NumberFormatException', mensaje: 'For input string: "a"', ruta: 'Main.java', linea: 4 });
  });

  it('en Windows, con las líneas terminadas en \\r\\n, los lee igual que en Mac (REQ-12, RNF-01)', () => {
    const enWindows = (texto) => texto.replaceAll('\n', '\r\n');
    const javac = "A.java:3: error: ';' expected\n    int x = 1\n             ^\nB.java:7: error: cannot find symbol\n    y = 2;\n    ^\n2 errors\n";
    const errores = J.leerErrores(enWindows(javac));
    expect(errores.map((e) => [e.ruta, e.linea, e.columna, e.mensaje])).toEqual([['A.java', 3, 14, "';' expected"], ['B.java', 7, 5, 'cannot find symbol']]);
    expect(errores).toEqual(J.leerErrores(javac));
    const traza = 'Exception in thread "main" java.lang.NumberFormatException: For input string: "a"\n\tat Main.main(Main.java:4)\n';
    expect(E.leerExcepcion(enWindows(traza), [{ ruta: 'Main.java' }])).toEqual({ tipo: 'NumberFormatException', mensaje: 'For input string: "a"', ruta: 'Main.java', linea: 4 });
  });

  it('cada explicación lleva a un capítulo que existe', () => {
    const base = resolve(process.cwd(), 'curso/es/capitulos');
    const ids = readdirSync(base).map((d) => /#capitulo\(\s*"([^"]+)"/.exec(readFileSync(resolve(base, d, 'capitulo.typ'), 'utf8'))?.[1]);
    expect(E.CAPITULOS.filter((c) => !ids.includes(c))).toEqual([]);
  });
});
