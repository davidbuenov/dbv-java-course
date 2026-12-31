// =============================================================================
// dbv-java-course — Qué quiere decir el error: tarjetas en español bajo la consola
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// La consola enseña el mensaje original de Java, en inglés. Aquí se añade una tarjeta por error, con lo que significa,
// el sitio exacto y el capítulo que lo explica (catálogo: src/lenguaje/errores.js). Se enseñan pocos a la vez: el
// primero suele provocar los demás.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVErrores`.
//
// @spec REQ-12

(function () {
  'use strict';

  const VISIBLES = 3;

  /**
   * `código` o *negrita*, que puede llevar código dentro. Una cuenta como `a * b` no es negrita: el asterisco que abre va
   * tras un espacio o un signo y pegado a lo que marca. Sin «lookbehind»: el motor web de macOS 11 no lo admite.
   */
  const MARCAS = /`([^`]*)`|(^|[^\w*])\*((?:`[^`]*`|[^*`\s])(?:(?:`[^`]*`|[^*`\n])*(?:`[^`]*`|[^*`\s]))?)\*(?![\w*])/g;

  /** Añade a `nodo` un texto con sus marcas de código y negrita: nodos de texto y elementos, nunca HTML. @spec REQ-04 */
  function conCodigo(nodo, texto, claseCodigo = '') {
    let desde = 0;
    for (const m of texto.matchAll(MARCAS)) {
      const antes = texto.slice(desde, m.index) + (m[2] ?? '');
      if (antes) nodo.append(antes);
      if (m[3]) nodo.append(conCodigo(document.createElement('strong'), m[3], claseCodigo));
      else if (m[1]) nodo.append(Object.assign(document.createElement('code'), { textContent: m[1], className: claseCodigo }));
      desde = m.index + m[0].length;
    }
    if (desde < texto.length) nodo.append(texto.slice(desde));
    return nodo;
  }

  /**
   * Los errores de una ejecución, ya explicados: `[{ruta, linea, columna, mensaje, titulo, texto, capitulo, ajeno}]`.
   * `ajeno` es `true` si el error está en las pruebas del curso y no en un fichero del alumno.
   */
  function analizar({ noCompila, error }, ficheros) {
    const rutas = new Set(ficheros.map((f) => f.ruta));
    let lista = [];
    if (noCompila) {
      lista = window.DBVJava.leerErrores(error).map((e) => ({ ...e, ...window.DBVErroresJava.explicarCompilacion(e.mensaje), ajeno: !rutas.has(e.ruta) }));
    } else {
      const parada = window.DBVErroresJava.leerExcepcion(error, ficheros);
      if (parada) lista = [{ ...parada, columna: 1, mensaje: [parada.tipo, parada.mensaje].filter(Boolean).join(': '), ...window.DBVErroresJava.explicarExcepcion(parada.tipo), ajeno: parada.ruta === null }];
    }
    return lista;
  }

  /**
   * @param {object} o
   * @param {(clave: string, vars?: object) => string} o.t
   * @param {(ruta: string, linea: number, columna: number) => void} o.irA
   * @param {(capitulo: string) => void} o.abrirCapitulo
   */
  function panel(o) {
    const el = (etiqueta, clase, texto) => Object.assign(document.createElement(etiqueta), { className: clase ?? '', textContent: texto ?? '' });
    const boton = (texto, accion) => {
      const b = el('button', '', texto);
      b.type = 'button';
      b.addEventListener('click', accion);
      return b;
    };
    const nodo = el('section', 'practica-errores hidden');
    nodo.setAttribute('aria-label', o.t('errores.titulo'));

    function tarjeta(e) {
      const caja = el('li', 'practica-error');
      const titulo = conCodigo(el('h3', 'practica-error__titulo'), e.titulo ?? o.t('errores.sinTitulo'));
      caja.append(titulo);
      if (e.ajeno && e.ruta) caja.append(el('p', '', o.t('errores.enPruebas', { fichero: e.ruta })));
      caja.append(conCodigo(el('p'), e.texto ?? o.t('errores.sinTexto', { mensaje: e.mensaje })));
      const acciones = el('div', 'practica-error__acciones');
      if (!e.ajeno && e.linea) acciones.append(boton(o.t('errores.irA', { fichero: e.ruta, linea: e.linea }), () => o.irA(e.ruta, e.linea, e.columna)));
      if (e.capitulo) acciones.append(boton(o.t('errores.capitulo'), () => o.abrirCapitulo(e.capitulo)));
      if (acciones.childElementCount) caja.append(acciones);
      return caja;
    }

    function mostrar(errores) {
      const lista = el('ol', 'practica-errores__lista');
      const pintar = (cuantos) => lista.replaceChildren(...errores.slice(0, cuantos).map(tarjeta));
      pintar(VISIBLES);
      const hijos = [lista];
      if (errores.length > 1) hijos.unshift(el('p', 'practica-errores__nota', o.t('errores.elPrimero', { n: errores.length })));
      if (errores.length > VISIBLES) {
        const todos = boton(o.t('errores.verTodos', { n: errores.length }), () => {
          pintar(errores.length);
          todos.remove();
          lista.children[VISIBLES].querySelector('button')?.focus();
        });
        hijos.push(todos);
      }
      nodo.replaceChildren(...hijos);
      nodo.classList.toggle('hidden', errores.length === 0);
    }

    return { nodo, mostrar, ocultar: () => mostrar([]) };
  }

  window.DBVErrores = Object.freeze({ analizar, conCodigo, panel });
})();
