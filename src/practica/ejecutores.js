// =============================================================================
// dbv-java-course — Ejecutor local: adapta los comandos de Rust al contrato del panel de práctica
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// El panel (practica.js) espera `{ok, value:{exito, salida, error, detalle}} | {ok:false, error}`; el comando
// `runner_run` de Rust devuelve `RunResult` (src-tauri/src/runner.rs). Aquí se traduce, y los avisos
// («se pasó del tiempo», «salida recortada»…) salen en el idioma de la interfaz.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVEjecutores`.
//
// @spec REQ-10

(function () {
  'use strict';

  /**
   * Convierte el resultado de Rust en lo que muestra el panel.
   * @spec REQ-10
   */
  function traducirResultado(r, t) {
    const detalles = [];
    if (r.timedOut) detalles.push(t('practica.tiempoAgotado', { s: r.limitSecs }));
    if (r.truncated) detalles.push(t('practica.salidaRecortada'));
    if (!r.success && !r.timedOut && !r.cancelled && r.phase === 'run' && r.exitCode !== null && r.exitCode !== undefined) {
      detalles.push(t('practica.codigoSalida', { codigo: r.exitCode }));
    }
    return {
      exito: Boolean(r.success),
      cancelada: Boolean(r.cancelled),
      noCompila: r.phase === 'compile' && !r.success && !r.timedOut && !r.cancelled,
      salida: r.stdout || '',
      error: r.stderr || '',
      detalle: detalles.join('\n'),
      enVivo: Boolean(r.live),
      ficheros: r.files ?? [],
    };
  }

  /**
   * Ejecutor con el Java que trae la app (o, si no lo hubiera, el del equipo).
   * @param {object} o
   * @param {(orden: string, args?: object) => Promise<any>} o.invoke  `window.__TAURI__.core.invoke`
   * @param {(clave: string, vars?: object) => string} o.t
   * @param {(evento: string, alRecibir: (e: {payload: any}) => void) => Promise<() => void>} [o.listen]  `window.__TAURI__.event.listen`
   * @spec REQ-08, REQ-10
   */
  function local(o) {
    let java = null;

    async function detectar() {
      try {
        java = (await o.invoke('runner_detect')) || null;
      } catch {
        java = null;
      }
      return java;
    }

    /** `ficheros`: `[{ruta, texto}]`; `principal`: la clase con `main`; con `alSalida`, la salida interactiva llega en vivo. */
    async function ejecutar({ ficheros, principal, tests = false, alSalida }) {
      let respuesta;
      let dejarDeEscuchar = null;
      try {
        if (alSalida && o.listen) dejarDeEscuchar = await o.listen('runner-output', (e) => alSalida(e.payload));
        const files = ficheros.map(({ ruta, texto }) => ({ ruta, texto }));
        respuesta = { ok: true, value: traducirResultado(await o.invoke('runner_run', { files, main: principal, tests }), o.t) };
      } catch (e) {
        respuesta = { ok: false, error: String(e) };
      } finally {
        dejarDeEscuchar?.();
      }
      return respuesta;
    }

    async function enviar(texto) {
      await o.invoke('runner_send_input', { text: texto });
    }

    async function cerrarEntrada() {
      await o.invoke('runner_close_input');
    }

    async function detener() {
      try {
        await o.invoke('runner_cancel');
      } catch {
        /* nada que cancelar */
      }
    }

    return { detectar, ejecutar, detener, enviar, cerrarEntrada, disponible: () => java !== null, incluido: () => Boolean(java?.bundled), version: () => java?.version ?? null };
  }

  window.DBVEjecutores = Object.freeze({ local, traducirResultado });
})();
