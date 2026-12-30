// =============================================================================
// dbv-java-course — Retos de diseño: modelar (¿clase, atributo o nada?) y repartir (¿quién se encarga?)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Cada pieza se coloca en una casilla. Puede haber más de una respuesta razonable: al comprobar no se enseña «la buena»,
// sino la consecuencia de la elección del alumno. Está resuelto cuando todas las elecciones son defendibles.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVClasificar`.
//
// @spec REQ-14, RNF-03

(function () {
  'use strict';

  /** `[{texto, elegida, bien, porque}]` de lo que ha elegido el alumno (`''` si no ha elegido). */
  function corregir(piezas, elegidas) {
    return piezas.map((p, i) => {
      const elegida = elegidas[i] ?? '';
      return { texto: p.texto, elegida, bien: p.acepta.includes(elegida), porque: p.porque?.[elegida] ?? '' };
    });
  }

  function pintar(bloque, tarjeta, h) {
    const lista = h.el('ul', 'clasificar');
    const filas = bloque.piezas.map((p) => {
      const id = h.nuevoId('pieza');
      const fila = h.el('li', 'clasificar__fila');
      const etiqueta = h.conCodigo(h.el('label', 'clasificar__pieza'), p.texto);
      etiqueta.htmlFor = id;
      const menu = h.el('select');
      menu.id = id;
      menu.append(new Option(h.t('retos.elige'), ''), ...bloque.opciones.map((x) => new Option(x, x)));
      const porque = h.el('p', 'clasificar__porque');
      porque.id = `${id}-porque`;
      menu.setAttribute('aria-describedby', porque.id);
      menu.addEventListener('change', () => {
        porque.textContent = '';
        fila.classList.remove('bien', 'mal');
      });
      fila.append(etiqueta, menu, porque);
      lista.append(fila);
      return { fila, menu, porque };
    });
    const acciones = h.el('div', 'reto-acciones');
    const comprobar = h.boton('retos.comprobar', undefined, 'btn-primario');
    acciones.append(comprobar);
    const resultado = h.el('p', 'reto-resultado');
    resultado.setAttribute('role', 'status');
    const explicacion = h.el('p', 'reto-explicacion');
    comprobar.addEventListener('click', () => {
      const corregidas = corregir(bloque.piezas, filas.map((f) => f.menu.value));
      const vacias = corregidas.filter((c) => c.elegida === '').length;
      corregidas.forEach((c, i) => {
        const { fila, porque } = filas[i];
        fila.classList.toggle('bien', c.elegida !== '' && c.bien);
        fila.classList.toggle('mal', c.elegida !== '' && !c.bien);
        porque.replaceChildren(h.conCodigo(document.createDocumentFragment(), c.elegida ? `${c.bien ? '✓' : '✗'} ${c.porque}` : ''));
      });
      const mal = corregidas.filter((c) => c.elegida !== '' && !c.bien).length;
      if (vacias) resultado.textContent = h.t('retos.faltanPiezas', { n: vacias });
      else {
        resultado.textContent = mal ? h.t('retos.piezasMal', { n: mal, total: corregidas.length }) : h.t('retos.piezasBien');
        if (!mal && bloque.explicacion) explicacion.replaceChildren(h.conCodigo(document.createDocumentFragment(), bloque.explicacion));
        h.anotar(mal === 0);
      }
      resultado.classList.toggle('ok', !vacias && !mal);
    });
    tarjeta.append(lista, acciones);
    h.pistas(bloque, tarjeta);
    tarjeta.append(resultado, explicacion);
  }

  window.DBVClasificar = Object.freeze({ pintar, corregir });
})();
