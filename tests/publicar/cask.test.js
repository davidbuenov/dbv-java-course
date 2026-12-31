// =============================================================================
// dbv-java-course — Tests del cask de Homebrew
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-24

import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import { crearCask } from '../../scripts/publicar/cask.mjs';

const dir = mkdtempSync(join(tmpdir(), 'cask-'));
afterAll(() => rmSync(dir, { recursive: true, force: true }));
const conf = { productName: 'Mi App', version: '1.2.3', identifier: 'com.ejemplo.app', bundle: { macOS: { minimumSystemVersion: '11.0' } } };
const dmg = (nombre) => { const ruta = join(dir, nombre); writeFileSync(ruta, 'abc'); return ruta; };

describe('cask de Homebrew (REQ-24)', () => {
  it('apunta al fichero de la Release, con su suma y solo para Apple Silicon', () => {
    const { value } = crearCask(dmg('Mi App_1.2.3_aarch64.dmg'), conf);
    expect(value).toContain('releases/download/v#{version}/Mi.App_#{version}_aarch64.dmg"');
    expect(value).toContain('sha256 "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"'); // SHA-256 de «abc»
    expect(value).toContain('depends_on arch: :arm64');
    expect(value).toContain('depends_on macos: :big_sur');
  });

  it('explica cómo abrirla sin notarizar y no usa bloques obsoletos en Homebrew 7', () => {
    const { value } = crearCask(dmg('Mi App_1.2.3_aarch64.dmg'), conf);
    expect(value).toContain('xattr -cr "#{appdir}/Mi App.app"');
    expect(value).not.toMatch(/^\s*(pre|post)flight do/m);
  });

  it('rechaza un .dmg que falta o que es de otra versión', () => {
    expect(crearCask(join(dir, 'nada.dmg'), conf).ok).toBe(false);
    expect(crearCask(dmg('Mi App_1.2.2_aarch64.dmg'), conf)).toMatchObject({ ok: false, error: expect.stringContaining('1.2.3') });
  });
});
