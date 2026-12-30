// =============================================================================
// dbv-java-course — Fase 0: modelo de los ficheros de un ejercicio, sin interfaz
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Las rutas se vuelven a validar en Rust antes de escribir nada en disco: aquí es solo para avisar pronto.
//
// @spec REQ-09

(() => {
  const TROZO = /^[\p{L}_$][\p{L}\p{N}_$]*$/u;
  const RESERVADO = /^(con|prn|aux|nul|com\d|lpt\d)$/i;
  const err = (error) => ({ ok: false, error });
  const ok = (value) => ({ ok: true, value });

  /** «Paciente» o «clinica/Paciente.java» → ruta normalizada (las tildes, en un solo carácter). */
  function normalizarRuta(texto) {
    const limpio = String(texto).trim().normalize('NFC');
    const ruta = limpio.endsWith('.java') ? limpio : `${limpio}.java`;
    const malo = ruta.slice(0, -5).split('/').find((p) => !TROZO.test(p) || RESERVADO.test(p));
    return malo === undefined ? ok(ruta) : err(`«${malo}» no vale como nombre: usa letras, números y _, y empieza por una letra.`);
  }

  /** Quita comentarios y textos para que no cuenten como código. */
  function soloCodigo(texto) {
    return texto.replace(/\/\*[\s\S]*?\*\/|\/\/[^\n]*|"""[\s\S]*?"""|"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'/g, ' ');
  }

  /** Nombre del tipo público de primer nivel, o `undefined`. */
  function tipoPublico(texto) {
    const codigo = soloCodigo(texto);
    const patron = /[{}]|\bpublic\s+(?:(?:abstract|final|sealed|non-sealed|strictfp)\s+)*(?:class|interface|enum|record|@interface)\s+([\p{L}_$][\p{L}\p{N}_$]*)/gu;
    let nivel = 0;
    let nombre;
    for (const hallado of codigo.matchAll(patron)) {
      if (hallado[0] === '{') nivel += 1;
      else if (hallado[0] === '}') nivel -= 1;
      else if (nivel === 0) nombre ??= hallado[1];
    }
    return nombre;
  }

  const nombreDe = (ruta) => ruta.slice(ruta.lastIndexOf('/') + 1, -5);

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
        activo = nuevo({ ruta: ruta.value, texto: `${paquete}public class ${nombreDe(ruta.value)} {\n\n}\n` });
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
        if (ficheros.length === 1) return err('Tiene que quedar al menos un fichero.');
        const i = ficheros.indexOf(f.value);
        ficheros.splice(i, 1);
        if (activo === f.value) activo = ficheros[Math.min(i, ficheros.length - 1)];
        return ok(activo);
      },
      textos: () => ficheros.map((f) => ({ ruta: f.ruta, texto: f.estado.doc.toString() })),
      /** Lo que `javac` rechazaría porque el fichero y su clase pública no se llaman igual. */
      avisos: () => ficheros.flatMap((f) => {
        const tipo = tipoPublico(f.estado.doc.toString());
        const distinto = tipo !== undefined && tipo.normalize('NFC') !== nombreDe(f.ruta);
        return distinto ? [{ ruta: f.ruta, mensaje: `La clase pública se llama «${tipo}», así que el fichero debe ser «${tipo}.java».` }] : [];
      }),
    };
  }

  globalThis.DBVProyecto = { crearProyecto, normalizarRuta, tipoPublico };
})();
