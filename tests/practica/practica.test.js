// =============================================================================
// dbv-java-course — Tests del panel de práctica
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Con un editor falso que guarda un texto: lo que se prueba es el flujo, no CodeMirror. Los módulos de Java son los de verdad.
//
// @spec REQ-06, REQ-09, REQ-10, REQ-12, REQ-16

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import '../../src/lenguaje/java.js';
import '../../src/lenguaje/errores.js';

for (const f of ['errores', 'riesgos', 'comparar', 'practica']) new Function('window', 'document', readFileSync(resolve(process.cwd(), `src/practica/${f}.js`), 'utf8'))(window, document);
const { create } = window.DBVPractica;
const t = (clave, vars = {}) => Object.values(vars).reduce((texto, v) => `${texto}|${v}`, clave);

const HOLA = 'public class Hola {\n    public static void main(String[] args) {\n        System.out.println("hola");\n    }\n}\n';
const SUMA = 'public class Suma {\n    static int sumar(int a, int b) { return 0; }\n}\n';
const PRUEBAS = 'public class Pruebas {\n    public static void main(String[] args) { Comprobar.igual(5, Suma.sumar(2, 3)); }\n}\n';
const bien = (mas = {}) => ({ ok: true, value: { exito: true, salida: 'hola\n', error: '', detalle: '', ficheros: [], ...mas } });

let panel; let practica; let doc; let fijosPuestos; let editor; let ejecutar; let eleccion; let o; let escribir;
const esperar = () => new Promise((r) => setTimeout(r, 0));
const boton = (texto) => [...panel.querySelectorAll('button')].find((b) => b.textContent === texto);
const visible = (texto) => { const b = boton(texto); return Boolean(b) && !b.closest('.hidden'); };
const consola = () => panel.querySelector('.practica-consola[role=log]').textContent;
const estado = () => panel.querySelector('.practica-estado').textContent;

beforeEach(() => {
  document.body.innerHTML = '<aside id="practica" class="hidden"></aside>';
  panel = document.querySelector('#practica');
  eleccion = 'ok';
  ejecutar = vi.fn(async () => bien());
  const crearEditor = async (_host, opciones) => {
    doc = opciones.doc;
    fijosPuestos = opciones.fijos;
    escribir = (texto) => { doc = texto; opciones.alCambiar(texto); };
    editor = {
      obtener: () => doc,
      poner: (texto, fijos) => { doc = texto; fijosPuestos = fijos; },
      ficheros: () => [...window.DBVJava.separar(doc), ...(fijosPuestos ?? [])],
      enfocar: vi.fn(), marcar: vi.fn(), irA: vi.fn(), destruir: vi.fn(),
    };
    return editor;
  };
  o = {
    panel, crearEditor, t, ejecutar: (p) => ejecutar(p), detener: vi.fn(async () => {}), donde: () => 'Java 25', confirmar: vi.fn(async () => eleccion),
    alResolver: vi.fn(), alEvento: vi.fn(), abrirCapitulo: vi.fn(), pedirAyuda: vi.fn(), codigoGuardado: vi.fn(() => null), guardarCodigo: vi.fn(),
    entrada: { soportada: () => true, enviar: vi.fn(async () => {}), cerrar: vi.fn(async () => {}) },
    diferencias: vi.fn(async () => []),
  };
  practica = create(o);
});

describe('un programa (REQ-09, REQ-10)', () => {
  it('manda los ficheros y la clase con main, y enseña la salida', async () => {
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    expect(panel.querySelector('h2').textContent).toBe('Uno');
    expect(visible('practica.comprobar')).toBe(false);
    boton('practica.ejecutar').click();
    await esperar();
    expect(ejecutar).toHaveBeenCalledWith(expect.objectContaining({ ficheros: [{ ruta: 'Hola.java', texto: HOLA }], principal: 'Hola', tests: false }));
    expect(consola()).toBe('hola');
    expect(estado()).toBe('practica.termino|0');
    expect(o.alResolver).not.toHaveBeenCalled();
  });

  it('sin main lo dice y no ejecuta', async () => {
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: SUMA });
    await practica.ejecutar();
    expect(ejecutar).not.toHaveBeenCalled();
    expect(estado()).toBe('practica.sinMain');
  });

  it('solo hay una ejecución a la vez y lo que llega tarde se descarta', async () => {
    const pendientes = [];
    ejecutar = vi.fn(() => new Promise((r) => pendientes.push(r)));
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    practica.ejecutar();
    await practica.ejecutar();
    expect(ejecutar).toHaveBeenCalledTimes(1);
    boton('practica.detener').click();
    pendientes[0](bien({ salida: 'tarde' }));
    await esperar();
    expect(consola()).toBe('');
    expect(estado()).toBe('practica.detenida');
    expect(o.detener).toHaveBeenCalled();
  });

  it('si el ejecutor falla, lo cuenta sin romper el panel', async () => {
    ejecutar = vi.fn(async () => { throw new Error('pum'); });
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    await practica.ejecutar();
    expect(consola()).toBe('pum');
    expect(estado()).toBe('practica.noSePudo');
    expect(boton('practica.ejecutar').disabled).toBe(false);
  });

  it('enseña los ficheros que escribe el programa', async () => {
    ejecutar = vi.fn(async () => bien({ ficheros: [{ ruta: 'citas.txt', texto: 'Ana\n' }] }));
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    await practica.ejecutar();
    expect(panel.querySelector('.practica-creados').textContent).toContain('Ana');
  });
});

