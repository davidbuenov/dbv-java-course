// =============================================================================
// dbv-java-course — Tests de privacidad
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Nada sale del equipo sin permiso: la ventana no puede conectarse fuera y la primera vez que se usa una IA en la nube
// se pregunta antes de enviar. Lo que hace Rust con la red (solo la IA) no se comprueba aquí.
//
// @spec RNF-02, RNF-04, RNF-IA.2

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { beforeEach, describe, expect, it, vi } from 'vitest';
import { createAiApp } from '../src/ai/aiApp.js';
import { registerTranslations } from '../src/ai/i18nBridge.js';
import { AI_TRANSLATIONS } from '../src/ai/translations.js';

const leer = (ruta) => readFileSync(resolve(process.cwd(), ruta), 'utf8');
registerTranslations(AI_TRANSLATIONS);

describe('la ventana no se conecta fuera (RNF-02, RNF-04)', () => {
  it('la política de seguridad solo deja hablar con la propia app', () => {
    const csp = JSON.parse(leer('src-tauri/tauri.conf.json')).app.security.csp;
    const permitidos = new Set(["'self'", 'blob:', 'data:', 'ipc:', 'http://ipc.localhost', 'asset:', 'http://asset.localhost', "'unsafe-inline'", "'none'"]);
    expect(csp['default-src']).toBe("'self'");
    for (const [regla, valor] of Object.entries(csp)) expect(valor.split(' ').filter((v) => !permitidos.has(v)), regla).toEqual([]);
  });

  it('la página no carga nada de otra dirección', () => {
    expect(leer('src/index.html')).not.toMatch(/(?:src|href)="(?:https?:)?\/\//);
  });
});

describe('antes de usar una IA en la nube se pregunta (RNF-04)', () => {
  let enviadas;
  let confirm;
  const abrir = async () => {
    const backend = {
      on: vi.fn(async () => () => {}),
      aiProviders: vi.fn(async () => ({ ok: true, value: [] })),
      aiProjectStateLoad: vi.fn(async () => ({ ok: true, value: { version: 1, conversations: [{ id: 'c', title: 'C', createdAt: 1, entries: [] }], activeId: 'c', consents: [] } })),
      aiProjectStateSave: vi.fn(async () => ({ ok: true })),
      aiListFiles: vi.fn(async () => ({ ok: true, value: [] })),
      aiModelInfo: vi.fn(async () => ({ ok: false })),
      aiChat: vi.fn(async (...args) => { enviadas.push(args); return { ok: true }; }),
      aiCancel: vi.fn(),
    };
    const host = {
      elements: { panel: document.getElementById('panel'), connectBody: document.getElementById('connect') },
      renderMarkdown: (nodo, texto) => { nodo.textContent = texto; },
      toast: vi.fn(), confirm, showPanel: vi.fn(), getFolderName: () => 'ejercicios',
      getActive: () => null, getOutline: () => [], isOpenDocument: () => false, isDirty: () => false,
    };
    const app = createAiApp({ backend, host, initialFile: { showAi: true, active: 'n', connections: [{ id: 'n', name: 'Nube', provider: 'anthropic', model: 'un-modelo' }] } });
    await app.onRootChanged('/demo');
    return app;
  };

  beforeEach(() => {
    window.DBV_I18N.setLang('es');
    localStorage.clear();
    Element.prototype.scrollIntoView = vi.fn();
    document.body.innerHTML = '<div id="panel"></div><div id="connect"></div>';
    enviadas = [];
  });

  it('si dice que no, no se envía nada', async () => {
    confirm = vi.fn(async () => 'cancel');
    await (await abrir()).ask('hola');
    expect(confirm).toHaveBeenCalledTimes(1);
    expect(enviadas).toEqual([]);
  });

  it('si acepta, se envía', async () => {
    confirm = vi.fn(async () => 'send');
    (await abrir()).ask('hola');
    await vi.waitFor(() => expect(enviadas).toHaveLength(1));
  });
});
