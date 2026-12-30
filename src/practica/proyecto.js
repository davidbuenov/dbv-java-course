// =============================================================================
// dbv-java-course — Los ficheros que hay abiertos en el editor
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Modelo sin DOM: añadir, renombrar, borrar y cambiar de fichero. Cada uno guarda su estado del editor (texto, cursor e
// historial). Lo pinta `pestanas.js`. Las rutas se vuelven a validar en Rust antes de escribir nada en disco.
//
// @spec REQ-09

(() => {
  'use strict';

  const { normalizarRuta, tipoPublico, nombreDe, esJava } = globalThis.DBVJava;
  const err = (error) => ({ ok: false, error });
  const ok = (value) => ({ ok: true, value });

  /** `crearEstado(texto, {ruta, soloLectura})` crea el estado del editor de cada fichero. */
  function crearProyecto(iniciales, crearEstado) {
    const nuevo = ({ ruta, texto, soloLectura = false }) => ({ ruta, soloLectura, estado: crearEstado(texto, { ruta, soloLectura }) });
    const ficheros = iniciales.map(nuevo);
    let activo = ficheros[0];
    const buscar = (ruta) => ficheros.find((f) => f.ruta === ruta);
    const ocupada = (ruta, salvo) => ficheros.some((f) => f !== salvo && f.ruta.toLowerCase() === ruta.toLowerCase());

    function rutaLibre(texto, salvo) {
      const ruta = normalizarRuta(texto);
      return ruta.ok && ocupada(ruta.value, salvo) ? err(`Ya hay un fichero «${ruta.value}».`) : ruta;
    }

    function editable(ruta) {
      const f = buscar(ruta);
      let resultado = err(`No existe «${ruta}».`);
      if (f) resultado = f.soloLectura ? err(`«${ruta}» es de solo lectura.`) : ok(f);
      return resultado;
    }

    return {
      lista: () => ficheros.map(({ ruta, soloLectura }) => ({ ruta, soloLectura, activo: activo.ruta === ruta })),
      activo: () => activo,
      /** Guarda el estado que tenía la vista antes de cambiar de pestaña. */
      guardar(estado) { activo.estado = estado; },
      abrir(ruta) {
        const f = buscar(ruta);
        if (f) activo = f;
        return f ? ok(f) : err(`No existe «${ruta}».`);
      },
      anadir(texto) {
        const ruta = rutaLibre(texto);
        if (!ruta.ok) return ruta;
        const partes = ruta.value.split('/').slice(0, -1);
        const paquete = partes.length ? `package ${partes.join('.')};\n\n` : '';
        activo = nuevo({ ruta: ruta.value, texto: esJava(ruta.value) ? `${paquete}public class ${nombreDe(ruta.value)} {\n\n}\n` : '' });
        ficheros.push(activo);
        return ok(activo);
      },
      renombrar(actual, texto) {
        const f = editable(actual);
        const ruta = f.ok ? rutaLibre(texto, f.value) : f;
        if (ruta.ok) f.value.ruta = ruta.value;
        return ruta.ok ? f : ruta;
      },
      borrar(ruta) {
        const f = editable(ruta);
        if (!f.ok) return f;
        if (ficheros.filter((x) => !x.soloLectura).length === 1) return err('Tiene que quedar al menos un fichero tuyo.');
        const i = ficheros.indexOf(f.value);
        ficheros.splice(i, 1);
        if (activo === f.value) activo = ficheros[Math.min(i, ficheros.length - 1)];
        return ok(activo);
      },
      textos: () => ficheros.map((f) => ({ ruta: f.ruta, texto: f.estado.doc.toString(), soloLectura: f.soloLectura })),
      /** Lo que `javac` rechazaría porque el fichero y su clase pública no se llaman igual. */
      avisos: () => ficheros.filter((f) => esJava(f.ruta)).flatMap((f) => {
        const tipo = tipoPublico(f.estado.doc.toString());
        const distinto = tipo !== undefined && tipo.normalize('NFC') !== nombreDe(f.ruta);
        return distinto ? [{ ruta: f.ruta, mensaje: `La clase pública se llama «${tipo}», así que el fichero debe ser «${tipo}.java».` }] : [];
      }),
    };
  }

  globalThis.DBVProyecto = Object.freeze({ crearProyecto });
})();
