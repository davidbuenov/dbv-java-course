// =============================================================================
// dbv-java-course — Fase 0: empaqueta CodeMirror en src/vendor/editor.js
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-09

import { build } from 'esbuild';

await build({
  entryPoints: ['scripts/editor/entrada.js'],
  outfile: 'src/vendor/editor.js',
  bundle: true,
  format: 'iife',
  target: 'es2020',
  minify: true,
  legalComments: 'none',
  banner: { js: '/*! CodeMirror 6 y Lezer (Marijn Haverbeke y colaboradores), licencia MIT. Generado: no se edita a mano. */' },
  logLevel: 'info',
});
