// =============================================================================
// dbv-java-course — Fase 0: prueba de la interfaz en Edge, solo con teclado, con el ejecutor real
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Uso: npm run test:interfaz (necesita Edge, `npm run java` y `npm run editor`). @spec REQ-09, RNF-03

import assert from 'node:assert/strict';
import { execFileSync, spawn } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync } from 'node:fs';
import http from 'node:http';
import { tmpdir } from 'node:os';
import { extname, join, resolve } from 'node:path';
import { after, before, test } from 'node:test';

const RAIZ = resolve(import.meta.dirname, '..');
const EDGE = [process.env.EDGE_PATH, '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge', 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', '/usr/bin/microsoft-edge'].find((r) => r && existsSync(r));
const TIPOS = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css' };
const { csp } = JSON.parse(readFileSync(join(RAIZ, 'src-tauri/tauri.conf.json'), 'utf8')).app.security;
const PUENTE = `window.__TAURI__ = { core: { invoke: async (orden, datos) => {
  const r = await fetch('/ejecutar', { method: 'POST', body: JSON.stringify(datos) });
  if (!r.ok) throw await r.text();
  return r.json();
} } };`;
let servidor;
let edge;
let ws;
let turno = 0;
const esperas = new Map();
const problemas = [];

function atender(req, res) {
  if (req.url === '/ejecutar') {
    let cuerpo = '';
    req.on('data', (d) => { cuerpo += d; }).on('end', () => {
      try {
        res.end(execFileSync('cargo', ['run', '-q', '--example', 'ejecutar'], { cwd: join(RAIZ, 'src-tauri'), input: cuerpo }));
      } catch (e) {
        res.writeHead(500).end(String(e.stderr));
      }
    });
    return;
  }
  const ruta = req.url === '/' ? '/index.html' : req.url;
  const fichero = join(RAIZ, 'src', ruta);
  if (existsSync(fichero)) res.writeHead(200, { 'content-type': `${TIPOS[extname(ruta)]}; charset=utf-8`, 'content-security-policy': csp.replace('connect-src', "connect-src 'self'") }).end(readFileSync(fichero));
  else res.writeHead(404).end();
}

const cdp = (method, params = {}) => new Promise((bien, mal) => {
  turno += 1;
  esperas.set(turno, { bien, mal });
  ws.send(JSON.stringify({ id: turno, method, params }));
});

async function js(expression) {
  const r = await cdp('Runtime.evaluate', { expression, awaitPromise: true, returnByValue: true });
  if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description ?? r.exceptionDetails.text);
  return r.result.value;
}

async function hasta(expresion) {
  const fin = Date.now() + 15000;
  let valor = await js(expresion);
  while (!valor && Date.now() < fin) {
    await new Promise((r) => setTimeout(r, 50));
    valor = await js(expresion);
  }
  assert.ok(valor, `no llegó a cumplirse: ${expresion}`);
}

const CODIGOS = { Enter: 13, Tab: 9, Escape: 27, End: 35, Home: 36, ArrowLeft: 37, ArrowRight: 39, ArrowDown: 40 };
async function tecla(key, modifiers = 0) {
  const comun = { key, code: key, windowsVirtualKeyCode: CODIGOS[key], modifiers };
  await cdp('Input.dispatchKeyEvent', { type: 'keyDown', ...comun, ...(key === 'Enter' ? { text: '\r' } : {}) });
  await cdp('Input.dispatchKeyEvent', { type: 'keyUp', ...comun });
}
const escribir = (text) => cdp('Input.insertText', { text });
const foco = () => js('document.activeElement.id || document.activeElement.className || document.activeElement.textContent');
async function tabular(destino) {
  for (let i = 0; i < 30 && !(await foco()).includes(destino); i += 1) await tecla('Tab');
  assert.ok((await foco()).includes(destino), `con Tab no se llega a ${destino}; el foco está en ${await foco()}`);
}
async function accesible(estado) {
  const fallos = await js(`axe.run(document, { runOnly: ['wcag2a', 'wcag2aa', 'wcag21a', 'wcag21aa', 'wcag22aa'], rules: { 'target-size': { enabled: true } } }).then((r) => r.violations.map((v) => v.id + ': ' + v.nodes.map((n) => n.target).join(' | ')))`);
  assert.deepEqual(fallos, [], `axe, ${estado}`);
}

