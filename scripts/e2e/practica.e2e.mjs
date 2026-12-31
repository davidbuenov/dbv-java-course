// =============================================================================
// dbv-java-course — Banco del editor y los ejercicios, con Java de verdad
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Abre ejemplos, ejercicios y retos en el editor real (CodeMirror) y los compila y ejecuta con el Java del curso:
// lo que aquí se ve en la consola es lo que verá el alumno.
//
// @spec REQ-08, REQ-09, REQ-10, REQ-12, REQ-15, REQ-19

import { abrirBanco, launch } from './harness.mjs';

const { appDir, ok, cerrar } = abrirBanco({ java: true });
const CONSOLA = `document.querySelector('#practica [role="log"]').textContent`;
const ESTADO = `document.querySelector('.practica-estado').textContent`;
const CODIGO = `document.querySelector('#practica .cm-content')?.textContent ?? ''`;
const invocaciones = `((cmd) => (cmd === 'progreso_exportar' ? 'progreso.json' : cmd === 'progreso_importar' ? (window.__importar ?? null) : undefined))`;

const h = await launch({ appDir, docPath: 'C:/demo/x.md', docContent: '', customInvoke: invocaciones, width: 1280, height: 800 });
/** Cambia todo lo escrito en el editor, como si se seleccionara y se escribiera encima. */
const escribir = (texto) => h.eval(`const c = document.querySelector('#practica .cm-content'); c.focus(); document.execCommand('selectAll'); document.execCommand('insertText', false, ${JSON.stringify(texto)})`);
const ejecutar = async (boton, espera) => {
  await h.pulsar('#practica', boton);
  const llego = await h.hasta(espera, 20_000);
  if (!llego) console.log('        ', await h.eval(`return ${ESTADO} + ' | ' + ${CONSOLA}`));
  return llego;
};
try {
  await h.abrirCapitulo();
  const antes = await h.eval(`return { editor: [...document.scripts].some((s) => s.src.includes('vendor/editor.js')), oculto: document.getElementById('practica').classList.contains('hidden') }`);
  ok('el editor no se descarga hasta que se abre un código', !antes.editor && antes.oculto);

  await h.eval(`window.__copiado = null; navigator.clipboard.writeText = async (t) => { window.__copiado = t; }`);
  await h.pulsar('.bloque-codigos', 'copiar');
  ok('«Copiar» deja el código de la teoría en el portapapeles', await h.hasta(`window.__copiado?.startsWith('public class Hola') && window.__copiado.includes('hola desde Java')`));

  await h.pulsar('.bloque-codigos', 'editor');
  await h.hasta(`document.querySelector('#practica .cm-content')`);
  await h.sleep(400);
  const abierto = await h.eval(`return { texto: ${CODIGO}, etiqueta: document.querySelector('#practica .cm-content').getAttribute('aria-label'), resaltado: document.querySelectorAll('#practica .tok-kw').length, donde: document.querySelector('.practica-donde').textContent }`);
  ok('«Abrir en el editor» muestra el código, con resaltado y nombre accesible', abierto.texto.includes('hola desde Java') && /Java/.test(abierto.etiqueta) && abierto.resaltado > 0, JSON.stringify(abierto));
  ok('dice que se ejecuta en el equipo, sin conexión y con el Java del curso', /sin conexión/.test(abierto.donde) && /25/.test(abierto.donde) && /viene con el curso/.test(abierto.donde), abierto.donde);

  ok('Ejecutar compila y ejecuta el ejemplo', await ejecutar('^ejecutar', `/hola desde Java/.test(${CONSOLA}) && /correctamente/.test(${ESTADO})`));

  await escribir('public class Hola {\n    public static void main(String[] args) {\n        int n = "tres";\n    }\n}\n');
  ok('un error de compilación se explica en español y conserva el mensaje original', await ejecutar('^ejecutar', `/No compila/.test(${ESTADO}) && /error: incompatible types/.test(${CONSOLA}) && /Los tipos no encajan/.test(document.getElementById('practica').textContent)`));
  ok('y se señala en la pestaña del fichero', await h.eval(`return /1 error/.test(document.querySelector('#practica .pestana').textContent)`), await h.eval(`return document.querySelector('#practica .pestana').textContent`));

  await escribir('public class Hola {\n    public static void main(String[] args) {\n        int[] v = new int[2];\n        System.out.println(v[2]);\n    }\n}\n');
  ok('una excepción también se explica, con su línea', await ejecutar('^ejecutar', `/Fuera del array/.test(document.getElementById('practica').textContent) && /línea 4/i.test(document.getElementById('practica').textContent)`), await h.eval(`return document.getElementById('practica').textContent.slice(-600)`));

  await h.pulsar('#practica', 'reiniciar');
  await h.sleep(300);
  ok('«Reiniciar» pregunta antes de borrar lo escrito', await h.eval(`return !document.getElementById('ai-confirm-modal').classList.contains('hidden')`));
  await h.eval(`document.getElementById('ai-confirm-actions').lastElementChild.click()`);
  ok('y al confirmar vuelve al código inicial', await h.hasta(`${CODIGO}.includes('hola desde Java')`));

  await h.eval(`document.querySelector('#practica .cm-content').focus()`);
  await h.key('Tab', 'Tab', 9);
  await h.sleep(150);
  ok('Tab saca el foco del editor (no es una trampa de teclado)', await h.eval(`return !document.querySelector('#practica .cm-editor').contains(document.activeElement)`));

  // ── Un ejercicio, de no saber a saberlo ──────────────────────────────────────────────────────────
  await h.pulsar('.bloque-ejercicio', 'editor');
  ok('un ejercicio carga su código inicial', await h.hasta(`${CODIGO}.includes('TODO')`));
  await h.sleep(300);
  ok('sin tocarlo, las pruebas fallan y dicen qué se esperaba', await ejecutar('^comprobar', `/comprobaciones que fallan/.test(${ESTADO}) && /5/.test(${CONSOLA})`));
  ok('y no se marca como resuelto', await h.eval(`return !document.querySelector('.bloque-ejercicio').classList.contains('resuelto')`));
  await escribir('public class Suma {\n    static int sumar(int a, int b) {\n        return b + a;\n    }\n}\n');
  ok('con la solución, pasan todas y queda resuelto', await ejecutar('^comprobar', `/Resuelto/.test(${ESTADO}) && document.querySelector('.bloque-ejercicio').classList.contains('resuelto')`));
  await h.pulsar('#practica', 'comparar con la solución');
  ok('ya resuelto se puede comparar con la solución del curso', await h.hasta(`!document.querySelector('.practica-comparar').classList.contains('hidden') && /a \\+ b/.test(document.querySelector('.practica-comparar').textContent)`));

  // ── Retos ────────────────────────────────────────────────────────────────────────────────────────
  const responder = (valor) => h.eval(`const r = document.querySelector('[data-id="prueba-r1"]'); r.querySelector('input[value="${valor}"]').click(); [...r.querySelectorAll('button')].find((b) => /comprobar/i.test(b.textContent)).click(); return { texto: r.querySelector('.reto-resultado').textContent, porque: r.querySelector('.reto-explicacion').textContent, estado: r.querySelector('.reto-estado').textContent }`);
  const mal = await responder('compila');
  ok('una respuesta errónea no revela la explicación', /No es esa/.test(mal.texto) && mal.porque === '', JSON.stringify(mal));
  const bien = await responder('no-compila');
  ok('la correcta se felicita, se explica y queda resuelta', /Correcto/.test(bien.texto) && /no cabe/.test(bien.porque) && /Resuelto/.test(bien.estado), JSON.stringify(bien));

  const FIAS = '[data-id="prueba-fias"]';
  const fias = `document.querySelector('${FIAS}')`;
  await h.pulsar(FIAS, '^me fío$');
  await h.pulsar(FIAS, 'prueba de la IA');
  ok('«¿Te fías?»: la prueba de la IA pasa', await h.hasta(`/es justo el caso/.test(${fias}.textContent)`, 20_000));
  await h.pulsar(FIAS, 'pruebas del curso');
  ok('las del curso la tumban', await h.hasta(`/con este caso el código de la IA falla/.test(${fias}.textContent)`, 20_000));
  await h.eval(`${fias}.querySelector('input[type=number]').value = '3'`);
  await h.pulsar(FIAS, '^comprobar$');
  await h.hasta(`${fias}.querySelectorAll('input[type=radio]').length === 2`);
  await h.eval(`${fias}.querySelectorAll('input[type=radio]')[0].click()`);
  await h.pulsar(FIAS, 'probar este arreglo');
  ok('un arreglo a medias no basta', await h.hasta(`/No basta/.test(${fias}.textContent)`, 20_000));
  await h.eval(`${fias}.querySelectorAll('input[type=radio]')[1].click()`);
  await h.pulsar(FIAS, 'probar este arreglo');
  ok('el bueno pasa todas', await h.hasta(`/Arreglado/.test(${fias}.textContent)`, 20_000));
  await h.eval(`${fias}.querySelector('textarea').value = 'Fallaba con 10 personas.'`);
  await h.pulsar(FIAS, 'guardar mi explicación');
  ok('y se cierra al explicarlo', await h.hasta(`/Resuelto/.test(${fias}.querySelector('.reto-estado').textContent)`));

  const reparto = await h.eval(`const r = document.querySelector('[data-id="prueba-modelar"]'); const b = [...r.querySelectorAll('button')].find((x) => /comprobar/i.test(x.textContent)); const m = [...r.querySelectorAll('select')]; const poner = (...v) => { v.forEach((x, i) => { m[i].value = x; m[i].dispatchEvent(new Event('change')); }); b.click(); return r.querySelector('.reto-resultado').textContent; }; return [poner('int', ''), poner('double', 'double'), poner('int', 'double')]`);
  ok('el reto de repartir avisa de lo que falta, de lo que está mal y de que está bien', /faltan 1/.test(reparto[0]) && /1 de 2/.test(reparto[1]) && /defender/.test(reparto[2]), JSON.stringify(reparto));

  // ── Progreso ─────────────────────────────────────────────────────────────────────────────────────
  await h.eval(`document.querySelector('#practica .cm-content').focus(); document.execCommand('insertText', false, '// mi cambio\\n')`);
  await h.sleep(300);
  await h.reload();
  await h.abrirCapitulo();
  const tras = await h.eval(`return { resuelto: document.querySelector('.bloque-reto .reto-estado').textContent, visitado: document.querySelector('#indice button').textContent }`);
  ok('tras reabrir la app se recuerda lo resuelto y lo visitado', /Resuelto/.test(tras.resuelto) && /visitado|✓|\d/.test(tras.visitado), JSON.stringify(tras));
  await h.pulsar('.bloque-ejercicio', 'editor');
  ok('y el ejercicio se abre con lo último que se escribió', await h.hasta(`${CODIGO}.includes('// mi cambio')`));
  const progresoDe = () => h.eval(`return localStorage.getItem('dbv-java-course.progreso')`);
  await h.eval(`window.__calls.length = 0; document.getElementById('btn-progreso-exportar').click()`);
  await h.sleep(300);
  const exportado = await h.eval(`return window.__calls.find(([c]) => c === 'progreso_exportar')?.[1]?.contenido ?? null`);
  const paquete = exportado ? JSON.parse(exportado) : {};
  ok('«Exportar mi progreso» entrega el progreso con su formato', paquete.formato === 'dbv-java-course.progreso' && Object.keys(paquete.progreso?.hechos ?? {}).length >= 4, String(exportado).slice(0, 160));
  const previo = await progresoDe();
  await h.eval(`window.__importar = '{"formato":"otra-app"}'; document.getElementById('btn-progreso-importar').click()`);
  ok('un fichero ajeno se rechaza con un aviso y sin tocar nada', await h.hasta(`/no es un progreso del curso/.test(document.querySelector('#app-toast')?.textContent)`) && previo === (await progresoDe()));
  await h.eval(`document.getElementById('btn-progreso').click()`);
  await h.sleep(300);
  await h.eval(`document.getElementById('ai-confirm-actions').lastElementChild.click()`);
  ok('«Borrar mi progreso» lo olvida todo', await h.hasta(`/Sin resolver/.test(document.querySelector('.bloque-reto .reto-estado')?.textContent)`));
  await h.eval(`window.__importar = ${JSON.stringify(exportado)}; document.getElementById('btn-progreso-importar').click()`);
  await h.sleep(400);
  await h.eval(`document.getElementById('ai-confirm-actions').lastElementChild.click()`);
  ok('e importar lo exportado lo devuelve', await h.hasta(`/Resuelto/.test(document.querySelector('.bloque-reto .reto-estado')?.textContent)`));

  await h.eval(`document.querySelector('#practica .practica-cabecera button')?.click()`);
  await h.sleep(200);
  ok('cerrar oculta el editor', await h.eval(`return document.getElementById('practica').classList.contains('hidden')`));
  const errores = h.errors();
  ok('sin excepciones ni console.error', errores.length === 0, JSON.stringify(errores.slice(0, 3)));
} finally {
  await h.close();
}
cerrar();
