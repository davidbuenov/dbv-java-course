// =============================================================================
// dbv-java-course — Tests de la preparación del paquete MSIX
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// No prueban que Windows instale el paquete: solo que lo que se genera está completo y es coherente.
// Lo demás está en docs/PUBLICACION.md.
//
// @spec REQ-25

import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';
import { buscarMakeappx, nombresPaquete, sinRutasPersonales } from '../../scripts/publicar/empaquetar-msix.mjs';
import { ICONOS, leerIdentidad, prepararMsix, rellenarManifiesto, versionMsix } from '../../scripts/publicar/msix.mjs';

const PLANTILLA = resolve('packaging/msix/AppxManifest.template.xml');
let carpeta;
afterEach(() => { if (carpeta) rmSync(carpeta, { recursive: true, force: true }); carpeta = undefined; });
const nueva = () => { carpeta = mkdtempSync(join(tmpdir(), 'emp-')); return carpeta; };
const conJava = (base) => { mkdirSync(join(base, 'jre', 'bin'), { recursive: true }); writeFileSync(join(base, 'jre', 'bin', 'javac.exe'), ''); return join(base, 'jre'); };

describe('MSIX', () => {
  const identidad = { IDENTITY_NAME: '12345Autor.CursoDeJava', PUBLISHER: 'CN=ABCDEF-1234', PUBLISHER_DISPLAY_NAME: 'Autor & Co' };

  it('la versión de 3 números pasa a 4', () => {
    expect(versionMsix('0.1.0')).toEqual({ ok: true, value: '0.1.0.0' });
    expect(versionMsix('1.2.3.4').value).toBe('1.2.3.4');
    expect(versionMsix('1.2').ok).toBe(false);
    expect(versionMsix('1.2.x').ok).toBe(false);
  });

  it('el nombre del paquete lleva la versión, como en las aplicaciones hermanas', () => {
    expect(nombresPaquete('0.1.0').value).toEqual({ msix: 'dbv-java-course_0.1.0.0_x64.msix', bundle: 'dbv-java-course_0.1.0.0.msixbundle' });
    expect(nombresPaquete('0.1').ok).toBe(false);
  });

  it('la identidad sale del fichero y las variables de entorno mandan', () => {
    const fichero = join(nueva(), 'identidad.json');
    writeFileSync(fichero, JSON.stringify({ IDENTITY_NAME: 'a', PUBLISHER: 'CN=b' }));
    expect(leerIdentidad(fichero, { MSIX_PUBLISHER: 'CN=c' })).toEqual({ IDENTITY_NAME: 'a', PUBLISHER: 'CN=c' });
  });

  it('elige el makeappx del SDK más reciente', () => {
    const raiz = nueva();
    for (const v of ['10.0.9000.0', '10.0.26100.0']) { mkdirSync(join(raiz, v, 'x64'), { recursive: true }); writeFileSync(join(raiz, v, 'x64', 'makeappx.exe'), ''); }
    expect(buscarMakeappx(raiz)).toContain('10.0.26100.0');
    expect(buscarMakeappx(join(raiz, 'no-existe'))).toBeUndefined();
  });

  it('no inventa la identidad: sin datos falla y nombra los que faltan', () => {
    const r = rellenarManifiesto(readFileSync(PLANTILLA, 'utf8'), { VERSION: '0.1.0.0', DISPLAY_NAME: 'X', EXECUTABLE: 'x.exe' });
    expect(r.ok).toBe(false);
    expect(r.error).toContain('IDENTITY_NAME');
  });

  it('rellena la plantilla, escapa el XML y no deja marcadores', () => {
    const r = rellenarManifiesto(readFileSync(PLANTILLA, 'utf8'), { ...identidad, VERSION: '0.1.0.0', DISPLAY_NAME: 'Curso de Java', EXECUTABLE: 'a.exe' });
    expect(r.ok).toBe(true);
    expect(r.value).toContain('Name="12345Autor.CursoDeJava"');
    expect(r.value).toContain('Autor &amp; Co');
    expect(r.value).not.toMatch(/\{\{/);
    expect(r.value).toContain('Executable="a.exe"');
  });

  it('prepara la carpeta con el exe, su Java, los iconos y el manifiesto (REQ-08)', () => {
    const base = nueva();
    const iconos = join(base, 'iconos');
    mkdirSync(iconos);
    for (const i of ICONOS) writeFileSync(join(iconos, i), 'png');
    writeFileSync(join(base, 'app.exe'), 'exe');
    const r = prepararMsix({ exe: join(base, 'app.exe'), java: conJava(base), salida: join(base, 'out'), iconos, plantilla: PLANTILLA, identidad, version: '0.1.0', nombre: 'Curso de Java' });
    expect(r.ok, r.error).toBe(true);
    for (const f of ['app.exe', 'java/bin/javac.exe', 'AppxManifest.xml', 'Assets/StoreLogo.png', 'Assets/Square44x44Logo.png']) expect(existsSync(join(base, 'out', f)), f).toBe(true);
  });

  it('falla sin ejecutable o con iconos que faltan, sin crear nada', () => {
    const base = nueva();
    expect(prepararMsix({ exe: join(base, 'no.exe'), java: conJava(base), salida: join(base, 'out'), iconos: base, plantilla: PLANTILLA, identidad, version: '0.1.0', nombre: 'X' }).ok).toBe(false);
    writeFileSync(join(base, 'a.exe'), 'x');
    const r = prepararMsix({ exe: join(base, 'a.exe'), java: conJava(base), salida: join(base, 'out'), iconos: base, plantilla: PLANTILLA, identidad, version: '0.1.0', nombre: 'X' });
    expect(r.ok).toBe(false);
    expect(existsSync(join(base, 'out'))).toBe(false);
  });

  it('sin el Java de la app no hay paquete: el alumno no podría ejecutar nada (REQ-08)', () => {
    const base = nueva();
    for (const f of [...ICONOS, 'a.exe']) writeFileSync(join(base, f), 'x');
    const r = prepararMsix({ exe: join(base, 'a.exe'), java: join(base, 'jre'), salida: join(base, 'out'), iconos: base, plantilla: PLANTILLA, identidad, version: '0.1.0', nombre: 'X' });
    expect(r.error).toContain('npm run java');
    expect(existsSync(join(base, 'out'))).toBe(false);
  });

  it('el ejecutable no lleva las rutas del usuario', () => {
    expect(sinRutasPersonales('D:\\curso', 'C:\\Users\\ana').split('\x1f')).toEqual(['--remap-path-prefix=C:\\Users\\ana=~', '--remap-path-prefix=D:\\curso=dbv-java-course']);
  });

  it('los iconos que pide el manifiesto existen en la carpeta de iconos del proyecto', () => {
    for (const i of ICONOS) expect(existsSync(resolve('src-tauri/icons', i)), i).toBe(true);
  });
});
