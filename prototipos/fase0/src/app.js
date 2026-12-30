// =============================================================================
// dbv-java-course — Fase 0: interfaz del prototipo: pestañas, editor, errores y consola
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-09

(() => {
  const $ = (id) => document.getElementById(id);
  const EJERCICIO = [
    { ruta: 'Principal.java', texto: 'public class Principal {\n  public static void main(String[] args) {\n    Paciente ana = new Paciente("Ana");\n    ana.anotar(new Medida(36.8));\n    ana.anotar(new Medida(38.2));\n    System.out.println(ana.nombre() + ": " + ana.ultima().grados() + " °C");\n  }\n}\n' },
    { ruta: 'Paciente.java', texto: 'public class Paciente {\n  private String nombre;\n  private Medida ultima;\n\n  public Paciente(String nombre) {\n    this.nombre = nombre;\n  }\n\n  public void anotar(Medida medida) {\n    ultima = medida;\n  }\n\n  public String nombre() {\n    return nombre;\n  }\n\n  public Medida ultima() {\n    return ultima;\n  }\n}\n' },
    { ruta: 'Medida.java', texto: '// Solo lectura: la usa el ejercicio.\npublic class Medida {\n  private double grados;\n\n  public Medida(double grados) {\n    this.grados = grados;\n  }\n\n  public double grados() {\n    return grados;\n  }\n}\n', soloLectura: true },
  ];
  const vista = DBVEditor.crearVista($('editor'));
  const proyecto = DBVProyecto.crearProyecto(EJERCICIO, (texto, { soloLectura }) =>
    DBVEditor.crearEstado(texto, { soloLectura, etiqueta: 'Código Java' }));
  let errores = [];
  let pendiente = null;

  const guardar = () => proyecto.guardar(vista.estado());
  const contar = (ruta) => errores.filter((e) => e.ruta === ruta).length;
  const decir = (texto) => { $('estado').textContent = texto; };

  function pintarPestanas(enfocar = false) {
    const botones = proyecto.lista().map(({ ruta, soloLectura, activo }) => {
      const boton = document.createElement('button');
      const n = contar(ruta);
      boton.type = 'button';
      boton.role = 'tab';
      boton.id = `tab-${ruta}`;
      boton.dataset.ruta = ruta;
      boton.tabIndex = activo ? 0 : -1;
      boton.setAttribute('aria-selected', String(activo));
      boton.setAttribute('aria-controls', 'editor');
      boton.textContent = ruta + (soloLectura ? ' · solo lectura' : '') + (n ? ` ⚠ ${n} ${n === 1 ? 'error' : 'errores'}` : '');
      boton.addEventListener('click', () => abrir(ruta));
      return boton;
    });
    $('pestanas').replaceChildren(...botones);
    const actual = proyecto.activo();
    $('editor').setAttribute('aria-labelledby', `tab-${actual.ruta}`);
    $('renombrar').disabled = actual.soloLectura;
    $('borrar').disabled = actual.soloLectura || botones.length === 1;
    if (enfocar) botones.find((b) => b.tabIndex === 0)?.focus();
  }

  function mostrar(enfocar) {
    vista.poner(proyecto.activo().estado);
    pintarPestanas(enfocar);
  }

  function abrir(ruta, enfocar = true) {
    guardar();
    if (proyecto.abrir(ruta).ok) mostrar(enfocar);
  }

  $('pestanas').addEventListener('keydown', (e) => {
    const rutas = proyecto.lista().map((f) => f.ruta);
    const i = rutas.indexOf(proyecto.activo().ruta);
    const destino = { ArrowRight: (i + 1) % rutas.length, ArrowLeft: (i - 1 + rutas.length) % rutas.length, Home: 0, End: rutas.length - 1 }[e.key];
    if (destino === undefined) return;
    e.preventDefault();
    abrir(rutas[destino]);
  });

  function pedir(modo) {
    pendiente = modo;
    const actual = proyecto.activo().ruta;
    $('nombre-etiqueta').textContent = { nueva: 'Nombre de la clase nueva', renombrar: `Nuevo nombre de ${actual}`, borrar: `¿Borrar ${actual}? No se puede deshacer.` }[modo];
    $('nombre').hidden = modo === 'borrar';
    $('nombre').value = modo === 'renombrar' ? actual.slice(0, -5) : '';
    $('aceptar').textContent = { nueva: 'Crear', renombrar: 'Cambiar nombre', borrar: 'Borrar' }[modo];
    $('formulario').hidden = false;
    (modo === 'borrar' ? $('cancelar') : $('nombre')).focus();
  }

  function cerrarFormulario() {
    $('formulario').hidden = true;
    $(pendiente).focus();
  }

  $('nueva').addEventListener('click', () => pedir('nueva'));
  $('renombrar').addEventListener('click', () => pedir('renombrar'));
  $('borrar').addEventListener('click', () => pedir('borrar'));
  $('cancelar').addEventListener('click', cerrarFormulario);
  $('formulario').addEventListener('keydown', (e) => { if (e.key === 'Escape') cerrarFormulario(); });
  $('formulario').addEventListener('submit', (e) => {
    e.preventDefault();
    guardar();
    const { ruta } = proyecto.activo();
    const hecho = { nueva: () => proyecto.anadir($('nombre').value), renombrar: () => proyecto.renombrar(ruta, $('nombre').value), borrar: () => proyecto.borrar(ruta) }[pendiente]();
    decir(hecho.ok ? '' : hecho.error);
    if (hecho.ok) {
      errores = [];
      $('errores').replaceChildren();
      $('formulario').hidden = true;
      mostrar(true);
    } else $('nombre').focus();
  });

  function pintarErrores() {
    $('errores').replaceChildren(...errores.map((e) => {
      const fila = document.createElement('li');
      const boton = document.createElement('button');
      boton.type = 'button';
      boton.textContent = e.linea ? `${e.ruta}, línea ${e.linea}: ${e.mensaje}` : `${e.ruta}: ${e.mensaje}`;
      boton.addEventListener('click', () => {
        abrir(e.ruta, false);
        vista.irA(e.linea || 1, e.columna || 1);
      });
      fila.append(boton);
      return fila;
    }));
    pintarPestanas();
  }

  $('ejecutar').addEventListener('click', async () => {
    guardar();
    errores = proyecto.avisos();
    pintarErrores();
    $('consola').textContent = '';
    if (errores.length) {
      decir('Antes de compilar: el fichero y su clase pública deben llamarse igual.');
      return;
    }
    $('ejecutar').disabled = true;
    decir('Compilando y ejecutando…');
    try {
      const r = await window.__TAURI__.core.invoke('ejecutar', { ficheros: proyecto.textos(), principal: $('principal').value.trim() });
      errores = r.errores;
      pintarErrores();
      $('consola').textContent = r.salida + r.errores_texto;
      if (!r.compila) decir(`No compila: ${errores.length} ${errores.length === 1 ? 'error' : 'errores'}.`);
      else if (r.fuera_de_tiempo) decir('Detenido: ha pasado el tiempo máximo.');
      else decir(`Terminado. Compilar: ${r.ms_compilar} ms. Ejecutar: ${r.ms_ejecutar} ms.`);
    } catch (e) {
      decir(`No se ha podido ejecutar: ${e}`);
    } finally {
      $('ejecutar').disabled = false;
    }
  });

  mostrar(false);
})();
