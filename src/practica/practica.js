// =============================================================================
// dbv-java-course — Panel de práctica: editor de código y consola
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Recibe el código de un bloque de la teoría (o de un ejercicio), lo deja editar y lo ejecuta con el ejecutor que
// le inyecta la app. Solo hay una ejecución a la vez y cada una lleva un número: el resultado de
// una ejecución que ya no es la actual (se detuvo, se cerró el panel o se abrió otro código) se descarta.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVPractica`.
//
// Un ejercicio tiene dos botones: «Comprobar» pasa sus pruebas y «Ejecutar» arranca el programa del alumno.
//
// @spec REQ-09, REQ-10, REQ-12, RNF-05

(function () {
  /**
   * @param {object} o
   * @param {HTMLElement} o.panel  contenedor (`<aside>`), oculto hasta que se abre un código
   * @param {(host: HTMLElement, opciones: object) => Promise<{obtener, poner, enfocar, destruir}>} o.crearEditor
   * @param {(peticion: {ficheros: object[], principal: string, tests: boolean}) => Promise<{ok: boolean, value?: object, error?: string}>} o.ejecutar
   * @param {() => Promise<void>} [o.detener]  cancela la ejecución en curso
   * @param {{soportada: () => boolean, enviar: (texto: string) => Promise<void>, cerrar: () => Promise<void>}} [o.entrada]  entrada por teclado de un programa en marcha (REQ-10); `soportada` dice si el ejecutor actual la admite
   * @param {() => string|null} o.donde  con qué Java se ejecuta (texto para el alumno) o `null` si no hay
   * @param {(id: string) => string|null} [o.codigoGuardado]  último código del alumno en ese id
   * @param {(id: string, texto: string|null) => void} [o.guardarCodigo]  `null` para olvidarlo
   * @param {(modo: 'pista'|'explicar') => void} [o.pedirAyuda]  si existe, el panel ofrece «Pedir una pista al tutor» o,
   *   si el código del editor acaba de ejecutarse sin errores, que el tutor lo explique (`explicar`)
   * @param {(id: string) => void} [o.alResolver]  se llama cuando pasan los tests de un ejercicio
   * @param {(base: string, nuevo: string) => Promise<object[]>} [o.diferencias]  zonas de `diffRegions` (src/ai/diff.js): con ellas, un ejercicio resuelto se puede comparar con su solución (REQ-22)
   * @param {(id: string) => boolean} [o.yaResuelto]  si el ejercicio ya estaba resuelto al abrirlo
   * @param {(capitulo: string, reto: string|null) => void} [o.abrirCapitulo]
   * @param {(opciones: object) => Promise<string>} o.confirmar  diálogo con botones (resuelve con la `key` elegida)
   * @param {(clave: string, vars?: object) => string} o.t
   */
  /** Iconos de los botones (trazo, heredan el color del texto). */
  const ICONOS = {
    play: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="currentColor"><path d="M6 4.2v11.6a.6.6 0 0 0 .9.5l9-5.8a.6.6 0 0 0 0-1L6.9 3.7a.6.6 0 0 0-.9.5z"/></svg>',
    stop: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="currentColor"><rect x="5" y="5" width="10" height="10" rx="1.5"/></svg>',
    undo: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M4 8h8a4 4 0 0 1 0 8H8"/><path d="M7 5L4 8l3 3"/></svg>',
    check: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M4 10.5l4 4 8-9"/></svg>',
    code: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M7 6L3 10l4 4"/><path d="M13 6l4 4-4 4"/></svg>',
    spark: '<svg aria-hidden="true" viewBox="0 0 20 20" width="14" height="14" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M10 2.5l1.7 4.3 4.3 1.7-4.3 1.7L10 14.5l-1.7-4.3L4 8.5l4.3-1.7z"/></svg>',
  };

  function create(o) {
    let editor = null;
    let actual = null; // { id, titulo, inicial, tests, fijos }
    let alCambiarActual = null; // el editor se crea una vez: este enlace apunta al código abierto ahora
    let ejecucion = 0; // número de la ejecución vigente; 0 = ninguna
    let contador = 0;
    let refs = null;

    /** ¿El programa del alumno lee del teclado? Es la misma regla que aplica el ejecutor. */
    const leeTeclado = () => Boolean(actual && editor && window.DBVJava.leeTeclado(editor.ficheros()));
    const programaPrincipal = () => (editor ? window.DBVJava.principal(editor.ficheros()) : null);

    function montarDom() {
      const cabecera = document.createElement('div');
      cabecera.className = 'practica-cabecera';
      const titulo = document.createElement('h2');
      titulo.id = 'practica-titulo';
      const cerrar = document.createElement('button');
      cerrar.type = 'button';
      cerrar.className = 'btn-icon';
      cerrar.textContent = '✕';
      cerrar.title = o.t('practica.cerrar');
      cerrar.setAttribute('aria-label', o.t('practica.cerrar'));
      cabecera.append(titulo, cerrar);

      const donde = document.createElement('p');
      donde.className = 'practica-donde';
      const host = document.createElement('div');
      host.className = 'practica-editor';

      const acciones = document.createElement('div');
      acciones.className = 'practica-acciones';
      const boton = (clave, clase, icono) => {
        const b = document.createElement('button');
        b.type = 'button';
        if (clase) b.className = clase;
        if (icono) b.insertAdjacentHTML('afterbegin', ICONOS[icono]);
        const texto = document.createElement('span');
        texto.textContent = o.t(clave);
        b.append(texto);
        return b;
      };
      const comprobar = boton('practica.comprobar', 'practica-ejecutar practica-comprobar', 'check');
      const ejecutar = boton('practica.ejecutar', 'practica-ejecutar practica-programa-btn', 'play');
      const detener = boton('practica.detener', 'practica-detener', 'stop');
      detener.classList.add('hidden');
      const reiniciar = boton('practica.reiniciar', '', 'undo');
      const contexto = boton('practica.verContexto', 'practica-contexto-btn', 'code');
      contexto.setAttribute('aria-expanded', 'false');
      acciones.append(comprobar, ejecutar, detener, reiniciar, contexto);
      const ayuda = o.pedirAyuda ? boton('practica.pedirAyuda', 'practica-ayuda', 'spark') : null;
      if (ayuda) {
        ayuda.addEventListener('click', () => o.pedirAyuda(funciona() ? 'explicar' : 'pista'));
        acciones.append(ayuda);
      }
      const programa = document.createElement('div');
      programa.className = 'practica-programa hidden';
      programa.id = 'practica-programa';
      contexto.setAttribute('aria-controls', programa.id);

      const estado = document.createElement('p');
      estado.className = 'practica-estado';
      estado.setAttribute('role', 'status');
      const consola = document.createElement('pre');
      consola.className = 'practica-consola';
      consola.setAttribute('role', 'log');
      consola.setAttribute('aria-label', o.t('practica.consola'));
      consola.tabIndex = 0; // se puede recorrer con el teclado: tiene su propio desplazamiento

      // Entrada por teclado del programa en marcha (REQ-10): solo se ve mientras el programa la espera.
      const entrada = document.createElement('form');
      entrada.className = 'practica-entrada hidden';
      const entradaEtiqueta = document.createElement('label');
      entradaEtiqueta.htmlFor = 'practica-entrada-texto';
      entradaEtiqueta.textContent = o.t('practica.entrada');
      const entradaTexto = document.createElement('input');
      entradaTexto.type = 'text';
      entradaTexto.id = 'practica-entrada-texto';
      entradaTexto.autocomplete = 'off';
      entradaTexto.spellcheck = false;
      entradaTexto.setAttribute('aria-describedby', 'practica-entrada-ayuda');
      const entradaEnviar = boton('practica.enviar', '');
      entradaEnviar.type = 'submit';
      const entradaFin = boton('practica.finEntrada', '');
      const entradaAyuda = document.createElement('p');
      entradaAyuda.id = 'practica-entrada-ayuda';
      entradaAyuda.className = 'practica-entrada__ayuda';
      entradaAyuda.textContent = o.t('practica.entradaAyuda');
      entrada.append(entradaEtiqueta, entradaTexto, entradaEnviar, entradaFin, entradaAyuda);

      // Los ficheros que ha escrito el programa (capítulo de ficheros).
      const creados = document.createElement('div');
      creados.className = 'practica-creados hidden';

      const vacio = document.createElement('p');
      vacio.className = 'practica-vacio';
      vacio.textContent = o.t('practica.vacio');
      const contenido = document.createElement('div');
      contenido.className = 'practica-contenido';
      // Código que propone la IA (REQ-23): se dice quién lo escribió y que hay que leerlo antes de ejecutarlo.
      const avisoIA = document.createElement('p');
      avisoIA.className = 'practica-aviso-ia hidden';
      avisoIA.setAttribute('role', 'note');
      avisoIA.textContent = o.t('practica.avisoIA');
      // Ejercicio propuesto por la IA (REQ-23): su enunciado, encima del editor.
      const enunciado = document.createElement('p');
      enunciado.className = 'practica-enunciado hidden';
      const diseno = document.createElement('p'); // lo que escribió antes de programar (REQ-06)
      diseno.className = 'practica-enunciado hidden';
      // Errores explicados (REQ-12): justo encima de la consola, que conserva el mensaje original.
      const errores = window.DBVErrores.panel({ t: o.t, irA: (ruta, linea, columna) => editor?.irA(ruta, linea, columna), abrirCapitulo: (c) => o.abrirCapitulo?.(c, null) });
      const trasResolver = document.createElement('div');
      trasResolver.className = 'practica-tras hidden';
      // Comparar con la solución: vista en paralelo, el editor sigue ahí con el código del alumno.
      const compararBtn = boton('practica.comparar', 'btn-secundario');
      const comparar = document.createElement('section');
      comparar.className = 'practica-comparar hidden';
      comparar.setAttribute('aria-labelledby', 'practica-comparar-titulo');
      const compararCab = document.createElement('div');
      compararCab.className = 'practica-comparar__cabecera';
      const compararTitulo = document.createElement('h3');
      compararTitulo.id = 'practica-comparar-titulo';
      compararTitulo.tabIndex = -1;
      compararTitulo.textContent = o.t('practica.compararTitulo');
      const volver = boton('practica.volverEditor', '');
      compararCab.append(compararTitulo, volver);
      const compararCuerpo = document.createElement('div');
      compararCuerpo.className = 'practica-comparar__cuerpo';
      comparar.append(compararCab, compararCuerpo);
      trasResolver.append(compararBtn, comparar);
      contenido.append(donde, avisoIA, enunciado, diseno, host, acciones, programa, estado, trasResolver, errores.nodo, consola, entrada, creados);
      o.panel.replaceChildren(cabecera, vacio, contenido);
      refs = { titulo, cerrar, donde, avisoIA, host, ayuda, comprobar, ejecutar, detener, reiniciar, contexto, programa, vacio, contenido, estado, consola, entrada, entradaTexto, entradaFin, creados, errores, enunciado, diseno, trasResolver, compararBtn, comparar, compararTitulo, compararCuerpo };
      compararBtn.addEventListener('click', compararConSolucion);
      volver.addEventListener('click', () => {
        comparar.classList.add('hidden');
        editor?.enfocar();
      });
      entrada.addEventListener('submit', (e) => {
        e.preventDefault();
        enviarLinea();
      });
      entradaFin.addEventListener('click', cerrarEntrada);
      contexto.addEventListener('click', () => alternarContexto());
      cerrar.addEventListener('click', cerrarPanel);
      comprobar.addEventListener('click', () => lanzar('pruebas'));
      ejecutar.addEventListener('click', () => lanzar('programa'));
      detener.addEventListener('click', parar);
      reiniciar.addEventListener('click', reiniciarCodigo);
    }

    /** Manda al programa la línea escrita y la deja en la consola, como haría una terminal. @spec REQ-10 */
    async function enviarLinea() {
      const texto = refs.entradaTexto.value;
      if (ejecucion !== 0 && o.entrada) {
        try {
          await o.entrada.enviar(texto);
          refs.consola.textContent += `${texto}\n`;
          refs.entradaTexto.value = '';
        } catch (error) {
          refs.estado.textContent = String(error?.message ?? error);
        }
        refs.entradaTexto.focus();
      }
    }

    async function cerrarEntrada() {
      if (ejecucion !== 0 && o.entrada) {
        try {
          await o.entrada.cerrar();
          refs.estado.textContent = o.t('practica.entradaCerrada');
        } catch (error) {
          refs.estado.textContent = String(error?.message ?? error);
        }
      }
    }

    /** La fila de entrada solo se ve con un programa en marcha que lee del teclado y un ejecutor que lo admite. */
    function mostrarEntrada(si) {
      refs.entrada.classList.toggle('hidden', !(si && o.entrada?.soportada()));
    }

    function mostrarDonde() {
      const donde = o.donde();
      refs.donde.textContent = donde ? o.t('practica.dondeEjecuta', { donde }) : o.t('practica.sinEjecutor');
      mostrarBotones();
    }

    /** ¿Tiene algo que comprobar? Un ejercicio con pruebas o un reto de «romper». */
    const seComprueba = () => Boolean(actual?.tests || actual?.romper);

    /** «Comprobar» solo en los ejercicios; «Ejecutar», si hay una clase con `main` (o no hay otra cosa que hacer). */
    function mostrarBotones() {
      const parado = Boolean(o.donde()) && ejecucion === 0;
      const conPruebas = seComprueba();
      const conMain = programaPrincipal() !== null;
      refs.comprobar.classList.toggle('hidden', !conPruebas);
      refs.comprobar.disabled = !parado;
      refs.ejecutar.classList.toggle('hidden', conPruebas && !conMain);
      refs.ejecutar.classList.toggle('practica-ejecutar', !conPruebas);
      refs.ejecutar.disabled = !parado;
    }

    function ocupado(si, modo = null) {
      mostrarBotones();
      refs.detener.classList.toggle('hidden', !si);
      refs.reiniciar.disabled = si;
      mostrarEntrada(si && modo === 'programa' && leeTeclado());
    }

    /** Lo que se compila de verdad: el código del editor y, si es un ejercicio, las pruebas que añade el curso. */
    function partes() {
      return { tuyo: editor ? editor.obtener() : '', curso: actual?.tests || '' };
    }

    function componer() {
      const { tuyo, curso } = partes();
      return curso ? `${tuyo.replace(/\n*$/, '\n')}\n${curso}` : tuyo;
    }

    /** Pinta el programa completo, separando lo del alumno de lo que añade el curso. */
    function pintarContexto() {
      const { tuyo, curso } = partes();
      const bloque = (clase, titulo, texto) => {
        const caja = document.createElement('div');
        caja.className = `practica-programa__parte ${clase}`;
        const cab = document.createElement('p');
        cab.className = 'practica-programa__titulo';
        cab.textContent = titulo;
        const pre = document.createElement('pre');
        pre.tabIndex = 0;
        pre.setAttribute('aria-label', titulo);
        const code = document.createElement('code');
        code.textContent = texto.replace(/\s+$/, '');
        pre.append(code);
        caja.append(cab, pre);
        return caja;
      };
      const nota = document.createElement('p');
      nota.className = 'practica-programa__nota';
      nota.textContent = o.t(curso ? 'practica.contextoTests' : 'practica.contextoTal');
      const hijos = [nota, bloque('es-tuyo', o.t('practica.contextoTuyo'), tuyo)];
      if (curso) hijos.push(bloque('es-curso', o.t('practica.contextoCurso'), curso));
      refs.programa.replaceChildren(...hijos);
    }

    function alternarContexto(forzar) {
      let abierto = false;
      if (refs && actual) {
        abierto = forzar ?? refs.programa.classList.contains('hidden');
        if (abierto) pintarContexto();
        refs.programa.classList.toggle('hidden', !abierto);
        refs.contexto.setAttribute('aria-expanded', String(abierto));
      }
      return abierto;
    }

    function escribir(texto) {
      refs.consola.textContent = texto;
      if (!texto) {
        refs.errores.ocultar();
        editor?.marcar([]);
        mostrarCreados([]);
        ofrecerTrasResolver(false);
      }
    }

    /** Lo que ha escrito el programa en su carpeta. @spec REQ-10 */
    function mostrarCreados(ficheros) {
      const partes = ficheros.flatMap((f) => {
        const pre = document.createElement('pre');
        pre.className = 'practica-consola';
        pre.tabIndex = 0;
        pre.setAttribute('aria-label', f.ruta);
        pre.textContent = f.texto;
        return [Object.assign(document.createElement('p'), { textContent: o.t('practica.haEscrito', { fichero: f.ruta }) }), pre];
      });
      refs.creados.replaceChildren(...partes);
      refs.creados.classList.toggle('hidden', partes.length === 0);
    }

    /** Con un ejercicio resuelto se puede comparar el código propio con la solución. */
    function ofrecerTrasResolver(si) {
      refs.trasResolver.classList.toggle('hidden', !(si && o.diferencias && actual?.solucion));
      refs.comparar.classList.add('hidden');
    }

    /** Vista en paralelo del código del alumno y la solución del curso. */
    async function compararConSolucion() {
      const mio = actual;
      let contenido;
      try {
        const zonas = await o.diferencias(editor.obtener(), mio.solucion);
        contenido = window.DBVComparar.hayCambios(zonas)
          ? window.DBVComparar.pintar(zonas, o.t)
          : Object.assign(document.createElement('p'), { textContent: o.t('practica.compararIgual') });
      } catch (error) {
        contenido = Object.assign(document.createElement('p'), { textContent: o.t('practica.compararNoSePudo', { error: String(error?.message ?? error) }) });
      }
      if (actual === mio) {
        refs.compararCuerpo.replaceChildren(contenido);
        refs.comparar.classList.remove('hidden');
        refs.compararTitulo.focus();
      }
    }

    /** Explica en español los errores de la ejecución y los señala en las pestañas. @spec REQ-12 */
    function explicarErrores(resultado) {
      const lista = window.DBVErrores.analizar(resultado, editor.ficheros());
      refs.errores.mostrar(lista);
      editor.marcar(lista.filter((e) => !e.ajeno));
      return lista;
    }

    /** Lo que escribe en vivo un programa interactivo (si la ejecución sigue siendo la vigente). */
    function alSalida(numero, evento) {
      if (ejecucion === numero) refs.consola.textContent += evento.text;
    }

    /** ¿El mismo programa? El editor devuelve los ficheros ya ordenados y con su cabecera, que el original puede no traer. */
    const esElMismo = (a, b) => {
      const [x, y] = [a, b].map((texto) => window.DBVJava.unir(window.DBVJava.separar(texto)).replace(/\n+$/, ''));
      return x === y;
    };

    /** Guarda lo escrito; si ha vuelto a quedar como el original, olvida la versión guardada. @spec REQ-19 */
    function guardarSiCambia(codigo, texto) {
      if (!esElMismo(texto, codigo.inicial)) {
        codigo.guardado = true;
        o.guardarCodigo?.(codigo.id, texto);
      } else if (codigo.guardado) {
        codigo.guardado = false;
        o.guardarCodigo?.(codigo.id, null);
      }
    }

    /**
     * ¿El código del editor es el que acaba de ejecutarse sin errores? Entonces no hay pista que dar: el botón del tutor
     * pide que se lo explique (el alumno quiere entenderlo, no arreglarlo).
     */
    const funciona = () => Boolean(actual?.funcionaCon != null && editor && editor.obtener() === actual.funcionaCon);
    function rotularAyuda() {
      const texto = refs?.ayuda?.querySelector('span');
      if (texto) texto.textContent = o.t(funciona() ? 'practica.pedirExplicacion' : 'practica.pedirAyuda');
    }

    /** Qué deben saber los personajes de una ejecución: resuelto, no compila, pruebas que fallan. */
    function eventoDe(resultado, resuelto, modo) {
      let evento = null;
      if (resuelto) evento = 'resuelto';
      else if (resultado.noCompila) evento = 'error-compilador';
      else if (!resultado.exito && modo === 'pruebas') evento = 'fallo';
      return evento;
    }

    /** Texto de la consola a partir del resultado de una ejecución. */
    function formatear(resultado) {
      const { salida = '', error = '', detalle = '' } = resultado;
      return [salida, error, detalle].filter((parte) => parte.trim()).join('\n').trimEnd();
    }

    /** Los riesgos del código de la IA que el alumno aún no ha visto (REQ-23); vacío si no es de la IA o ya los aceptó. */
    function riesgosSinAvisar() {
      return actual?.origenIA && !actual.avisado ? (window.DBVRiesgos?.detectar(componer()) ?? []) : [];
    }

    /** Un código de la IA que toca archivos, red, procesos o el entorno pide confirmación la primera vez. */
    async function aceptaRiesgos(riesgos) {
      const eleccion = await o.confirmar({
        title: o.t('practica.riesgosTitulo'),
        text: `${o.t('practica.riesgosTexto')} ${riesgos.map((r) => o.t(`practica.riesgo.${r}`)).join(' · ')}`,
        choices: [
          { key: 'cancel', label: o.t('practica.cancelar') },
          { key: 'ok', label: o.t('practica.ejecutarIgual'), tone: 'danger' },
        ],
      });
      if (eleccion === 'ok' && actual) actual.avisado = true;
      return eleccion === 'ok';
    }

    /** Lo que se le manda al ejecutor, o `null` si no hay nada que arrancar. */
    function peticion(modo) {
      const ficheros = editor.ficheros().map(({ ruta, texto }) => ({ ruta, texto }));
      const principal = modo === 'pruebas' ? 'Pruebas' : window.DBVJava.principal(ficheros);
      // Las pruebas del curso mandan: si el alumno tiene un fichero que se llama igual, se usa el del curso.
      const pruebas = modo === 'pruebas' ? window.DBVJava.separar(actual.tests).map(({ ruta, texto }) => ({ ruta, texto })) : [];
      const suyos = ficheros.filter((f) => !pruebas.some((p) => p.ruta === f.ruta));
      return principal ? { ficheros: [...suyos, ...pruebas], principal, tests: modo === 'pruebas' } : null;
    }

    /**
     * Reto «romper»: la prueba del alumno solo vale si falla con el código de la IA y pasa con el correcto.
     * @spec REQ-16
     */
    async function probarPrueba(vigente) {
      const prueba = window.DBVJava.separar(editor.obtener());
      const con = (codigo) => o.ejecutar({ ficheros: [...window.DBVJava.separar(codigo).filter((f) => !prueba.some((p) => p.ruta === f.ruta)), ...prueba].map(({ ruta, texto }) => ({ ruta, texto })), principal: 'MiPrueba', tests: true });
      const ia = await con(actual.romper.ia);
      let respuesta = ia;
      if (ia.ok && !ia.value.noCompila && vigente()) { // si se ha detenido, no se arranca la segunda mitad
        const bien = await con(actual.romper.solucion);
        if (!bien.ok) respuesta = bien;
        else {
          const delata = !ia.value.exito;
          const justa = bien.value.exito;
          const parte = (titulo, r) => `${o.t(titulo)}\n${formatear(r)}`;
          respuesta = {
            ok: true,
            value: {
              exito: delata && justa,
              clave: delata && justa ? 'romper.conseguido' : delata ? 'romper.injusta' : 'romper.noDelata',
              salida: `${parte('romper.conIA', ia.value)}\n\n${parte('romper.conBien', bien.value)}`,
              error: '', detalle: '', enVivo: false, ficheros: [], noCompila: false,
            },
          };
        }
      }
      return respuesta;
    }

    /** @param {'pruebas'|'programa'} [modo]  sin él, las pruebas si es un ejercicio */
    async function lanzar(modo = seComprueba() ? 'pruebas' : 'programa') {
      let result = false;
      // Sin riesgos no se espera nada: la ejecución empieza en el mismo instante que antes.
      const listo = () => Boolean(editor && actual && ejecucion === 0 && o.donde());
      const riesgos = listo() ? riesgosSinAvisar() : [];
      const permitido = riesgos.length ? await aceptaRiesgos(riesgos) : true;
      const pedido = permitido && listo() ? (actual.romper && modo === 'pruebas' ? { romper: true } : peticion(modo)) : null;
      if (permitido && listo() && !pedido) refs.estado.textContent = o.t('practica.sinMain');
      if (pedido) {
        contador += 1;
        const mia = contador;
        ejecucion = mia;
        escribir('');
        ocupado(true, modo);
        refs.estado.textContent = o.t(modo === 'pruebas' ? 'practica.comprobando' : 'practica.ejecutando');
        const ejecutado = editor.obtener();
        let respuesta;
        try {
          respuesta = pedido.romper ? await probarPrueba(() => ejecucion === mia) : await o.ejecutar({ ...pedido, alSalida: (evento) => alSalida(mia, evento) });
        } catch (error) {
          respuesta = { ok: false, error: String(error?.message ?? error) };
        }
        if (ejecucion === mia) { // si no, se detuvo, se cerró el panel o se abrió otro código
          ejecucion = 0;
          ocupado(false);
          if (respuesta.ok) terminar(respuesta.value, modo, ejecutado);
          else {
            escribir(respuesta.error);
            refs.estado.textContent = o.t('practica.noSePudo');
          }
          result = true;
        }
      }
      return result;
    }

    /** Enseña el resultado de una ejecución que ha llegado a su fin. */
    function terminar(resultado, modo, ejecutado) {
      // Si la salida llegó en vivo ya está en la consola: solo falta lo que añade el ejecutor (límite de tiempo…).
      const texto = formatear(resultado.enVivo ? { detalle: resultado.detalle } : resultado);
      if (!resultado.enVivo) refs.consola.textContent = texto;
      else if (texto) refs.consola.textContent = `${refs.consola.textContent.replace(/\n*$/, '\n')}${texto}`;
      const errores = explicarErrores(resultado.enVivo ? { ...resultado, error: refs.consola.textContent } : resultado);
      mostrarCreados(resultado.ficheros ?? []);
      const resuelto = Boolean(resultado.exito && modo === 'pruebas');
      let clave = 'practica.fallo';
      if (resuelto) clave = resultado.clave ?? 'practica.resuelto';
      else if (resultado.exito) clave = 'practica.termino';
      else if (resultado.noCompila) clave = errores.length === 1 ? 'practica.unError' : 'practica.noCompila';
      else if (resultado.clave) clave = resultado.clave;
      else if (modo === 'pruebas') clave = 'practica.pruebasFallan';
      refs.estado.textContent = o.t(clave, { n: errores.length });
      if (resuelto) o.alResolver?.(actual.id);
      ofrecerTrasResolver(resuelto);
      o.alEvento?.(eventoDe(resultado, resuelto, modo));
      actual.funcionaCon = resultado.exito ? ejecutado : null;
      rotularAyuda();
    }

    async function parar() {
      if (ejecucion !== 0) {
        ejecucion = 0; // lo que devuelva la ejecución detenida ya no vale
        ocupado(false);
        refs.estado.textContent = o.t('practica.detenida');
        await o.detener?.();
      }
    }

    async function reiniciarCodigo() {
      if (!actual) return;
      const eleccion = await o.confirmar({
        title: o.t('practica.reiniciarTitulo'),
        text: o.t('practica.reiniciarTexto'),
        choices: [
          { key: 'cancel', label: o.t('practica.cancelar') },
          { key: 'ok', label: o.t('practica.reiniciar'), tone: 'danger' },
        ],
      });
      if (eleccion === 'ok') {
        editor.poner(actual.inicial, actual.fijos);
        mostrarBotones();
        o.guardarCodigo?.(actual.id, null);
        escribir('');
        refs.estado.textContent = '';
        editor.enfocar();
      }
    }

    function cerrarPanel() {
      ejecucion = 0;
      o.detener?.();
      o.panel.classList.add('hidden');
      o.alCerrar?.();
    }

    let cola = Promise.resolve();
    /** Abre un código. De uno en uno: dos clics seguidos no pueden crear dos editores ni usar uno a medio cargar. */
    function abrir(codigo) {
      const turno = cola.then(() => abrirAhora(codigo));
      cola = turno.catch(() => {}); // si uno falla (lo sabe quien lo pidió), el siguiente se abre igual
      return turno;
    }

    /** Si es el mismo que ya estaba, conserva lo que el alumno haya escrito. */
    async function abrirAhora({ id, titulo, codigo, tests = '', fijos = [], romper = null, diseno = '', origen = '', solucion = '', enunciado = '' }) {
      if (!refs) montarDom();
      o.panel.classList.remove('hidden');
      refs.titulo.textContent = titulo;
      refs.vacio.classList.add('hidden');
      refs.contenido.classList.remove('hidden');
      if (!actual || actual.id !== id) {
        await parar();
        actual = { id, titulo, inicial: codigo, tests, fijos, romper, solucion, origenIA: origen === 'ia', avisado: false };
        refs.avisoIA.classList.toggle('hidden', !actual.origenIA);
        refs.avisoIA.textContent = o.t(actual.origenIA && tests ? 'practica.avisoEjercicioIA' : 'practica.avisoIA');
        refs.enunciado.replaceChildren(window.DBVErrores.conCodigo(document.createDocumentFragment(), enunciado));
        refs.enunciado.classList.toggle('hidden', !enunciado);
        refs.diseno.classList.toggle('hidden', !diseno);
        refs.diseno.replaceChildren(Object.assign(document.createElement('strong'), { textContent: o.t('practica.tuDiseno') }), `\n${diseno}`);
        const mio = actual;
        const guardado = actual.origenIA ? null : (o.codigoGuardado?.(id) ?? null);
        actual.guardado = guardado !== null;
        const empezar = guardado ?? codigo;
        escribir('');
        refs.estado.textContent = '';
        const alCambiar = (texto) => {
          // El código de la IA no se guarda: cada vez que la IA muestra uno es un id nuevo y se acumularían.
          if (actual === mio && !mio.origenIA) guardarSiCambia(mio, texto);
          if (actual === mio && !refs.programa.classList.contains('hidden')) pintarContexto();
          if (actual === mio) {
            rotularAyuda();
            mostrarBotones();
          }
        };
        if (editor) editor.poner(empezar, fijos);
        else editor = await o.crearEditor(refs.host, { doc: empezar, fijos, t: o.t, alCambiar: (texto) => alCambiarActual?.(texto) });
        alCambiarActual = alCambiar;
        ofrecerTrasResolver(Boolean(o.yaResuelto?.(id))); // un ejercicio resuelto en otra sesión también se puede revisar
        rotularAyuda();
      }
      mostrarDonde();
      if (!refs.programa.classList.contains('hidden')) pintarContexto();
      editor.enfocar();
      return actual.id;
    }

    /** Muestra el panel aunque no haya ningún código abierto: entonces explica cómo abrir uno. */
    function mostrar() {
      if (!refs) montarDom();
      if (!actual) {
        refs.titulo.textContent = o.t('panel.editor');
        refs.vacio.classList.remove('hidden');
        refs.contenido.classList.add('hidden');
      }
      o.panel.classList.remove('hidden');
    }

    /** Lo que sabe el tutor del código abierto (sin solución): el texto del editor y lo que haya en la consola. */
    function estado() {
      return actual && editor ? { id: actual.id, titulo: actual.titulo, codigo: editor.obtener(), consola: refs?.consola.textContent ?? '', tests: seComprueba() } : null;
    }

    /** ¿Tiene el alumno cambios que se perderían al sustituir el código abierto? */
    const hayCambios = () => Boolean(actual && editor && !esElMismo(editor.obtener(), actual.inicial));

    /** ¿Hay cambios que no se guardan? Solo el código que propuso la IA (el de los ejercicios se guarda al teclear). */
    const cambiosSinGuardar = () => Boolean(actual?.origenIA) && hayCambios();

    /** Lleva el foco al botón «Ejecutar» (la IA deja el programa preparado, pero no lo ejecuta). */
    const enfocarEjecutar = () => (seComprueba() ? refs?.comprobar : refs?.ejecutar)?.focus();

    return { estado, hayCambios, cambiosSinGuardar, enfocarEjecutar, abrir, mostrar, alternarContexto, contexto: () => (actual ? componer() : null), visible: () => !o.panel.classList.contains('hidden'), ejecutar: (modo) => lanzar(modo), detener: parar, reiniciar: reiniciarCodigo, cerrar: cerrarPanel, actualizarDonde: () => refs && mostrarDonde(), codigo: () => editor?.obtener() ?? null };
  }

  window.DBVPractica = { create };
})();
