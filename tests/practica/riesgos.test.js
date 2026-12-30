// =============================================================================
// dbv-java-course — Tests del detector de riesgos del código de la IA
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec RNF-05

import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, it } from 'vitest';
import '../../src/lenguaje/java.js';

new Function('window', readFileSync(resolve(process.cwd(), 'src/practica/riesgos.js'), 'utf8'))(window);
const { detectar } = window.DBVRiesgos;

describe('detectar', () => {
  it.each([
    ['Files.writeString(Path.of("a.txt"), "x");', ['archivos']],
    ['new java.net.Socket("h", 80);', ['red']],
    ['Runtime.getRuntime().exec("ls");', ['procesos']],
    ['System.getenv("HOME");', ['entorno']],
    ['Class.forName("X").getDeclaredMethods()[0].setAccessible(true);', ['internos']],
    ['new ProcessBuilder(System.getenv("SHELL")); new File("x");', ['archivos', 'procesos', 'entorno']],
  ])('%s', (codigo, claves) => expect(detectar(codigo)).toEqual(claves));

  it('ignora comentarios, textos y programas corrientes', () => {
    expect(detectar('// ProcessBuilder\nString s = "Files.delete"; /* Socket */ System.out.println(s);')).toEqual([]);
    expect(detectar('Scanner s = new Scanner(System.in); int n = s.nextInt();')).toEqual([]);
    expect(detectar(null)).toEqual([]);
  });
});
