// =============================================================================
// dbv-java-course — Pasa todos los bancos de navegador
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Cada banco es un proceso con su navegador y su puerto, así que van de cuatro en cuatro. La salida de cada uno se enseña
// entera al terminar. Acaba con error si falla alguno.
//
// Uso: npm run test:e2e [-- nombre…]

import { spawn } from 'node:child_process';
import { readdirSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const dir = path.dirname(fileURLToPath(import.meta.url));
const pedidos = process.argv.slice(2);
const bancos = readdirSync(dir).filter((n) => n.endsWith('.e2e.mjs') && (!pedidos.length || pedidos.some((p) => n.startsWith(p)))).sort();
// Los dos más largos (todas las pantallas en todos los temas y todos los capítulos) van en dos mitades.
const pendientes = bancos.flatMap((b) => (/^(a11y|curso)\./.test(b) ? ['1/2', '2/2'].map((parte) => ({ banco: b, parte })) : [{ banco: b }]));
const total = pendientes.length;
let fallan = 0;

function pasar({ banco, parte }) {
  return new Promise((listo) => {
    const p = spawn(process.execPath, [path.join(dir, banco)], { env: parte ? { ...process.env, E2E_PARTE: parte } : process.env });
    let salida = '';
    for (const s of [p.stdout, p.stderr]) s.setEncoding('utf8').on('data', (d) => { salida += d; });
    p.on('close', (codigo) => {
      console.log(`\n━━ ${banco}${parte ? ` (${parte})` : ''}\n${salida.trimEnd()}`);
      if (codigo !== 0) fallan += 1;
      listo();
    });
  });
}
async function turno() {
  while (pendientes.length) await pasar(pendientes.shift());
}
await Promise.all([turno(), turno(), turno(), turno()]);
console.log(fallan ? `\n${fallan} de ${total} fallan.` : `\n${bancos.length} bancos correctos.`);
process.exit(fallan || !bancos.length ? 1 : 0);
