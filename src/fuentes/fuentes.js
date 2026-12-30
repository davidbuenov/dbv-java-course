// =============================================================================
// dbv-java-course — Fuentes adaptadas y su licencia
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Lista de lo que el curso usa de otros autores, con su licencia, para el diálogo «Acerca de». Es la misma que la de
// `THIRD-PARTY-NOTICES.md`: al añadir una hay que cambiar las dos. Un test lo comprueba.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVFuentes`.
//
// @spec RNF-02

(function () {
  'use strict';

  const FUENTES = Object.freeze([
    { id: 'temurin', nombre: 'Eclipse Temurin (OpenJDK 25): compila y ejecuta los programas', autoria: 'Eclipse Adoptium, Oracle y la comunidad OpenJDK', licencia: 'GPL-2.0 con excepción Classpath', url: 'https://adoptium.net/' },
    { id: 'codemirror', nombre: 'CodeMirror 6 y Lezer', autoria: 'Marijn Haverbeke y colaboradores', licencia: 'MIT', url: 'https://codemirror.net/' },
    { id: 'inter', nombre: 'Inter (tipografía)', autoria: 'The Inter Project Authors', licencia: 'SIL Open Font License 1.1', url: 'https://rsms.me/inter/' },
    { id: 'threejs', nombre: 'three.js', autoria: 'three.js authors', licencia: 'MIT', url: 'https://threejs.org/' },
    { id: 'tripo', nombre: 'Profesor Rust y Baby Rust (modelos 3D y animaciones hechos con Tripo AI)', autoria: 'David Bueno Vallejo', licencia: 'MIT', url: 'https://www.tripo3d.ai/' },
  ]);

  /**
   * Pinta la lista de fuentes. `abrir(url)` la abre en el navegador del sistema (si no se pasa, el enlace no navega).
   */
  function pintar(lista, o) {
    const items = FUENTES.map((f) => {
      const li = document.createElement('li');
      const enlace = document.createElement('a');
      enlace.href = f.url;
      enlace.textContent = f.nombre;
      enlace.addEventListener('click', (evento) => {
        evento.preventDefault(); // la ventana de la app no debe irse a una web
        o.abrir?.(f.url);
      });
      const detalle = document.createElement('span');
      detalle.textContent = ` — ${f.autoria}. ${o.t('fuentes.licencia', { licencia: f.licencia })}`;
      li.append(enlace, detalle);
      return li;
    });
    lista.replaceChildren(...items);
  }

  window.DBVFuentes = Object.freeze({ lista: FUENTES, pintar });
})();