describe('entrada por teclado (REQ-10)', () => {
  const LEE = HOLA.replace('System.out.println("hola");', 'new java.util.Scanner(System.in).nextLine();');

  it('la fila solo aparece mientras corre un programa que lee; lo enviado queda en la consola', async () => {
    let acabar;
    ejecutar = vi.fn((p) => { p.alSalida({ text: '¿Nombre? ' }); return new Promise((r) => { acabar = r; }); });
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: LEE });
    const fila = panel.querySelector('.practica-entrada');
    expect(fila.classList.contains('hidden')).toBe(true);
    practica.ejecutar();
    await esperar();
    expect(fila.classList.contains('hidden')).toBe(false);
    fila.querySelector('input').value = 'Ana';
    fila.dispatchEvent(new Event('submit', { cancelable: true }));
    await esperar();
    expect(o.entrada.enviar).toHaveBeenCalledWith('Ana');
    acabar(bien({ salida: '¿Nombre? Ana', enVivo: true }));
    await esperar();
    expect(consola()).toBe('¿Nombre? Ana\n'); // no se repite
    expect(fila.classList.contains('hidden')).toBe(true);
  });
});

describe('ejercicios con pruebas (REQ-13)', () => {
  const ej = { id: 'e', titulo: 'Sumar', codigo: SUMA, tests: PRUEBAS, solucion: 'sol' };

  it('«Comprobar» añade las pruebas y arranca Pruebas; al pasar, queda resuelto y se puede comparar', async () => {
    await practica.abrir(ej);
    expect(visible('practica.ejecutar')).toBe(false); // no hay main que arrancar
    boton('practica.comprobar').click();
    await esperar();
    const pedido = ejecutar.mock.calls[0][0];
    expect(pedido.ficheros.map((f) => f.ruta)).toEqual(['Suma.java', 'Pruebas.java']);
    expect(pedido).toMatchObject({ principal: 'Pruebas', tests: true });
    expect(o.alResolver).toHaveBeenCalledWith('e');
    expect(o.alEvento).toHaveBeenLastCalledWith('resuelto');
    expect(visible('practica.comparar')).toBe(true);
  });

  it('con main propio se puede ejecutar aparte, y eso no resuelve nada', async () => {
    await practica.abrir({ ...ej, codigo: `// Hola.java\n${HOLA}// Suma.java\n${SUMA}` });
    boton('practica.ejecutar').click();
    await esperar();
    expect(ejecutar.mock.calls[0][0]).toMatchObject({ principal: 'Hola', tests: false });
    expect(o.alResolver).not.toHaveBeenCalled();
  });

  it('si el alumno crea su propia Pruebas.java, manda la del curso', async () => {
    await practica.abrir({ ...ej, codigo: `// Suma.java\n${SUMA}// Pruebas.java\npublic class Pruebas { }\n` });
    await practica.ejecutar();
    expect(ejecutar.mock.calls[0][0].ficheros.filter((f) => f.ruta === 'Pruebas.java')).toEqual([{ ruta: 'Pruebas.java', texto: PRUEBAS }]);
  });

  it('si fallan, ni se resuelve ni se ofrece comparar', async () => {
    ejecutar = vi.fn(async () => bien({ exito: false, salida: '✗ x' }));
    await practica.abrir(ej);
    await practica.ejecutar();
    expect(estado()).toBe('practica.pruebasFallan|0');
    expect(o.alEvento).toHaveBeenLastCalledWith('fallo');
    expect(o.alResolver).not.toHaveBeenCalled();
    expect(visible('practica.comparar')).toBe(false);
  });

  it('enseña el diseño que escribió el alumno (REQ-06)', async () => {
    await practica.abrir({ ...ej, diseno: 'Suma: sabe sumar' });
    expect(panel.textContent).toContain('Suma: sabe sumar');
  });
});

