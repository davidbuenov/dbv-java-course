// =============================================================================
// dbv-java-course — Editor de código (CodeMirror 6): entrada del empaquetado
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// `scripts/editor/empaquetar.mjs` convierte esto en `src/vendor/editor.js` (un script clásico que cuelga de
// `window.DBVEditor`), porque la app no usa bundler. Los colores salen de las variables del tema de la app
// (`src/styles.css`, clases `tok-*`), así que cada tema los trae con su contraste.
//
// @spec REQ-09

import { redo, undo } from '@codemirror/commands';
import { java } from '@codemirror/lang-java';
import { HighlightStyle, syntaxHighlighting } from '@codemirror/language';
import { EditorState } from '@codemirror/state';
import { tags as t } from '@lezer/highlight';
import { EditorView, basicSetup } from 'codemirror';

const resaltado = HighlightStyle.define([
  { tag: [t.keyword, t.controlKeyword, t.definitionKeyword, t.moduleKeyword, t.operatorKeyword, t.modifier, t.self], class: 'tok-kw' },
  { tag: [t.string, t.character, t.number, t.bool, t.null], class: 'tok-lit' },
  { tag: [t.comment, t.lineComment, t.blockComment], class: 'tok-com' },
  { tag: [t.typeName, t.className, t.standard(t.typeName), t.function(t.variableName), t.function(t.propertyName)], class: 'tok-nom' },
]);

const tema = EditorView.theme({
  '&': { color: 'var(--text-primary)', backgroundColor: 'var(--bg-secondary)', border: '1px solid var(--control-border)', borderRadius: '6px', fontSize: '13px' },
  '&.cm-focused': { outline: '2px solid transparent', borderColor: 'var(--accent)', boxShadow: '0 0 0 1px var(--accent)' },
  '.cm-scroller': { fontFamily: 'var(--font-mono)', lineHeight: '1.6', minHeight: '9em', maxHeight: '55vh' },
  '.cm-content': { caretColor: 'var(--text-primary)' },
  '.cm-cursor': { borderLeftColor: 'var(--text-primary)' },
  '.cm-gutters': { color: 'var(--text-muted)', backgroundColor: 'var(--bg-tertiary)', border: 'none' },
  '.cm-activeLine, .cm-activeLineGutter': { backgroundColor: 'var(--accent-subtle)' },
  '.cm-selectionBackground, &.cm-focused .cm-selectionBackground': { backgroundColor: 'color-mix(in srgb, var(--accent) 30%, transparent)' },
});

/** Cada fichero tiene su estado: texto, cursor e historial de deshacer propios. */
function crearEstado(texto, { soloLectura = false, etiqueta = 'Código', esJava = true, alCambiar } = {}) {
  return EditorState.create({
    doc: texto,
    extensions: [
      basicSetup,
      esJava ? java() : [],
      syntaxHighlighting(resaltado),
      tema,
      EditorState.readOnly.of(soloLectura),
      // Sin `indentWithTab`: Tab sale del editor y no atrapa el foco (WCAG 2.1.2).
      EditorView.contentAttributes.of({ tabindex: '0', 'aria-label': etiqueta, 'aria-multiline': 'true', 'aria-readonly': String(soloLectura) }),
      EditorView.updateListener.of((cambio) => { if (cambio.docChanged) alCambiar?.(); }),
    ],
  });
}

function crearVista(host) {
  const vista = new EditorView({ parent: host });
  return {
    poner: (estado) => vista.setState(estado),
    estado: () => vista.state,
    enfocar: () => vista.focus(),
    destruir: () => vista.destroy(),
    irA(linea, columna) {
      const l = vista.state.doc.line(Math.min(Math.max(linea, 1), vista.state.doc.lines));
      vista.dispatch({ selection: { anchor: Math.min(l.from + columna - 1, l.to) }, scrollIntoView: true });
      vista.focus();
    },
  };
}

globalThis.DBVEditor = { crearEstado, crearVista, deshacer: undo, rehacer: redo };
