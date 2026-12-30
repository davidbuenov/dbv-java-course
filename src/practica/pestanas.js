// =============================================================================
// dbv-java-course — Editor con una pestaña por fichero
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Pinta las pestañas (patrón «tabs» de la WAI-ARIA, con flechas), el editor y las acciones sobre ficheros. Hacia fuera
// habla el idioma del curso: `obtener()` y `poner()` usan un solo texto con líneas `// Paciente.java` (ver java.js).
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVPestanas`.
//
// @spec REQ-09, RNF-02

(function () {
  'use strict';

  let serie = 0;

  /**
   * @param {{crearEstado: Function, crearVista: Function}} motor  `window.DBVEditor`
   * @param {HTMLElement} host
   * @param {object} o
   * @param {string} [o.doc]
   * @param {{ruta: string, texto: string}[]} [o.fijos]  ficheros que se ven pero no se cambian
   * @param {(texto: string) => void} [o.alCambiar]
   * @param {(clave: string, vars?: object) => string} o.t
   */
  function crear(motor, host, o) {
    const { separar, unir, esJava } = window.DBVJava;
    serie += 1;
    const base = `editor-${serie}`;
    const el = (etiqueta, clase, texto) => Object.assign(document.createElement(etiqueta), { className: clase ?? '', textContent: texto ?? '' });
    const boton = (clave, accion) => {
      const b = el('button', 'pestanas__accion', o.t(clave));
      b.type = 'button';
      b.addEventListener('click', accion);
      return b;
    };

    const barra = el('div', 'pestanas');
    const lista = el('div', 'pestanas__lista');
    lista.setAttribute('role', 'tablist');
    lista.setAttribute('aria-label', o.t('ficheros.lista'));
    const nueva = boton('ficheros.nueva', () => pedir('nueva'));
    const renombrar = boton('ficheros.renombrar', () => pedir('renombrar'));
    const borrar = boton('ficheros.borrar', () => pedir('borrar'));
    const acciones = el('div', 'pestanas__acciones');
    acciones.append(nueva, renombrar, borrar);
    barra.append(lista, acciones);

    const formulario = el('form', 'pestanas__formulario hidden');
    const etiqueta = el('label');
    etiqueta.htmlFor = `${base}-nombre`;
    const nombre = el('input');
    Object.assign(nombre, { id: `${base}-nombre`, type: 'text', autocomplete: 'off', spellcheck: false });
    const aceptar = el('button', 'btn-primario');
    aceptar.type = 'submit';
    const cancelar = boton('practica.cancelar', () => cerrarFormulario());
    const aviso = el('p', 'pestanas__aviso');
    aviso.setAttribute('role', 'status');
    formulario.append(etiqueta, nombre, aceptar, cancelar, aviso);

    const panel = el('div', 'pestanas__panel');
    panel.id = `${base}-panel`;
    panel.setAttribute('role', 'tabpanel');
    host.replaceChildren(barra, formulario, panel);

    const vista = motor.crearVista(panel);
    let proyecto;
    let marcas = new Map(); // ruta → número de errores
    let modo = null;
    let cargando = false;

    const guardar = () => proyecto.guardar(vista.estado());
    const ficheros = () => {
      guardar();
      return proyecto.textos();
    };
    const obtener = () => unir(ficheros().filter((f) => !f.soloLectura));
    const avisar = () => { if (!cargando) o.alCambiar?.(obtener()); };

    function pintar(enfocar = false) {
      const todos = proyecto.lista();
      const botones = todos.map(({ ruta, soloLectura, activo }, i) => {
        const b = el('button', 'pestana');
        const n = marcas.get(ruta) ?? 0;
        b.type = 'button';
        b.id = `${base}-tab-${i}`;
        b.dataset.ruta = ruta;
        b.tabIndex = activo ? 0 : -1;
        b.setAttribute('role', 'tab');
        b.setAttribute('aria-selected', String(activo));
        b.setAttribute('aria-controls', panel.id);
        b.append(ruta);
        if (soloLectura) b.append(el('span', 'pestana__nota', ` · ${o.t('ficheros.soloLectura')}`));
        if (n) b.append(el('span', 'pestana__errores', ` ⚠ ${o.t(n === 1 ? 'ficheros.unError' : 'ficheros.errores', { n })}`));
        b.addEventListener('click', () => abrir(ruta, true));
        if (activo) panel.setAttribute('aria-labelledby', b.id);
        return b;
      });
      lista.replaceChildren(...botones);
      const actual = proyecto.activo();
      renombrar.disabled = actual.soloLectura;
      borrar.disabled = actual.soloLectura || todos.filter((f) => !f.soloLectura).length === 1;
      if (enfocar) botones.find((b) => b.tabIndex === 0)?.focus();
    }

    function mostrar(enfocar) {
      vista.poner(proyecto.activo().estado);
      pintar(enfocar);
    }

    function abrir(ruta, enfocar = false) {
      guardar();
      const r = proyecto.abrir(ruta);
      if (r.ok) mostrar(enfocar);
      return r.ok;
    }

    lista.addEventListener('keydown', (e) => {
      const rutas = proyecto.lista().map((f) => f.ruta);
      const i = rutas.indexOf(proyecto.activo().ruta);
      const destino = { ArrowRight: (i + 1) % rutas.length, ArrowLeft: (i - 1 + rutas.length) % rutas.length, Home: 0, End: rutas.length - 1 }[e.key];
      if (destino !== undefined) {
        e.preventDefault();
        abrir(rutas[destino], true);
      }
    });

    function pedir(cual) {
      modo = cual;
      const { ruta } = proyecto.activo();
      etiqueta.textContent = o.t(`ficheros.pide.${cual}`, { ruta });
      nombre.hidden = cual === 'borrar';
      nombre.value = cual === 'renombrar' ? ruta.replace(/\.java$/, '') : '';
      aceptar.textContent = o.t(`ficheros.acepta.${cual}`);
      aviso.textContent = '';
      formulario.classList.remove('hidden');
      (cual === 'borrar' ? cancelar : nombre).focus();
    }

    function cerrarFormulario() {
      formulario.classList.add('hidden');
      ({ nueva, renombrar, borrar })[modo]?.focus();
    }

    formulario.addEventListener('keydown', (e) => {
      if (e.key === 'Escape') {
        e.stopPropagation();
        cerrarFormulario();
      }
    });
    formulario.addEventListener('submit', (e) => {
      e.preventDefault();
      guardar();
      const { ruta } = proyecto.activo();
      const hecho = {
        nueva: () => proyecto.anadir(nombre.value),
        renombrar: () => proyecto.renombrar(ruta, nombre.value),
        borrar: () => proyecto.borrar(ruta),
      }[modo]();
      if (hecho.ok) {
        marcas = new Map();
        formulario.classList.add('hidden');
        mostrar(true);
        avisar();
      } else {
        aviso.textContent = hecho.error;
        nombre.focus();
      }
    });

    /** Sustituye todo lo que hay abierto. */
    function poner(texto, fijos = []) {
      cargando = true;
      const propios = separar(texto);
      const iniciales = [...(propios.length ? propios : [{ ruta: 'Principal.java', texto: '' }]), ...fijos.map((f) => ({ ...f, soloLectura: true }))];
      marcas = new Map();
      proyecto = window.DBVProyecto.crearProyecto(iniciales, (contenido, { ruta, soloLectura }) =>
        motor.crearEstado(contenido, { soloLectura, esJava: esJava(ruta), etiqueta: o.t('practica.etiquetaEditor'), alCambiar: avisar }));
      formulario.classList.add('hidden');
      mostrar(false);
      cargando = false;
    }

    poner(o.doc ?? '', o.fijos ?? []);

    return {
      obtener,
      poner,
      ficheros,
      avisos: () => {
        guardar();
        return proyecto.avisos();
      },
      /** Señala en las pestañas cuántos errores tiene cada fichero. */
      marcar(errores) {
        marcas = new Map();
        for (const e of errores) marcas.set(e.ruta, (marcas.get(e.ruta) ?? 0) + 1);
        pintar();
      },
      /** Abre el fichero y lleva el cursor a la línea. `false` si ese fichero no está abierto. */
      irA(ruta, linea, columna = 1) {
        const esta = abrir(ruta);
        if (esta) vista.irA(linea, columna);
        return esta;
      },
      enfocar: () => vista.enfocar(),
      destruir: () => vista.destruir(),
    };
  }

  window.DBVPestanas = Object.freeze({ crear });
})();