describe('errores explicados (REQ-12)', () => {
  const error = 'Hola.java:3: error: \';\' expected\n        int x = 1\n                 ^\n1 error\n';

  it('conserva el mensaje original, lo explica y lleva a la línea y al capítulo', async () => {
    ejecutar = vi.fn(async () => bien({ exito: false, noCompila: true, salida: '', error }));
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    await practica.ejecutar();
    expect(consola()).toContain("';' expected");
    expect(panel.querySelector('.practica-error').textContent).toContain('Falta');
    expect(editor.marcar).toHaveBeenLastCalledWith([expect.objectContaining({ ruta: 'Hola.java', linea: 3 })]);
    boton('errores.irA|Hola.java|3').click();
    expect(editor.irA).toHaveBeenCalledWith('Hola.java', 3, 18);
    boton('errores.capitulo').click();
    expect(o.abrirCapitulo).toHaveBeenCalledWith('primer-programa', null);
    expect(o.alEvento).toHaveBeenLastCalledWith('error-compilador');
  });

  it('una excepción señala la línea del alumno', async () => {
    const traza = 'Exception in thread "main" java.lang.ArithmeticException: / by zero\n\tat Hola.main(Hola.java:3)\n';
    ejecutar = vi.fn(async () => bien({ exito: false, salida: '', error: traza }));
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    await practica.ejecutar();
    expect(visible('errores.irA|Hola.java|3')).toBe(true);
  });

  it('un error en las pruebas del curso se dice, sin mandar al alumno a un fichero que no tiene', async () => {
    ejecutar = vi.fn(async () => bien({ exito: false, noCompila: true, salida: '', error: 'Pruebas.java:2: error: cannot find symbol\n' }));
    await practica.abrir({ id: 'e', titulo: 'x', codigo: SUMA, tests: PRUEBAS });
    await practica.ejecutar();
    expect(panel.querySelector('.practica-error').textContent).toContain('errores.enPruebas|Pruebas.java');
    expect(editor.marcar).toHaveBeenLastCalledWith([]);
  });
});

describe('romper el código de la IA (REQ-16)', () => {
  it('«Detener» corta también la segunda mitad: no arranca otra ejecución (REQ-11, REQ-16)', async () => {
    let acabar;
    ejecutar.mockImplementation(() => new Promise((ok) => { acabar = ok; }));
    await abrirRomper();
    const lanzada = practica.ejecutar();
    await esperar();
    await practica.detener();
    acabar({ ok: true, value: { exito: false, cancelada: true, noCompila: false, salida: '', error: '', detalle: '' } });
    await lanzada;
    expect(ejecutar).toHaveBeenCalledTimes(1);
  });

  const abrirRomper = () => practica.abrir({ id: 'r', titulo: 'Romper', codigo: PRUEBAS.replaceAll('Pruebas', 'MiPrueba'), fijos: [{ ruta: 'Suma.java', texto: SUMA }], romper: { ia: SUMA, solucion: SUMA.replace('0', 'a + b') } });
  const segun = (conIA, conBien) => vi.fn(async (p) => bien({ exito: p.ficheros[0].texto.includes('a + b') ? conBien : conIA }));

  it.each([[false, true, 'romper.conseguido', 1], [true, true, 'romper.noDelata', 0], [false, false, 'romper.injusta', 0]])('IA %s, correcto %s → %s', async (conIA, conBien, clave, veces) => {
    ejecutar = segun(conIA, conBien);
    await abrirRomper();
    await practica.ejecutar();
    expect(ejecutar.mock.calls[0][0]).toMatchObject({ principal: 'MiPrueba', tests: true });
    expect(estado()).toBe(`${clave}|0`);
    expect(o.alResolver).toHaveBeenCalledTimes(veces);
  });

  it('una prueba que no compila no cuenta como fallo de la IA', async () => {
    ejecutar = vi.fn(async () => bien({ exito: false, noCompila: true, error: 'MiPrueba.java:2: error: not a statement\n' }));
    await abrirRomper();
    await practica.ejecutar();
    expect(ejecutar).toHaveBeenCalledTimes(1);
    expect(o.alResolver).not.toHaveBeenCalled();
  });
});

