// =============================================================================
// dbv-java-course — Capturas de la app para la Microsoft Store
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: `npm run java`, `npm run curso` y después `npm run capturas [-- --solo 05]`.
// Deja en `docs/screenshots/` diez PNG de 1920×1080 (la Store pide 1366×768 o más y admite diez).
//
// Usa el banco e2e (Edge sin ventana) sobre el curso real ya construido. Java compila y ejecuta de verdad; lo único
// preparado es la respuesta del tutor (`PISTA`), porque depende de la IA que conecte cada uno.
//
// @spec REQ-25

import { existsSync, mkdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { hayJava, launch } from '../e2e/harness.mjs';

const RAIZ = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const SALIDA = path.join(RAIZ, 'docs/screenshots');
const [ANCHO, ALTO, ESCALA] = [1600, 900, 1.2]; // → 1920×1080
const posicion = process.argv.indexOf('--solo');
const SOLO = posicion > 0 ? process.argv[posicion + 1] : null;

// ── Lo que ha escrito el alumno en «El huerto con sed» ───────────────────────────────────────────────────────────
const huerto = (final) => `public class Huerto {
    static int secas(int[] humedades, int limite) {
        int cuenta = 0;
        for (int i = 0; i < humedades.length; i++) {
            if (humedades[i] < limite) {
                cuenta = cuenta + 1;
            }
        }
        return cuenta;
    }

    static int primeraSeca(int[] humedades, int limite) {
        for (int i = 0; i < humedades.length; i++) {
            if (humedades[i] < limite) {
                return i;
            }
        }${final}
    }

    static void regar(int[] humedades, int cantidad) {
        for (int i = 0; i < humedades.length; i++) {
            humedades[i] = Math.min(100, humedades[i] + cantidad);
        }
    }
}
`;
const SIN_RETURN = huerto('');
const RESUELTO = huerto('\n        return -1;');

const PISTA = 'El compilador dice `missing return statement` y señala la llave que cierra `primeraSeca`.\n\nTu bucle devuelve `i` cuando encuentra una planta seca. Eso está bien. Ahora imagina un huerto **recién regado**: el bucle termina y nadie ha devuelto nada.\n\n¿Qué tendría que contestar el método en ese caso? Vuelve a leer el enunciado, que lo dice.\n\nMi hijo contestaría «pues ninguna, papá». Por una vez, va bien encaminado.';

// ── Ayudas ───────────────────────────────────────────────────────────────────────────────────────────────────────
const bloque = (id) => `#capitulo [data-id="${id}"]`;
const nodo = (selector) => `document.querySelector(${JSON.stringify(selector)})`;
const ESTADO = `${nodo('.practica-estado')}.textContent`;

async function esperar(h, condicion, que, ms = 20_000) {
  if (!await h.hasta(condicion, ms)) throw new Error(`no ha llegado: ${que}`);
}
async function abrir(h, id) {
  await esperar(h, nodo(`#indice [data-capitulo="${id}"]`), `el capítulo ${id} en el índice`);
  await h.eval(`${nodo(`#indice [data-capitulo="${id}"]`)}.click()`);
  await esperar(h, `document.querySelectorAll('#capitulo .bloque').length > 3 && [...document.querySelectorAll('#capitulo .bloque-svg')].every((b) => b.querySelector('svg'))`, 'el capítulo pintado');
  await h.sleep(900);
}
/** Desplaza solo el panel del capítulo, no la ventana. */
const llevarA = (h, expresion, margen = 24) => h.eval(`const n = ${expresion}; if (!n) throw new Error('falta un elemento de la escena'); const p = n.closest('.panel-cuerpo') ?? n.closest('.panel'); p.scrollTop += n.getBoundingClientRect().top - p.getBoundingClientRect().top - ${margen}`);
const cerrarIndice = (h) => h.eval(`const b = document.querySelector('.mode-switcher__button[data-panel="indice"]'); if (b?.getAttribute('aria-pressed') === 'true') b.click()`);
const editorListo = (h) => esperar(h, nodo('#practica .cm-content'), 'el editor');

async function comprobarHuerto(h, hecho) {
  await abrir(h, 'arrays');
  await cerrarIndice(h);
  await h.pulsar(bloque('arrays-riego'), 'editor');
  await editorListo(h);
  await h.sleep(500);
  await llevarA(h, nodo(bloque('arrays-riego')));
  await h.pulsar('#practica', '^comprobar');
  await esperar(h, hecho, 'el resultado de Comprobar');
}

const ESCENAS = [
  {
    n: '01', nombre: 'portada',
    async hacer(h) { await h.sleep(2500); },
  },
  {
    n: '02', nombre: 'dialogo',
    async hacer(h) {
      await abrir(h, 'referencias');
      await llevarA(h, `[...document.querySelectorAll('#capitulo .bloque')].find((b) => /mando de la tele/.test(b.textContent))`, 120);
    },
  },
  {
    n: '03', nombre: 'varias-clases',
    async hacer(h) {
      await abrir(h, 'referencias');
      await cerrarIndice(h);
      await h.eval(`[...document.querySelectorAll('[data-codigo="referencias-sorpresa"]')].find((b) => /editor/i.test(b.textContent)).click()`);
      await editorListo(h);
      await h.sleep(500);
      await h.pulsar('#practica', '^ejecutar');
      await esperar(h, `/50 y 50/.test(${nodo('#practica [role="log"]')}.textContent)`, 'la salida del programa');
    },
  },
  {
    n: '04', nombre: 'memoria', tema: 'light',
    async hacer(h) {
      await abrir(h, 'referencias');
      await llevarA(h, nodo(bloque('referencias-d1')), 120);
      for (let i = 0; i < 3; i += 1) {
        await h.pulsar(bloque('referencias-d1'), 'siguiente');
        await h.sleep(500);
      }
    },
  },
  {
    n: '05', nombre: 'error-explicado', codigo: SIN_RETURN,
    async hacer(h) {
      await comprobarHuerto(h, `/No compila/.test(${ESTADO})`);
      await llevarA(h, nodo('#practica .cm-content .cm-line:nth-of-type(12)'), 12);
    },
  },
  {
    n: '06', nombre: 'fias',
    async hacer(h) {
      await abrir(h, 'arrays');
      const reto = bloque('arrays-fias');
      const texto = `${nodo(reto)}.textContent`;
      await h.pulsar(reto, '^me fío$');
      await h.pulsar(reto, 'prueba de la IA');
      await esperar(h, `/es justo el caso/.test(${texto})`, 'la prueba de la IA');
      await h.pulsar(reto, 'pruebas del curso');
      await esperar(h, `/con este caso el código de la IA falla/.test(${texto})`, 'las pruebas del curso');
      await llevarA(h, nodo(reto));
    },
  },
  {
    n: '07', nombre: 'tutor-pista', codigo: SIN_RETURN,
    async hacer(h) {
      await comprobarHuerto(h, `/No compila/.test(${ESTADO})`);
      await h.pulsar('#practica', 'tutor');
      await esperar(h, `/bien encaminado/.test(${nodo('.ai-msg--assistant')}?.textContent ?? '')`, 'la pista del tutor');
      await llevarA(h, nodo(bloque('arrays-riego')));
    },
  },
  {
    n: '08', nombre: 'comparar', codigo: RESUELTO,
    async hacer(h) {
      await comprobarHuerto(h, `/Resuelto/.test(${ESTADO})`);
      await h.pulsar('#practica', 'comparar con la solución');
      await esperar(h, `!${nodo('.practica-comparar')}.classList.contains('hidden')`, 'la comparación');
    },
  },
  {
    n: '09', nombre: 'repartir',
    async hacer(h) {
      await abrir(h, 'composicion');
      const reto = bloque('composicion-tarjetas');
      await h.eval(`['Cancion', 'Main', 'Lista', 'Main'].forEach((v, i) => { const s = document.querySelectorAll(${JSON.stringify(`${reto} select`)})[i]; s.value = v; s.dispatchEvent(new Event('change', { bubbles: true })); })`);
      await h.pulsar(reto, 'comprobar');
      await llevarA(h, nodo(reto));
    },
  },
  {
    n: '10', nombre: 'reto-baby', hablan: true,
    async hacer(h) {
      await abrir(h, 'arrays');
      const reto = bloque('arrays-foreach');
      await llevarA(h, nodo(reto));
      await h.eval(`const c = document.querySelector(${JSON.stringify(`${reto} textarea, ${reto} input`)}); c.value = '0 y 0'; c.dispatchEvent(new Event('input', { bubbles: true }))`);
      await h.pulsar(reto, 'comprobar');
      await h.sleep(1200);
    },
  },
];

// ── El navegador ─────────────────────────────────────────────────────────────────────────────────────────────────
const CONEXION = { id: 'c1', name: 'Ollama · qwen3:8b', provider: 'ollama', baseUrl: 'http://localhost:11434', model: 'qwen3:8b', hasKey: false, contextTokens: 32768, supportsTools: true, supportsImages: false };
const RESPUESTAS = JSON.stringify({
  ai_connections: { connections: [CONEXION], active: 'c1', showAi: true },
  ai_providers: [{ provider: 'ollama', baseUrl: 'http://localhost:11434', cloud: false, contextTokens: 32768, maxOutputTokens: 4096 }],
  ai_detect: { servers: [{ provider: 'ollama', running: true, models: ['qwen3:8b'] }], tools: [] },
  ai_list_files: [],
  exercise_workspace: 'C:/ejercicios',
});
const TUTOR = `((cmd, args) => {
  if (cmd !== 'ai_chat') return undefined;
  const emitir = (evento, ms) => setTimeout(() => window.__emit('ai-stream', { requestId: args.requestId, ...evento }), ms);
  emitir({ type: 'text', text: ${JSON.stringify(PISTA)} }, 20);
  emitir({ type: 'done', stopReason: 'end_turn' }, 60);
  return null;
})`;

/** Un alumno a mitad de curso, con un reto para repasar hoy. */
function progreso(codigo) {
  const ahora = Date.now();
  const dia = 86_400_000;
  const capitulos = ['introduccion', 'primer-programa', 'variables', 'decisiones', 'bucles', 'metodos', 'arrays', 'modelo', 'responsabilidades', 'primera-clase', 'referencias'];
  const hechos = ['introduccion-reparto', 'introduccion-fias', 'primer-programa-predecir', 'primer-programa-tarjeta', 'variables-tipos', 'variables-mas', 'variables-pasos', 'decisiones-igual', 'decisiones-farmacia', 'bucles-vueltas', 'bucles-tabla', 'metodos-mult', 'metodos-imc', 'modelo-clase-objeto', 'primera-clase-this', 'primera-clase-cancion'];
  return {
    version: 2,
    visitados: Object.fromEntries(capitulos.map((c, i) => [c, ahora - (capitulos.length - i) * dia])),
    hechos: Object.fromEntries(hechos.map((id) => [id, { fecha: ahora - dia }])),
    codigos: codigo ? { 'arrays-riego': codigo } : {},
    repaso: { 'metodos-camino': { paso: 0, proxima: ahora - 3_600_000, capitulo: 'metodos' } },
    notas: {},
  };
}

async function capturar(escena) {
  const h = await launch({ appDir: path.join(RAIZ, 'src').replace(/\\/g, '/'), docPath: 'C:/curso/x.md', docContent: '', extraInvoke: RESPUESTAS, customInvoke: TUTOR, width: ANCHO, height: ALTO });
  try {
    await h.viewport(ANCHO, ALTO, ESCALA);
    const guardado = {
      'dbv-java-course:theme': escena.tema ?? 'dark',
      'dbv-java-course.personajes': 'animados',
      'dbv-java-course.progreso': JSON.stringify(progreso(escena.codigo)),
    };
    await h.eval(`localStorage.clear(); for (const [k, v] of Object.entries(${JSON.stringify(guardado)})) localStorage.setItem(k, v)`);
    await h.reload();
    await esperar(h, 'window.__personajes?.motor?.()', 'los personajes');
    await escena.hacer(h);
    // Enfocar algo puede desplazar la ventana entera: se deja como la ve el alumno.
    await h.eval(`window.scrollTo(0, 0); for (const p of document.querySelectorAll('.panel')) for (let n = p.parentElement; n; n = n.parentElement) n.scrollTop = 0`);
    await h.sleep(900);
    // Los bocadillos se van solos a los pocos segundos: aquí se quitan antes para que no tapen lo que enseña la captura.
    if (!escena.hablan) await h.eval(`document.head.append(Object.assign(document.createElement('style'), { textContent: '.personajes-bocadillo { display: none !important; }' }))`);
    const fichero = path.join(SALIDA, `${escena.n}-${escena.nombre}.png`);
    await h.screenshot(fichero);
    const errores = h.errors();
    if (errores.length) throw new Error(`la página ha dado errores: ${errores.slice(0, 2).join(' | ')}`);
    console.log(`  ok    ${path.relative(RAIZ, fichero)}`);
  } finally {
    await h.close();
  }
}

async function principal() {
  if (!hayJava() || !existsSync(path.join(RAIZ, 'src/curso/indice.json'))) throw new Error('faltan Java o el curso: npm run java y npm run curso');
  mkdirSync(SALIDA, { recursive: true });
  const pendientes = ESCENAS.filter((e) => !SOLO || e.n === SOLO);
  const turno = async () => {
    while (pendientes.length) {
      const escena = pendientes.shift();
      try {
        await capturar(escena);
      } catch (e) {
        console.error(`  FALLA ${escena.n}-${escena.nombre}: ${e.message}`);
        process.exitCode = 1;
      }
    }
  };
  await Promise.all([turno(), turno(), turno()]);
}

try { await principal(); } catch (e) { console.error(`capturas: ${e.message}`); process.exitCode = 1; }
