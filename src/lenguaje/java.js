// =============================================================================
// dbv-java-course — Lo que la app sabe de Java: ficheros de un programa, clase principal y nombres
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Un programa se guarda como UN texto. Si tiene varios ficheros, una línea `// Paciente.java` empieza cada uno; sin
// esa línea, el nombre sale de la clase. Así el progreso, el tutor, la teoría y el servidor MCP manejan un solo texto,
// y el editor y el ejecutor trabajan con la lista. La misma regla está en Rust (`runner.rs`, `split_files`).
//
// Lo usan la app (script clásico) y los scripts de `scripts/curso/` (lo importan y leen `globalThis.DBVJava`).
//
// @spec REQ-09, REQ-10

(() => {
  'use strict';

  const TROZO = /^[\p{L}_$][\p{L}\p{N}_$]*$/u;
  const RESERVADO = /^(con|prn|aux|nul|com\d|lpt\d)$/i;
  const MARCA = /^\/\/ (\S+\.(?:java|txt|csv))\s*$/u;
  const ok = (value) => ({ ok: true, value });
  const err = (error) => ({ ok: false, error });

  const esJava = (ruta) => ruta.endsWith('.java');
  /** `clinica/Paciente.java` → `Paciente`. */
  const nombreDe = (ruta) => ruta.slice(ruta.lastIndexOf('/') + 1, ruta.lastIndexOf('.'));

  /** «Paciente» o «clinica/Paciente.java» → ruta normalizada (las tildes, en un solo carácter). También `citas.txt`. */
  function normalizarRuta(texto) {
    const limpio = String(texto).trim().normalize('NFC');
    const ruta = /\.(java|txt|csv)$/.test(limpio) ? limpio : `${limpio}.java`;
    const sinExtension = ruta.slice(0, ruta.lastIndexOf('.'));
    const partes = esJava(ruta) ? sinExtension.split('/') : [sinExtension];
    const malo = partes.find((p) => !TROZO.test(p) || RESERVADO.test(p));
    return malo === undefined ? ok(ruta) : err(`«${malo}» no vale como nombre: usa letras, números y _, y empieza por una letra.`);
  }

  /** Cambia comentarios y textos por espacios, sin mover las líneas, para que no cuenten como código. */
  function soloCodigo(texto) {
    return String(texto).replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"""[\s\S]*?"""|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'/g, (t) => t.replace(/[^\n]/g, ' '));
  }

  /** Tipos de primer nivel de un fichero, en orden: `[{nombre, publico}]`. */
  function tipos(texto) {
    const patron = /[{}]|(\bpublic\s+)?(?:\b(?:abstract|final|sealed|non-sealed|strictfp)\s+)*(?:\bclass|\binterface|\benum|\brecord|@interface)\s+([\p{L}_$][\p{L}\p{N}_$]*)/gu;
    const hallados = [];
    let nivel = 0;
    for (const m of soloCodigo(texto).matchAll(patron)) {
      if (m[0] === '{') nivel += 1;
      else if (m[0] === '}') nivel -= 1;
      else if (nivel === 0) hallados.push({ nombre: m[2], publico: Boolean(m[1]) });
    }
    return hallados;
  }

  const tipoPublico = (texto) => tipos(texto).find((t) => t.publico)?.nombre;

  /** El nombre que debería llevar un texto sin nombre: su clase pública, la que tiene `main` o la primera. */
  function rutaPara(texto) {
    const lista = tipos(texto);
    const elegido = lista.find((t) => t.publico) ?? lista.find((t) => claseConMain(texto) === t.nombre) ?? lista[0];
    return `${elegido?.nombre ?? 'Principal'}.java`;
  }

  /** Clase de primer nivel que contiene `main`, o `undefined`. Sin clase (forma corta de Java 25), cadena vacía. */
  function claseConMain(texto) {
    const patron = /[{}]|(?:\bclass|\binterface|\benum|\brecord)\s+([\p{L}_$][\p{L}\p{N}_$]*)|\bvoid\s+main\s*\(/gu;
    let nivel = 0;
    let clase = '';
    let hallada;
    for (const m of soloCodigo(texto).matchAll(patron)) {
      if (m[0] === '{') nivel += 1;
      else if (m[0] === '}') {
        nivel -= 1;
        if (nivel === 0) clase = '';
      } else if (m[1] && nivel === 0) clase = m[1];
      else if (!m[1] && nivel <= 1) hallada ??= clase;
    }
    return hallada;
  }

  /**
   * Parte un texto en sus ficheros: `[{ruta, texto, desde}]`. `desde` es la línea del texto completo en la que empieza
   * el fichero (la primera es la 1): sirve para saber a qué línea del conjunto corresponde un error.
   * @spec REQ-09
   */
  function separar(programa) {
    const lineas = String(programa).replace(/\r\n/g, '\n').split('\n');
    const ficheros = [];
    lineas.forEach((linea, i) => {
      const nombre = MARCA.exec(linea)?.[1];
      const ruta = nombre ? normalizarRuta(nombre) : null;
      if (ruta?.ok) ficheros.push({ ruta: ruta.value, lineas: [], desde: i + 2 });
      else {
        if (!ficheros.length && linea.trim()) ficheros.push({ ruta: null, lineas: [], desde: i + 1 });
        ficheros.at(-1)?.lineas.push(linea);
      }
    });
    return ficheros.map((f) => {
      const texto = f.lineas.join('\n').replace(/\n*$/, '\n');
      return { ruta: f.ruta ?? rutaPara(texto), texto, desde: f.desde };
    });
  }

  /** Lo contrario de `separar`. Un solo fichero con el nombre que le toca va sin línea de nombre. */
  function unir(ficheros) {
    const [primero] = ficheros;
    const solo = ficheros.length === 1 && rutaPara(primero.texto) === primero.ruta;
    return solo ? primero.texto : ficheros.map((f) => `// ${f.ruta}\n${f.texto.replace(/\n*$/, '\n')}`).join('');
  }

  /** Nombre completo de la clase que arranca el programa, o `null`. Con varias, la primera de la lista. */
  function principal(ficheros) {
    let hallada = null;
    for (const f of ficheros.filter((x) => esJava(x.ruta))) {
      const clase = claseConMain(f.texto);
      if (clase !== undefined && hallada === null) {
        const paquete = /^\s*package\s+([\p{L}\p{N}_$.]+)\s*;/mu.exec(soloCodigo(f.texto))?.[1];
        hallada = [paquete, clase || nombreDe(f.ruta)].filter(Boolean).join('.');
      }
    }
    return hallada;
  }

  /** ¿Lee del teclado? Es la misma regla que usa el ejecutor para el modo interactivo. */
  const leeTeclado = (ficheros) => ficheros.some((f) => esJava(f.ruta) && /System\.in|IO\.readln/.test(f.texto));

  /** Errores de `javac`: `Paciente.java:5: error: mensaje`, con la columna que marca el `^`. En Windows, Java termina las líneas con `\r\n`. @spec REQ-09, REQ-12 */
  function leerErrores(salida) {
    const errores = [];
    for (const linea of String(salida ?? '').split(/\r?\n/)) {
      const m = /^(.+?\.java):(\d+): error: (.*)$/.exec(linea);
      if (m) errores.push({ ruta: m[1].replaceAll('\\', '/'), linea: Number(m[2]), columna: 1, mensaje: m[3], detalle: [] });
      else if (errores.length && /^\s*\^\s*$/.test(linea)) errores.at(-1).columna = linea.indexOf('^') + 1;
      else if (errores.length && linea.trim()) errores.at(-1).detalle.push(linea);
    }
    return errores;
  }

  globalThis.DBVJava = Object.freeze({ separar, unir, principal, leeTeclado, leerErrores, normalizarRuta, soloCodigo, tipos, tipoPublico, claseConMain, rutaPara, nombreDe, esJava });
})();
