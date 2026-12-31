// =============================================================================
// dbv-java-course — Banco de pruebas de la interfaz en un navegador sin ventana
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Banco de pruebas de la interfaz: Edge/Chromium headless dirigido por CDP, con
// `window.__TAURI__` simulado. Es el mismo motor que WebView2, así que cubre lo
// que los tests de Node no ven (DOM, selección, scroll, menús, eventos reales de
// ratón y teclado). `src/` se sirve por HTTP, como lo sirve la app real: desde
// file:// Chromium bloquea el `import()` de módulos.
//
// Uso: ver `scripts/e2e/*.e2e.mjs` y `npm run test:e2e`.
import { spawn, spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import http from 'node:http';
import net from 'node:net';
import { readFile } from 'node:fs/promises';
import { resolverBinario } from '../curso/construir.mjs';
import { hayJava, probar } from '../curso/java.mjs';

const EDGE_CANDIDATES = [
  process.env.EDGE_PATH,
  'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe',
  'C:/Program Files/Microsoft/Edge/Application/msedge.exe',
  '/usr/bin/microsoft-edge',
  '/usr/bin/microsoft-edge-stable',
  '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge',
].filter(Boolean);
/** Ruta de Edge/Chromium (el mismo motor que WebView2), o `null` si no hay. */
export const findEdge = () => EDGE_CANDIDATES.find((candidate) => existsSync(candidate)) ?? null;
const EDGE = findEdge();
const AGENTE = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0';
/** Las máquinas del CI son más lentas: allí, el triple de margen antes de mirar. Solo alarga la espera, no relaja nada. */
export const MARGEN = process.env.CI ? 3 : 1;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

/** La política de contenido de la app real (`tauri.conf.json`): el banco la aplica para que una violación sea un fallo. */
const CSP = (() => {
  const conf = JSON.parse(readFileSync(new URL('../../src-tauri/tauri.conf.json', import.meta.url), 'utf8'));
  const csp = conf.app?.security?.csp;
  return typeof csp === 'string' ? csp : Object.entries(csp ?? {}).map(([k, v]) => `${k} ${v}`).join('; ');
})();

/**
 * Copia `src/` a una carpeta temporal con un curso dentro, sin ensuciar `src/curso/` (que no se versiona): el capítulo de
 * prueba (`tests/e2e/curso`) o, con `{ real: true }`, el curso de verdad ya construido (`npm run curso`).
 * Devuelve la ruta, o `null` si no hay Typst 0.15 (o, con `real`, si el curso no está construido).
 */
export function appConContenido(root, { real = false } = {}) {
  if (real) return existsSync(path.join(root, 'src/curso/indice.json')) ? path.join(root, 'src').replace(/\\/g, '/') : null;
  const hayTypst = /^typst 0\.15\./.test(spawnSync(resolverBinario('typst'), ['--version'], { encoding: 'utf8' }).stdout ?? '');
  let appDir = null;
  if (hayTypst) {
    const base = mkdtempSync(path.join(tmpdir(), 'dbv-app-'));
    cpSync(path.join(root, 'src'), path.join(base, 'src'), { recursive: true, filter: (de) => !de.startsWith(path.join(root, 'src/curso') + path.sep) || de.endsWith('.js') });
    cpSync(path.join(root, 'curso/comun'), path.join(base, 'curso/comun'), { recursive: true });
    cpSync(path.join(root, 'tests/e2e/curso/es'), path.join(base, 'curso/es'), { recursive: true });
    const run = spawnSync(process.execPath, [path.join(root, 'scripts/curso/construir.mjs'), '--raiz', path.join(base, 'curso'), '--salida', path.join(base, 'src/curso')], { encoding: 'utf8' });
    if (run.status === 0) appDir = path.join(base, 'src').replace(/\\/g, '/');
    else console.error(run.stderr);
  }
  return appDir;
}

/** Un puerto libre para depurar el navegador: así los bancos pueden ir a la vez. */
const puertoLibre = () => new Promise((listo) => {
  const s = net.createServer().listen(0, '127.0.0.1', () => { const { port } = s.address(); s.close(() => listo(port)); });
});

/** Lo que haría `runner_run` en la app: compila y ejecuta de verdad, con el Java del curso, y contesta con la misma forma. */
async function ejecutarJava({ files, main, stdin = '' }) {
  const r = await probar(files.map((f) => `// ${f.ruta}\n${f.texto}`), { main, entrada: stdin });
  return {
    success: r.exito, phase: r.compila ? 'run' : 'compile', stdout: r.stdout, stderr: r.stderr, exitCode: r.exito ? 0 : 1,
    timedOut: r.agotado, cancelled: false, truncated: false, limitSecs: 10, live: false,
    files: (r.creados ?? []).map((f) => ({ ruta: f.ruta, texto: f.texto })),
  };
}
export { hayJava };

/** Lo común de un banco: si falta algo para pasarlo, lo dice y acaba bien; si no, devuelve dónde está la app y cómo anotar. */
export function abrirBanco({ real = false, java = false } = {}) {
  const root = path.resolve(fileURLToPath(import.meta.url), '../../..');
  const falta = !EDGE ? 'Edge/Chromium (define EDGE_PATH para indicarlo)' : java && !hayJava() ? 'el Java del curso (npm run java)' : null;
  const appDir = falta ? null : appConContenido(root, { real });
  if (!appDir) {
    console.log(`Sin ${falta ?? (real ? 'el curso construido (npm run curso)' : 'Typst 0.15')}: se omite este banco.`);
    process.exit(process.env.CI ? 1 : 0); // en CI, no poder comprobar es un fallo
  }
  let fallos = 0;
  return {
    root, appDir,
    ok(nombre, bien, detalle = '') {
      console.log(`${bien ? '  ok ' : '  FALLA'} ${nombre}${bien || !detalle ? '' : ` — ${detalle}`}`);
      if (!bien) fallos += 1;
    },
    cerrar() {
      console.log(fallos ? `\n${fallos} fallos` : '\nTodo correcto');
      process.exit(fallos ? 1 : 0);
    },
  };
}

export async function launch({ appDir, docPath, docContent, extraInvoke = '{}', customInvoke = '(() => undefined)', width = 1400, height = 900, port = Number(process.env.E2E_PORT) || 0 }) {
  port ||= await puertoLibre();
  // Se sirve src/ por HTTP, como lo sirve la app real (tauri://localhost): desde file:// Chromium bloquea import() de módulos.
  const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.md': 'text/markdown', '.svg': 'image/svg+xml', '.png': 'image/png', '.webp': 'image/webp', '.glb': 'model/gltf-binary', '.woff2': 'font/woff2' };
  const server = http.createServer(async (req, res) => {
    try {
      if (req.method === 'POST' && req.url === '/__java') {
        const trozos = [];
        for await (const t of req) trozos.push(t);
        const r = await ejecutarJava(JSON.parse(Buffer.concat(trozos).toString('utf8')));
        res.writeHead(200, { 'content-type': 'application/json' });
        res.end(JSON.stringify(r));
        return;
      }
      const file = path.join(appDir, decodeURIComponent(new URL(req.url, 'http://x').pathname));
      const body = await readFile(file);
      res.writeHead(200, { 'content-type': MIME[path.extname(file)] || 'application/octet-stream', 'cache-control': 'no-store', 'content-security-policy': CSP });
      res.end(body);
    } catch { res.writeHead(404); res.end('no'); }
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const appUrl = `http://127.0.0.1:${server.address().port}/index.html`;
  // Un navegador de una ejecución anterior que siga escuchando en `port` haría que el banco midiera SU página vieja
  // (pasó: cientos de Edge sin cerrar daban errores y aciertos de otra ejecución). Mejor fallar claro.
  const busy = await fetch(`http://127.0.0.1:${port}/json/version`).then(() => true, () => false);
  if (busy) {
    server.close();
    throw new Error(`el puerto de depuración ${port} ya está en uso: cierra los Edge del banco que quedaron abiertos (perfil dbv-harness-*)`);
  }
  const profile = mkdtempSync(path.join(tmpdir(), 'dbv-harness-'));
  const proc = spawn(EDGE, [
    '--headless=new', `--remote-debugging-port=${port}`, `--user-data-dir=${profile}`,
    `--window-size=${width},${height}`, '--no-first-run', '--use-angle=swiftshader', '--enable-unsafe-swiftshader',
    // Un Windows: en macOS los menús se van a la barra del sistema, que aquí no existe.
    `--user-agent=${AGENTE}`, 'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });
  let quejas = '';
  proc.stderr.on('data', (d) => { quejas = (quejas + d).slice(-2000); });
  proc.on('error', (e) => { quejas += e.message; });
  let page;
  for (const fin = Date.now() + 60_000; !page && proc.exitCode === null && !proc.signalCode && Date.now() < fin;) {
    try { page = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((t) => t.type === 'page'); } catch {}
    if (!page) await sleep(250);
  }
  if (!page) {
    proc.kill();
    server.close();
    throw new Error(`el navegador no ha llegado a abrir (${proc.signalCode ?? proc.exitCode ?? 'sin respuesta en 60 s'}): ${quejas.trim() || 'sin mensajes'}`);
  }
  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((r) => (ws.onopen = r));
  let id = 0;
  const pending = new Map();
  const events = [];
  const peticiones = [];
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.method === 'Network.requestWillBeSent') peticiones.push(msg.params.request.url);
    if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
    else if (msg.method) events.push(msg);
  };
  const send = (method, params = {}) => new Promise((resolve, reject) => {
    const i = ++id;
    pending.set(i, (msg) => (msg.error ? reject(new Error(`${method}: ${msg.error.message}`)) : resolve(msg.result)));
    ws.send(JSON.stringify({ id: i, method, params }));
  });
  await send('Page.enable');
  await send('Runtime.enable');
  await send('Log.enable');
  await send('Network.enable');
  // E2E_LENTO=6 frena el procesador del navegador 6 veces: reproduce aquí la máquina del CI, que es más lenta.
  if (Number(process.env.E2E_LENTO) > 1) await send('Emulation.setCPUThrottlingRate', { rate: Number(process.env.E2E_LENTO) });
  await send('Emulation.setFocusEmulationEnabled', { enabled: true }); // como una ventana activa: sin esto `:focus` no se cumple
  const errors = [];
  const poll = () => { for (const e of events.splice(0)) {
    if (e.method === 'Runtime.exceptionThrown') errors.push(e.params.exceptionDetails.exception?.description || e.params.exceptionDetails.text);
    if (e.method === 'Log.entryAdded' && e.params.entry.source === 'security') errors.push('CSP: ' + e.params.entry.text);
    if (e.method === 'Runtime.consoleAPICalled' && ['error'].includes(e.params.type)) errors.push('console.error: ' + e.params.args.map((a) => a.value ?? a.description).join(' '));
  } return errors; };

  const mock = `
    (function () {
      const deep = () => new Proxy(function () {}, { get: (t, k) => (k === 'then' ? undefined : (k in t ? t[k] : deep())), apply: () => Promise.resolve(null) });
      const doc = ${JSON.stringify({ path: docPath, content: docContent, dir_path: path.posix.dirname(docPath), file_name: path.posix.basename(docPath) })};
      const calls = [];
      window.__calls = calls;
      const extra = ${extraInvoke};
      const custom = ${customInvoke};
      const listeners = {};
      window.__emit = (name, payload) => (listeners[name] || []).forEach((cb) => cb({ payload }));
      window.__chat = [];
      const T = deep();
      T.core = {
        invoke: (cmd, args) => {
          calls.push([cmd, args]);
          const custom_result = custom(cmd, args);
          if (custom_result !== undefined) return Promise.resolve(custom_result);
          if (cmd in extra) return Promise.resolve(extra[cmd]);
          if (cmd === 'runner_detect') return Promise.resolve({ version: '25.0.5', bundled: true });
          if (cmd === 'runner_run') return fetch('/__java', { method: 'POST', body: JSON.stringify(args) }).then((r) => r.json());
          if (cmd === 'get_cli_argument') return Promise.resolve(doc.path);
          if (cmd === 'read_file') return Promise.resolve(doc);
          if (cmd === 'list_directory') return Promise.resolve([]);
          if (cmd === 'get_app_version') return Promise.resolve('0.18.0');
          if (cmd === 'get_recent_files') return Promise.resolve([]);
          if (cmd === 'write_file') return Promise.resolve(null);
          if (cmd === 'ai_connections') return Promise.resolve({ connections: [], active: null, showAi: true });

          return Promise.resolve(null);
        },
        convertFileSrc: (p) => p,
      };
      T.os = { platform: () => 'windows' };
      T.event = { listen: (name, cb) => { (listeners[name] = listeners[name] || []).push(cb); return Promise.resolve(() => {}); } };
      T.window = { getCurrentWindow: () => deep() };
      window.__TAURI__ = T;
    })();`;
  await send('Page.addScriptToEvaluateOnNewDocument', { source: mock });
  await send('Page.navigate', { url: appUrl });

  const api = {
    errors: poll,
    async eval(expr) {
      const r = await send('Runtime.evaluate', { expression: `(async()=>{ ${expr} })()`, awaitPromise: true, returnByValue: true });
      if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description || r.exceptionDetails.text);
      return r.result.value;
    },
    async mouse(type, x, y, { button = 'left', clickCount = 1 } = {}) {
      await send('Input.dispatchMouseEvent', { type, x, y, button, clickCount, buttons: button === 'left' ? 1 : 2 });
    },
    async click(x, y, count = 1, button = 'left') {
      await this.mouse('mouseMoved', x, y);
      for (let i = 1; i <= count; i++) {
        await this.mouse('mousePressed', x, y, { button, clickCount: i });
        await this.mouse('mouseReleased', x, y, { button, clickCount: i });
      }
    },
    async key(key, code, vk, modifiers = 0) {
      // Sin su texto, Enter no pulsa el botón que tiene el foco.
      const press = key === 'Enter' ? { type: 'keyDown', text: '\r' } : { type: 'rawKeyDown' };
      await send('Input.dispatchKeyEvent', { ...press, key, code, windowsVirtualKeyCode: vk, modifiers });
      await send('Input.dispatchKeyEvent', { type: 'keyUp', key, code, windowsVirtualKeyCode: vk, modifiers });
    },
    sleep: (ms) => sleep(ms * MARGEN),
    /** Escribe donde está el foco, como el teclado (sin los estilos que arrastra `execCommand`). */
    async teclear(texto) {
      await send('Input.insertText', { text: texto });
      await sleep(60); // el editor lee lo escrito en el siguiente fotograma
    },
    /** Pulsa el primer botón de `zona` cuyo texto encaja con `texto` (expresión regular). */
    async pulsar(zona, texto) {
      const hay = await api.eval(`const b = [...document.querySelectorAll(${JSON.stringify(zona)} + ' button')].find((x) => new RegExp(${JSON.stringify(texto)}, 'i').test(x.textContent) && !x.disabled); b?.click(); return Boolean(b)`);
      if (!hay) throw new Error(`no hay un botón «${texto}» en ${zona}`);
    },
    /** Espera a que la expresión sea cierta (o a que pasen `ms`). Devuelve si llegó a serlo. */
    async hasta(expresion, ms = 10_000) {
      const fin = Date.now() + ms;
      let si = false;
      while (!si && Date.now() < fin) {
        si = await api.eval(`return Boolean(${expresion})`);
        if (!si) await sleep(50);
      }
      return si;
    },
    /** Direcciones que ha pedido la página desde que arrancó (para comprobar que no sale a la red). */
    peticiones: () => [...peticiones],
    /** Recarga la página (como cerrar y volver a abrir la app: el almacenamiento local se conserva). */
    async reload() {
      await send('Page.reload');
      await sleep(2000);
      await arrancada();
    },
    /** Abre el primer capítulo del índice (la app arranca en la portada) y espera a que se pinte. */
    async abrirCapitulo() {
      // Con el equipo cargado el índice tarda en salir: sin esperarlo, el clic se perdía en silencio.
      if (!await api.hasta(`document.querySelector('#indice button')`, 30_000)) throw new Error('el índice no ha llegado a pintarse');
      await api.eval(`document.querySelector('#indice button').click()`);
      const pintado = `document.querySelector('#capitulo .bloque') && [...document.querySelectorAll('#capitulo .bloque-svg')].every((b) => b.querySelector('svg'))`;
      if (!await api.hasta(pintado, 30_000)) throw new Error('el capítulo no ha llegado a pintarse');
    },
    /** Cambia el tamaño de la página sin el mínimo que impone la ventana; `escala` > 1 da capturas más grandes. */
    async viewport(width, height, escala = 1) {
      await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: escala, mobile: false });
    },
    async screenshot(file) {
      const r = await send('Page.captureScreenshot', { format: 'png' });
      writeFileSync(file, Buffer.from(r.data, 'base64'));
    },
    async close() {
      try { ws.close(); } catch {}
      // `msedge.exe` es un lanzador: arranca el navegador como OTRO proceso y termina, así que `proc.kill()` no cerraba
      // nada (llegó a haber 453 Edge del banco abiertos). Se le pide al navegador que se cierre por CDP y, por si no
      // responde, se cierran en Windows los procesos que usan este perfil temporal.
      try {
        const { webSocketDebuggerUrl } = await (await fetch(`http://127.0.0.1:${port}/json/version`)).json();
        const browser = new WebSocket(webSocketDebuggerUrl);
        await new Promise((resolve) => {
          browser.onopen = () => browser.send(JSON.stringify({ id: 1, method: 'Browser.close' }));
          browser.onclose = resolve;
          browser.onerror = resolve;
          setTimeout(resolve, 3000);
        });
      } catch {}
      if (process.platform === 'win32') {
        const script = `Get-CimInstance Win32_Process -Filter "Name='msedge.exe'" | Where-Object { $_.CommandLine -like '*${path.basename(profile)}*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }`;
        spawnSync('powershell', ['-NoProfile', '-Command', script], { stdio: 'ignore' });
      } else proc.kill();
      server.close();
    },
  };
  /** La app ha arrancado cuando enseña los capítulos: esperar un tiempo fijo fallaba con el equipo cargado. */
  const arrancada = async () => {
    if (!await api.hasta(`document.querySelector('.portada__capitulo, #capitulo .bloque')`, 30_000)) throw new Error('la app no ha llegado a arrancar');
    await sleep(300);
  };
  await arrancada();
  return api;
}

export { readFileSync, sleep };
