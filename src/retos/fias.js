// =============================================================================
// dbv-java-course — «¿Te fías de la IA?»: decidir, revisar, probar, corregir y explicar
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// La IA entrega un código que funciona en el caso fácil. El alumno decide si lo acepta, señala la línea, lo pone a prueba
// con Java de verdad, elige un arreglo (que también se prueba) y lo cuenta. Los pasos salen de uno en uno. A veces el
// código está bien: entonces no hay nada que señalar ni que arreglar, y desconfiar sin motivo también se comenta.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVFias`.
//
// @spec REQ-15, RNF-03

(function () {
  'use strict';

  /** Sustituye las líneas `desde..hasta` (la primera es la 1) por `nuevo`. */
  function cambiarLineas(texto, [desde, hasta], nuevo) {
    const lineas = texto.split('\n');
    lineas.splice(desde - 1, hasta - desde + 1, ...(nuevo === '' ? [] : nuevo.split('\n')));
    return lineas.join('\n');
  }

  function pintar(bloque, tarjeta, h) {
    const conFallo = Boolean(bloque.arreglos?.length);
    const separar = (texto) => window.DBVJava.separar(texto).map(({ ruta, texto: t }) => ({ ruta, texto: t }));
    const pasos = h.el('ol', 'fias');
    tarjeta.append(h.el('p', 'reto-nota', h.t('fias.codigoIA')), h.codigoConLineas(bloque.ia), pasos);

    /** Añade el paso siguiente y lleva a él el foco, para que quien no ve la pantalla sepa que ha aparecido. */
    function paso(clave, montar, enfocar = true) {
      const li = h.el('li', 'fias__paso');
      const titulo = h.el('h4', '', h.t(`fias.${clave}.titulo`));
      titulo.tabIndex = -1;
      const estado = h.el('p', 'reto-resultado');
      estado.setAttribute('role', 'status');
      li.append(titulo, h.el('p', '', h.t(conFallo || clave !== 'probar' ? `fias.${clave}.texto` : 'fias.probar.textoBien')));
      montar(li, estado);
      li.append(estado);
      pasos.append(li);
      if (enfocar) titulo.focus();
    }

    const decir = (estado, texto, bien) => {
      estado.replaceChildren(h.conCodigo(document.createDocumentFragment(), texto));
      estado.classList.toggle('ok', bien);
    };
    const acciones = (li, ...botones) => {
      const fila = h.el('div', 'reto-acciones');
      fila.append(...botones);
      li.append(fila);
    };

    /** Ejecuta un programa con unas pruebas y enseña su salida. Devuelve si pasan, o `null` si no se pudo. */
    async function probar(codigo, pruebas, consola, estado, botones) {
      botones.forEach((b) => { b.disabled = true; });
      estado.textContent = h.t('practica.ejecutando');
      const r = await h.ejecutar({ ficheros: [...separar(codigo), ...separar(pruebas)], principal: 'Pruebas', tests: true });
      consola.classList.remove('hidden');
      consola.textContent = r.ok ? [r.value.salida, r.value.error, r.value.detalle].filter((x) => x?.trim()).join('\n').trimEnd() : r.error;
      botones.forEach((b) => { b.disabled = false; });
      return r.ok ? r.value.exito : null;
    }
    const consolaNueva = () => {
      const pre = h.el('pre', 'practica-consola hidden');
      pre.tabIndex = 0;
      pre.setAttribute('aria-label', h.t('practica.consola'));
      return pre;
    };

    function decidir() {
      paso('decidir', (li, estado) => {
        const si = h.boton('fias.decidir.si');
        const no = h.boton('fias.decidir.no');
        const elegir = (acepta) => {
          [si, no].forEach((b) => { b.disabled = true; });
          (acepta ? si : no).setAttribute('aria-pressed', 'true');
          decir(estado, h.t(acepta ? 'fias.decidir.trasSi' : 'fias.decidir.trasNo'), true);
          if (conFallo && !acepta) revisar();
          else ponerAPrueba();
        };
        si.addEventListener('click', () => elegir(true));
        no.addEventListener('click', () => elegir(false));
        acciones(li, si, no);
      }, false);
    }

    let revisado = false;
    function revisar() {
      revisado = true;
      paso('revisar', (li, estado) => {
        const id = h.nuevoId('linea');
        const etiqueta = h.el('label', '', h.t('retos.numeroLinea'));
        etiqueta.htmlFor = id;
        const campo = h.el('input');
        Object.assign(campo, { id, type: 'number', min: '1', max: String(bloque.ia.trimEnd().split('\n').length) });
        const mirar = h.boton('retos.comprobar', undefined, 'btn-primario');
        const rendirse = h.boton('fias.revisar.verLinea');
        let hecho = false;
        const seguir = () => {
          if (!hecho) {
            hecho = true;
            if (pasos.querySelector('[data-paso="probar"]')) corregir();
            else ponerAPrueba();
          }
        };
        mirar.addEventListener('click', () => {
          const n = Number(campo.value);
          const bien = n >= bloque.lineas[0] && n <= bloque.lineas[1];
          decir(estado, h.t(bien ? 'fias.revisar.bien' : 'fias.revisar.mal'), bien);
          if (bien) seguir();
        });
        rendirse.addEventListener('click', () => {
          decir(estado, h.t('fias.revisar.es', { linea: bloque.lineas[0] === bloque.lineas[1] ? bloque.lineas[0] : `${bloque.lineas[0]}-${bloque.lineas[1]}` }), false);
          seguir();
        });
        const fila = h.el('div', 'reto-campo');
        fila.append(etiqueta, campo);
        li.append(fila);
        acciones(li, mirar, rendirse);
      });
    }

    function ponerAPrueba() {
      paso('probar', (li, estado) => {
        li.dataset.paso = 'probar';
        const consola = consolaNueva();
        const facil = h.boton('fias.probar.facil');
        const duras = h.boton('fias.probar.duras', undefined, 'btn-primario');
        let hecho = false;
        facil.addEventListener('click', async () => {
          const pasa = await probar(bloque.ia, bloque.facil, consola, estado, [facil, duras]);
          decir(estado, h.t(pasa === null ? 'practica.noSePudo' : 'fias.probar.trasFacil'), Boolean(pasa));
        });
        duras.addEventListener('click', async () => {
          const pasa = await probar(bloque.ia, bloque.tests, consola, estado, [facil, duras]);
          if (pasa === null) decir(estado, h.t('practica.noSePudo'), false);
          else {
            decir(estado, h.t(pasa ? 'fias.probar.pasa' : 'fias.probar.cae'), !pasa || !conFallo);
            if (!hecho) {
              hecho = true;
              if (!conFallo) explicar();
              else if (revisado) corregir();
              else revisar();
            }
          }
        });
        acciones(li, facil, duras);
        li.append(consola);
      });
    }

    function corregir() {
      paso('corregir', (li, estado) => {
        const nombre = h.nuevoId('arreglo');
        const grupo = h.el('fieldset', 'fias__arreglos');
        grupo.append(h.el('legend', '', h.t('fias.corregir.leyenda')));
        bloque.arreglos.forEach((a, i) => {
          const etiqueta = h.el('label', 'fias__arreglo');
          const radio = h.el('input');
          Object.assign(radio, { type: 'radio', name: nombre, value: String(i) });
          const codigo = h.el('pre', 'reto-codigo');
          codigo.append(h.el('code', '', a.texto || h.t('fias.corregir.quitar')));
          etiqueta.append(radio, codigo);
          grupo.append(etiqueta);
        });
        const consola = consolaNueva();
        const boton = h.boton('fias.corregir.probar', undefined, 'btn-primario');
        let hecho = false;
        boton.addEventListener('click', async () => {
          const elegido = grupo.querySelector('input:checked')?.value;
          if (elegido === undefined) decir(estado, h.t('fias.corregir.elige'), false);
          else {
            const a = bloque.arreglos[Number(elegido)];
            const pasa = await probar(cambiarLineas(bloque.ia, bloque.lineas, a.texto), bloque.tests, consola, estado, [boton]);
            decir(estado, pasa === null ? h.t('practica.noSePudo') : `${h.t(pasa ? 'fias.corregir.bien' : 'fias.corregir.mal')} ${a.porque ?? ''}`, Boolean(pasa));
            if (pasa === false) h.avisar('reto-incorrecto');
            if (pasa && !hecho) {
              hecho = true;
              explicar();
            }
          }
        });
        li.append(grupo);
        acciones(li, boton);
        li.append(consola);
      });
    }

    function explicar() {
      paso('explicar', (li, estado) => {
        const id = h.nuevoId('fias');
        const etiqueta = h.el('label', '', h.t('retos.tuRespuesta'));
        etiqueta.htmlFor = id;
        const area = h.el('textarea');
        area.id = id;
        area.rows = 3;
        area.value = h.progreso?.nota?.(`${bloque.id}.texto`) ?? '';
        const guardar = h.boton('fias.explicar.guardar', undefined, 'btn-primario');
        guardar.addEventListener('click', () => {
          const vacio = area.value.trim() === '';
          if (!vacio) {
            h.progreso?.anotar?.(`${bloque.id}.texto`, area.value);
            h.anotar(true);
          }
          decir(estado, vacio ? h.t('fias.explicar.vacio') : `${h.t('fias.explicar.modelo')} ${bloque.explicacion ?? ''}`, !vacio);
        });
        li.append(etiqueta, area);
        acciones(li, guardar);
      });
    }

    decidir();
    h.pistas(bloque, tarjeta);
  }

  window.DBVFias = Object.freeze({ pintar, cambiarLineas });
})();
