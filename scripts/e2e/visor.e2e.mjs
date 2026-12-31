// =============================================================================
// dbv-java-course — Banco del visor de capítulos
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Índice, teoría en SVG con su alternativa textual, tamaños de letra, tema claro y oscuro y diagramas por pasos, en el
// mismo motor que WebView2 (Edge/Chromium sin ventana).
//
// @spec REQ-03, REQ-04, REQ-05, REQ-20, RNF-03

import { abrirBanco, launch } from './harness.mjs';

const { appDir, ok, cerrar } = abrirBanco();

const h = await launch({ appDir, docPath: 'C:/demo/x.md', docContent: '', extraInvoke: JSON.stringify({ exercise_workspace: 'C:/ejercicios' }), width: 1280, height: 800 });
try {
  await h.sleep(1200);
  await h.abrirCapitulo();
  const base = await h.eval(`return {
    indice: [...document.querySelectorAll('#indice button')].map((b) => b.textContent),
    actual: document.querySelector('#indice [aria-current="page"]')?.textContent,
    tipos: [...document.querySelectorAll('#capitulo > .bloque')].map((b) => b.className.replace('bloque ', '')),
    svgs: document.querySelectorAll('.bloque-teoria .bloque-svg svg').length,
    ocultos: [...document.querySelectorAll('.bloque-svg')].every((d) => d.getAttribute('aria-hidden') === 'true'),
    alt: document.querySelector('.bloque-teoria .solo-lectores').textContent.includes('lista de'),
    anuncio: document.getElementById('anuncio').textContent,
    alto: document.querySelector('.bloque-teoria .bloque-svg svg').getBoundingClientRect().height,
  }`);
  ok('el índice lista el capítulo y lo marca como abierto', base.indice.length === 1 && /Capítulo de prueba/.test(base.actual), JSON.stringify(base.indice));
  ok('teoría y elementos salen en orden', JSON.stringify(base.tipos) === JSON.stringify(['bloque-teoria', 'bloque-reto', 'bloque-teoria', 'bloque-ejercicio', 'bloque-teoria', 'bloque-diagrama', 'bloque-teoria', 'bloque-reto', 'bloque-teoria', 'bloque-reto', 'bloque-teoria']), JSON.stringify(base.tipos));
  ok('cada bloque de teoría pinta su SVG y lo oculta a los lectores', base.svgs === 6 && base.ocultos);
  ok('la alternativa textual está en la página', base.alt);
  ok('se anuncia el capítulo abierto', base.anuncio.includes('Capítulo de prueba'), base.anuncio);
  ok('el SVG tiene altura real (los glifos compartidos se resuelven)', base.alto > 20, String(base.alto));
  const pintados = await h.eval(`const svg = document.querySelector('.bloque-teoria .bloque-svg svg'); const usos = [...svg.querySelectorAll('use')]; return { usos: usos.length, sinGlifo: usos.filter((u) => !document.getElementById((u.getAttribute('xlink:href') || u.getAttribute('href')).slice(1))).length }`);
  ok('todos los glifos que usa una página existen en el documento', pintados.usos > 0 && pintados.sinGlifo === 0, JSON.stringify(pintados));

  await h.eval(`DBVThemes.setTheme('light')`);
  await h.sleep(600);
  const claro = await h.eval(`return document.querySelector('.bloque-svg svg').innerHTML.includes('#1f2328')`);
  await h.eval(`DBVThemes.setTheme('dark')`);
  await h.sleep(600);
  const oscuro = await h.eval(`return document.querySelector('.bloque-svg svg').innerHTML.includes('#e6edf3')`);
  // Las páginas no llevan fondo propio (se ve el del tema), así que la variante se reconoce por el color del texto.
  ok('con un tema oscuro el visor pide la variante oscura', claro && oscuro, JSON.stringify({ claro, oscuro }));

  // Tamaño real de la letra: la variante «ampliada» (página de 255 pt) usa 16 pt y la normal, 11 pt.
  const letra = () => h.eval(`const svg = document.querySelector('.bloque-teoria .bloque-svg svg'); const pagina = svg.viewBox.baseVal.width; const normal = pagina > 400; return { normal, px: Math.round(svg.getBoundingClientRect().width / pagina * (normal ? 11 : 16) * 10) / 10 }`);
  const zoomContenido = (texto, veces) => h.eval(`const b = [...document.querySelectorAll('.panel[data-panel=contenido] .zoom__btn')].find((x) => x.textContent === '${texto}'); for (let i = 0; i < ${veces}; i += 1) b.click();`);
  const al100 = await letra();
  await zoomContenido('−', 3);
  await h.sleep(500);
  const al70 = await letra();
  ok('reducir el zoom al 70 % reduce la letra y no cambia a la de texto grande', al100.normal && al70.normal && al70.px < al100.px * 0.75, JSON.stringify({ al100, al70 }));
  await zoomContenido('↔', 1);
  const porAncho = [];
  for (const ancho of [1200, 1100, 1000, 900, 800, 700, 600, 480, 360]) {
    await h.viewport(ancho, 800);
    // Se espera a que la página se recoloque: con el equipo cargado, 350 ms fijos medían a medias. Si no llega, falla igual.
    await h.sleep(350);
    await h.hasta(`(() => { const svg = document.querySelector('.bloque-teoria .bloque-svg svg'); if (!svg) return false; const pagina = svg.viewBox.baseVal.width; const px = svg.getBoundingClientRect().width / pagina * (pagina > 400 ? 11 : 16); return px >= 12 && px <= 21; })()`, 5000);
    porAncho.push({ ancho, ...(await letra()) });
  }
  ok('al estrechar el panel la letra nunca se dispara (12 a 21 px) y acaba en texto grande', porAncho.every((l) => l.px >= 12 && l.px <= 21) && !porAncho.at(-1).normal, JSON.stringify(porAncho));

  await h.viewport(360, 640);
  await h.sleep(700);
  const estrecho = await h.eval(`const svg = document.querySelector('.bloque-svg svg'); return { ancho: Math.round(svg.getBoundingClientRect().width), dentro: svg.getBoundingClientRect().right <= innerWidth + 1, desborda: document.documentElement.scrollWidth > innerWidth + 1 }`);
  ok('a 360 px la teoría cabe sin desplazamiento horizontal de la página (variante ampliada)', estrecho.dentro && !estrecho.desborda, JSON.stringify(estrecho));
  const d1 = await h.eval(`const d = document.querySelector('.bloque-diagrama'); return { leyenda: d.querySelector('.diagrama-leyenda').textContent, svg: d.querySelectorAll('.bloque-svg svg').length, oculto: d.querySelector('.bloque-svg').getAttribute('aria-hidden'), cuenta: d.querySelector('.diagrama-cuenta').textContent, anterior: [...d.querySelectorAll('button')][0].disabled, alto: d.querySelector('.bloque-svg svg').getBoundingClientRect().height }`);
  ok('el diagrama enseña el primer paso con su leyenda y un solo SVG', /Antes/.test(d1.leyenda) && d1.svg === 1 && d1.oculto === 'true' && d1.anterior === true && d1.alto > 20, JSON.stringify(d1));
  await h.eval(`[...document.querySelectorAll('.bloque-diagrama button')].find((b) => /siguiente|next/i.test(b.textContent)).click()`);
  const d2 = await h.eval(`const d = document.querySelector('.bloque-diagrama'); return { leyenda: d.querySelector('.diagrama-leyenda').textContent, cuenta: d.querySelector('.diagrama-cuenta').textContent, siguiente: [...d.querySelectorAll('button')][1].disabled }`);
  ok('«Paso siguiente» cambia la leyenda y se desactiva en el último', /Después/.test(d2.leyenda) && /2/.test(d2.cuenta) && d2.siguiente === true, JSON.stringify(d2));
  // Diálogo: en la alternativa textual, con el nombre de quien habla.
  const dlg = await h.eval(`return [...document.querySelectorAll('.capitulo .solo-lectores')].map((n) => n.textContent).join(' ')`);
  ok('el diálogo se lee con el nombre de quien habla', /Baby Rust:\s*Yo ya lo sabía/.test(dlg) && /Profesor Rust:/.test(dlg), dlg.slice(0, 200));
  const errs = h.errors();
  ok('sin excepciones ni console.error', errs.length === 0, JSON.stringify(errs.slice(0, 3)));
} finally {
  await h.close();
}

cerrar();
