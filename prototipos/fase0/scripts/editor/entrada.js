// =============================================================================
// dbv-java-course — Fase 0: editor de Java (CodeMirror 6): un estado por fichero y una sola vista
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// @spec REQ-09

import { redo, undo } from '@codemirror/commands';
import { java } from '@codemirror/lang-java';
import { HighlightStyle, syntaxHighlighting } from '@codemirror/language';
import { EditorState } from '@codemirror/state';
import { tags as t } from '@lezer/highlight';
import { EditorView, basicSetup } from 'codemirror';

const resaltado = HighlightStyle.define([
  { tag: [t.keyword, t.controlKeyword, t.definitionKeyword, t.moduleKeyword, t.modifier, t.self], class: 'tok-kw' },
  { tag: [t.string, t.character, t.number, t.bool, t.null], class: 'tok-lit' },
  { tag: [t.lineComment, t.blockComment], class: 'tok-com' },
  { tag: [t.typeName, t.className, t.standard(t.typeName)], class: 'tok-tipo' },
]);

/** Cada fichero tiene su estado: texto, cursor e historial de deshacer propios. */
function crearEstado(texto, { soloLectura = false, etiqueta = 'Código', alCambiar } = {}) {
  return EditorState.create({
    doc: texto,
    extensions: [
      basicSetup,
      java(),
      syntaxHighlighting(resaltado),
      EditorState.readOnly.of(soloLectura),
      // Sin `indentWithTab`: Tab sale del editor y no atrapa el foco (WCAG 2.1.2).
      EditorView.contentAttributes.of({ tabindex: '0', 'aria-label': etiqueta, 'aria-readonly': String(soloLectura) }),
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
    irA(linea, columna) {
      const l = vista.state.doc.line(Math.min(Math.max(linea, 1), vista.state.doc.lines));
      vista.dispatch({ selection: { anchor: Math.min(l.from + columna - 1, l.to) }, scrollIntoView: true });
      vista.focus();
    },
  };
}

globalThis.DBVEditor = { crearEstado, crearVista, deshacer: undo, rehacer: redo };