before(async () => {
  assert.ok(EDGE, 'no se encontró Edge');
  execFileSync('cargo', ['build', '-q', '--example', 'ejecutar'], { cwd: join(RAIZ, 'src-tauri') });
  servidor = http.createServer(atender);
  await new Promise((r) => servidor.listen(0, '127.0.0.1', r));
  edge = spawn(EDGE, ['--headless=new', '--no-first-run', '--remote-debugging-port=0', `--user-data-dir=${mkdtempSync(join(tmpdir(), 'dbv-edge-'))}`, 'about:blank']);
  const puerto = await new Promise((r) => { edge.stderr.on('data', (d) => { const m = /127\.0\.0\.1:(\d+)/.exec(d); if (m) r(m[1]); }); });
  const paginas = await (await fetch(`http://127.0.0.1:${puerto}/json`)).json();
  ws = new WebSocket(paginas.find((p) => p.type === 'page').webSocketDebuggerUrl);
  await new Promise((r) => { ws.onopen = r; });
  ws.onmessage = ({ data }) => {
    const m = JSON.parse(data);
    if (m.id) {
      const { bien, mal } = esperas.get(m.id);
      if (m.error) mal(new Error(m.error.message)); else bien(m.result);
    } else if (m.method === 'Runtime.exceptionThrown') problemas.push(m.params.exceptionDetails.exception?.description);
    else if (m.method === 'Log.entryAdded' && m.params.entry.level === 'error') problemas.push(m.params.entry.text);
  };
  await cdp('Runtime.enable');
  await cdp('Log.enable');
  await cdp('Page.enable');
  await cdp('Page.addScriptToEvaluateOnNewDocument', { source: PUENTE + readFileSync(join(RAIZ, 'node_modules/axe-core/axe.min.js'), 'utf8') });
  await cdp('Page.navigate', { url: `http://127.0.0.1:${servidor.address().port}/` });
  await hasta("document.querySelectorAll('[role=tab]').length === 3");
}, { timeout: 60000 });

after(() => {
  ws?.close();
  edge?.kill();
  servidor?.close();
});

test('tres clases públicas se ejecutan solo con el teclado', async () => {
  await tabular('ejecutar');
  await tecla('Enter');
  await hasta("document.getElementById('estado').textContent.startsWith('Terminado')");
  assert.equal(await js("document.getElementById('consola').textContent.trim()"), 'Ana: 38.2 °C');
  await accesible('inicial');
});

test('cada error lleva a su pestaña y a su línea', async () => {
  await tabular('tab-Principal.java');
  await tecla('ArrowRight');
  assert.equal(await foco(), 'tab-Paciente.java');
  await tabular('cm-content');
  await tecla('ArrowDown');
  await escribir('int x = "a";\n');
  await tecla('Tab');
  assert.ok(!(await foco()).includes('cm-content'), 'Tab no sale del editor');
  await js("document.getElementById('ejecutar').focus()");
  await tecla('Enter');
  await hasta("document.getElementById('estado').textContent.startsWith('No compila')");
  assert.match(await js("document.getElementById('tab-Paciente.java').textContent"), /⚠ 1 error$/);
  await accesible('con errores');
  await js("document.querySelector('#errores button').focus()");
  await tecla('Enter');
  assert.equal(await js("document.querySelector('[aria-selected=true]').dataset.ruta"), 'Paciente.java');
  assert.match(await foco(), /cm-content/);
  assert.match(await js("document.querySelector('.cm-activeLine').textContent"), /int x = "a";/);
});

test('se crea una clase, se avisa del nombre repetido y se cancela con Escape', async () => {
  await js("document.getElementById('nueva').focus()");
  await tecla('Enter');
  assert.equal(await foco(), 'nombre');
  await accesible('formulario abierto');
  await escribir('medida');
  await tecla('Enter');
  assert.match(await js("document.getElementById('estado').textContent"), /Ya hay un fichero/);
  await js("document.getElementById('nombre').value = ''");
  await escribir('Señal');
  await tecla('Enter');
  assert.equal(await js("document.querySelector('[aria-selected=true]').dataset.ruta"), 'Señal.java');
  await js("document.getElementById('borrar').focus()");
  await tecla('Enter');
  await tecla('Escape');
  assert.equal(await js("document.getElementById('formulario').hidden"), true);
  assert.equal(await foco(), 'borrar', 'Escape devuelve el foco al control que abrió el formulario (WCAG 2.4.3)');
  assert.equal(await js("document.querySelectorAll('[role=tab]').length"), 4);
});

test('un fichero de solo lectura no se puede cambiar', async () => {
  await js("document.getElementById('tab-Medida.java').click()");
  const antes = await js("document.querySelector('.cm-content').textContent");
  await js("document.querySelector('.cm-content').focus()");
  await escribir('X');
  assert.equal(await js("document.querySelector('.cm-content').textContent"), antes);
  assert.equal(await js("document.getElementById('borrar').disabled"), true);
});

test('a 320 px de ancho nada se sale por la derecha (WCAG 1.4.10)', async () => {
  await cdp('Emulation.setDeviceMetricsOverride', { width: 320, height: 640, deviceScaleFactor: 1, mobile: false });
  await js("document.getElementById('nueva').click()");
  assert.equal(await js('innerWidth'), 320);
  assert.ok(await js('document.documentElement.scrollWidth <= innerWidth'), `ancho del contenido: ${await js('document.documentElement.scrollWidth')}`);
  await accesible('320 px');
});

test('sin errores en la consola del navegador ni de la política de contenido', () => assert.deepEqual(problemas.filter((p) => !/favicon|404/.test(p)), []));
