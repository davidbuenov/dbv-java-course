// =============================================================================
// dbv-java-course — Banco del curso de verdad: todos los capítulos, uno a uno
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Abre cada capítulo de `src/curso/` (`npm run curso`) y comprueba lo que solo se ve pintado: que toda la teoría se dibuja,
// que a 360 px nada se sale por la derecha y que axe no encuentra fallos con un tema claro y uno oscuro.
//
// @spec REQ-01, REQ-04, RNF-03

import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { abrirBanco, launch } from './harness.mjs';

const AXE = readFileSync(createRequire(import.meta.url).resolve('axe-core/axe.min.js'), 'utf8');
const REGLAS = ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22a', 'wcag22aa', 'best-practice'];
const { appDir, ok, cerrar } = abrirBanco({ real: true });
const [parte, partes] = (process.env.E2E_PARTE ?? '1/1').split('/').map(Number);

const h = await launch({ appDir, docPath: 'x.md', docContent: '', width: 1280, height: 900 });
try {
  await h.eval(`${AXE}\n;window.axe = window.axe || axe; document.documentElement.style.setProperty('--transition', '0ms')`);
  await h.hasta(`document.querySelectorAll('#indice button').length > 1`);
  const cuantos = await h.eval(`return document.querySelectorAll('#indice button').length`);
  ok('el índice trae el curso entero', cuantos >= 32, String(cuantos));
  for (let i = parte - 1; i < cuantos; i += partes) {
    await h.viewport(1280, 900);
    const titulo = await h.eval(`const b = document.querySelectorAll('#indice button')[${i}]; DBVThemes.setTheme('light'); b.click(); return b.textContent.trim().slice(0, 60)`);
    await h.hasta(`document.querySelectorAll('#indice button')[${i}].getAttribute('aria-current') === 'page' && document.querySelector('#capitulo .bloque')`);
    await h.sleep(150);
    const pintado = await h.eval(`const svgs = [...document.querySelectorAll('#capitulo .bloque-svg svg')]; const usos = [...document.querySelectorAll('#capitulo .bloque-svg use')];
      return { svgs: svgs.length, bajos: svgs.filter((s) => s.getBoundingClientRect().height < 12).length, sinGlifo: usos.filter((u) => !document.getElementById((u.getAttribute('xlink:href') || u.getAttribute('href')).slice(1))).length }`);
    const fallos = [];
    if (!pintado.svgs || pintado.bajos || pintado.sinGlifo) fallos.push(`pintado ${JSON.stringify(pintado)}`);
    // Cada código, con sus botones pegados debajo: al leer «ábrelo en el editor» tienen que estar a la vista.
    const lejos = await h.eval(`return [...document.querySelectorAll('.bloque-teoria')].filter((s) => { const b = s.querySelector('.bloque-codigos'); return b && (new Set([...b.children].map((x) => x.dataset.codigo)).size > 1 || b.getBoundingClientRect().top - s.querySelector('svg').getBoundingClientRect().bottom > 12); }).map((s) => s.querySelector('[data-codigo]').dataset.codigo)`);
    if (lejos.length) fallos.push(`botones lejos de su código: ${lejos.join(', ')}`);
    for (const tema of ['light', 'dark']) {
      await h.eval(`DBVThemes.setTheme('${tema}')`);
      await h.sleep(150);
      fallos.push(...await h.eval(`const r = await axe.run(document.getElementById('capitulo'), { runOnly: { type: 'tag', values: ${JSON.stringify(REGLAS)} } });
        return r.violations.map((v) => '${tema} ' + v.id + ' · ' + v.nodes.length + ' · ' + v.nodes[0].target.join(' ') + ' · ' + (v.nodes[0].any[0]?.message ?? v.help))`));
    }
    await h.viewport(360, 740);
    await h.sleep(250);
    const fuera = await h.eval(`return [...document.querySelectorAll('#capitulo *')].filter((n) => { const r = n.getBoundingClientRect(); return r.width > 0 && r.height > 0 && r.right > innerWidth + 1 && !n.closest('svg svg *') && !n.parentElement.closest('pre, .solo-lectores, svg'); }).slice(0, 3).map((n) => n.tagName + '.' + n.className + ' ' + Math.round(n.getBoundingClientRect().right))`);
    if (fuera.length) fallos.push(`a 360 px se sale: ${fuera.join(', ')}`);
    ok(titulo, fallos.length === 0, fallos.join('\n        '));
  }
  if (parte === partes) {
    await h.viewport(1280, 900);
    await h.eval(`window.__abiertos = []; window.__TAURI__.opener = { openUrl: async (u) => { window.__abiertos.push(u); } }; [...document.querySelectorAll('#indice button')].find((b) => /Apéndices/.test(b.textContent)).click()`);
    await h.hasta(`document.querySelector('.solo-lectores a')`);
    await h.sleep(500); // al abrir, el visor lleva el foco al capítulo
    const enlaces = await h.eval(`const arriba = document.querySelector(".topbar").getBoundingClientRect().top; document.querySelector('.bloque-svg a').dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true })); const a = document.querySelector('.solo-lectores a'); a.focus(); const r = a.getBoundingClientRect(); a.click(); return { fija: document.querySelector(".topbar").getBoundingClientRect().top === arriba, abiertos: window.__abiertos, sigue: Boolean(document.querySelector('#capitulo .bloque')), visto: document.elementFromPoint(r.x + r.width / 2, r.y + r.height / 2) === a }`);
    ok('los enlaces se abren en el navegador, no en la ventana del curso, y se ven al enfocarlos', enlaces.abiertos.length === 2 && enlaces.sigue && enlaces.visto && enlaces.fija, JSON.stringify(enlaces));
  }
  const errores = h.errors();
  ok('sin excepciones ni console.error', errores.length === 0, JSON.stringify(errores.slice(0, 3)));
} finally {
  await h.close();
}
cerrar();
