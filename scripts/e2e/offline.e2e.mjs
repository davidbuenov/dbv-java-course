// =============================================================================
// dbv-java-course — Banco e2e: el curso funciona sin conexión
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// RNF-02: teoría, diagramas, retos de respuesta cerrada y progreso funcionan sin red; la ejecución, con Rust local.
// Se mide mirando TODAS las direcciones que pide la página (ninguna fuera de la propia app) y simulando que el
// Playground no responde.
//
// @spec RNF-02, REQ-08

import { abrirBanco, launch } from './harness.mjs';

const { appDir, ok, cerrar } = abrirBanco({ java: true });


const h = await launch({ appDir, docPath: 'C:/demo/x.md', docContent: '', extraInvoke: JSON.stringify({ exercise_workspace: 'C:/ejercicios' }), width: 1280, height: 800 });
try {
  await h.sleep(1200);
  await h.abrirCapitulo();
  // Cualquier intento de salir a la red falla, como sin conexión.
  await h.eval(`window.__fuera = []; const real = window.fetch.bind(window); window.fetch = async (url, init) => { if (!String(url).startsWith(location.origin) && !String(url).startsWith('curso/') && !String(url).startsWith('/')) { window.__fuera.push(String(url)); throw new TypeError('Failed to fetch'); } return real(url, init); }`);

  const lectura = await h.eval(`return { teoria: document.querySelectorAll('.bloque-teoria .bloque-svg svg').length, diagrama: Boolean(document.querySelector('.bloque-diagrama .bloque-svg svg')), retos: document.querySelectorAll('.bloque-reto, .bloque-ejercicio').length }`);
  ok('sin red se lee la teoría, el diagrama y están los retos', lectura.teoria >= 3 && lectura.diagrama && lectura.retos === 4, JSON.stringify(lectura));

  await h.eval(`const r = document.querySelector('.bloque-reto'); r.querySelector('input[value="no-compila"]').click(); [...r.querySelectorAll('button')].find((b) => /comprobar|check/i.test(b.textContent)).click(); [...document.querySelectorAll('.bloque-diagrama button')].find((b) => /siguiente|next/i.test(b.textContent)).click()`);
  await h.sleep(300);
  const respondido = await h.eval(`return { resultado: document.querySelector('.reto-resultado').textContent, paso: document.querySelector('.diagrama-cuenta').textContent }`);
  ok('un reto de respuesta cerrada y el diagrama por pasos funcionan', /Correcto/.test(respondido.resultado) && /2/.test(respondido.paso), JSON.stringify(respondido));

  await h.reload();

  await h.abrirCapitulo();
  ok('el progreso sigue ahí tras reabrir', (await h.eval(`return /Resuelto/.test(document.querySelector('.bloque-reto .reto-estado').textContent)`)) === true);

  // Ejecutar no necesita la red: el Java va dentro de la app.
  await h.pulsar('.bloque-codigos', 'editor');
  await h.hasta(`document.querySelector('#practica .cm-content')`);
  await h.sleep(300);
  await h.pulsar('#practica', '^ejecutar');
  ok('sin red se compila y se ejecuta', await h.hasta(`/hola desde Java/.test(document.querySelector('#practica [role="log"]').textContent)`, 20_000));
  ok('y el resto del curso sigue funcionando', (await h.eval(`document.querySelector('#practica .practica-cabecera button').click(); return document.querySelectorAll('.bloque').length > 3`)) === true);

  const externas = h.peticiones().filter((u) => !/^(http:\/\/127\.0\.0\.1|data:|blob:)/.test(u));
  ok('la app no pidió ninguna dirección externa por su cuenta', externas.length === 0, JSON.stringify(externas));
  const errs = h.errors();
  ok('sin excepciones ni console.error', errs.length === 0, JSON.stringify(errs.slice(0, 3)));
} finally {
  await h.close();
}

cerrar();