describe('guardar, reiniciar y tutor', () => {
  it('abre con lo último que escribió, guarda los cambios y reiniciar los olvida', async () => {
    o.codigoGuardado.mockReturnValue('mío');
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    expect(doc).toBe('mío');
    escribir('otro');
    expect(o.guardarCodigo).toHaveBeenLastCalledWith('a', 'otro');
    eleccion = 'cancel';
    await practica.reiniciar();
    expect(doc).toBe('otro');
    eleccion = 'ok';
    await practica.reiniciar();
    expect(doc).toBe(HOLA);
    expect(o.guardarCodigo).toHaveBeenLastCalledWith('a', null);
  });

  it('si deja el código como estaba, no queda guardada la versión a medias (REQ-19)', async () => {
    await practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA });
    escribir(HOLA.replace('hola', 'hol'));
    expect(o.guardarCodigo).toHaveBeenCalledTimes(1);
    escribir(HOLA);
    expect(o.guardarCodigo).toHaveBeenLastCalledWith('a', null);
  });

  it('abrir dos códigos seguidos crea un solo editor, con el último (REQ-09)', async () => {
    const crear = vi.spyOn(o, 'crearEditor');
    const dos = [practica.abrir({ id: 'a', titulo: 'Uno', codigo: HOLA }), practica.abrir({ id: 'b', titulo: 'Dos', codigo: SUMA })];
    await Promise.all(dos);
    expect(crear).toHaveBeenCalledTimes(1);
    expect(doc).toBe(SUMA);
  });

  it('un doble clic en «Abrir en el editor» no da error mientras se carga el editor (REQ-09)', async () => {
    const crear = o.crearEditor;
    o.crearEditor = async (...args) => { await new Promise((listo) => { setTimeout(listo, 20); }); return crear(...args); };
    const uno = { id: 'a', titulo: 'Uno', codigo: HOLA };
    const primera = practica.abrir(uno);
    await esperar();
    await expect(Promise.all([primera, practica.abrir(uno)])).resolves.toEqual(['a', 'a']);
  });

  it('el estado para el tutor no lleva la solución; si funciona, pide explicarlo', async () => {
    await practica.abrir({ id: 'e', titulo: 'x', codigo: SUMA, tests: PRUEBAS, solucion: 'SECRETO' });
    expect(JSON.stringify(practica.estado())).not.toContain('SECRETO');
    boton('practica.pedirAyuda').click();
    expect(o.pedirAyuda).toHaveBeenLastCalledWith('pista');
    await practica.ejecutar();
    boton('practica.pedirExplicacion').click();
    expect(o.pedirAyuda).toHaveBeenLastCalledWith('explicar');
    escribir(`${SUMA} `);
    expect(visible('practica.pedirAyuda')).toBe(true);
  });

  it('el programa completo separa lo del alumno de las pruebas', async () => {
    await practica.abrir({ id: 'e', titulo: 'x', codigo: SUMA, tests: PRUEBAS });
    practica.alternarContexto();
    expect(panel.querySelector('.es-tuyo code').textContent).toBe(SUMA.trimEnd());
    expect(panel.querySelector('.es-curso code').textContent).toBe(PRUEBAS.trimEnd());
  });

  it('mostrar() sin código abierto explica cómo abrir uno', () => {
    practica.mostrar();
    expect(panel.querySelector('.practica-vacio').classList.contains('hidden')).toBe(false);
  });
});

describe('código de la IA', () => {
  const PELIGRO = HOLA.replace('System.out.println("hola");', 'new ProcessBuilder("x").start();');

  it('un código recién abierto no tiene cambios, aunque el editor le ponga o le quite la cabecera del fichero', async () => {
    const texto = 'public class A {\n    int x;\n}\n';
    await practica.abrir({ id: 'c1', titulo: 'A', codigo: `// A.java\n${texto}` });
    escribir(texto.trimEnd());
    expect(practica.hayCambios()).toBe(false);
    escribir(texto.replace('x', 'y'));
    expect(practica.hayCambios()).toBe(true);
  });

  it('no se guarda, y si hace cosas delicadas pregunta una sola vez', async () => {
    eleccion = 'cancel';
    await practica.abrir({ id: 'ia-1', titulo: 'IA', codigo: PELIGRO, origen: 'ia' });
    expect(practica.hayCambios()).toBe(false);
    escribir(`${PELIGRO} `);
    expect(o.guardarCodigo).not.toHaveBeenCalled();
    expect(practica.cambiosSinGuardar()).toBe(true);
    await practica.ejecutar();
    expect(ejecutar).not.toHaveBeenCalled();
    eleccion = 'ok';
    await practica.ejecutar();
    await practica.ejecutar();
    expect(o.confirmar).toHaveBeenCalledTimes(2);
    expect(ejecutar).toHaveBeenCalledTimes(2);
  });

  it('el mismo código en el curso no pregunta', async () => {
    await practica.abrir({ id: 'c', titulo: 'Curso', codigo: PELIGRO });
    await practica.ejecutar();
    expect(o.confirmar).not.toHaveBeenCalled();
  });

  it('el enunciado pinta el `código` como código, nunca como HTML', async () => {
    await practica.abrir({ id: 'ia-2', titulo: 'IA', codigo: SUMA, tests: PRUEBAS, enunciado: 'Usa `sumar` <img src=x>', origen: 'ia' });
    const nodo = panel.querySelector('.practica-enunciado');
    expect(nodo.querySelector('code').textContent).toBe('sumar');
    expect(nodo.querySelector('img')).toBeNull();
  });
});
