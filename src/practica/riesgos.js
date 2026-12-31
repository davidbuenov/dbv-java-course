// =============================================================================
// dbv-java-course — Riesgos del código que propone la IA
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// Antes de ejecutar por primera vez un código que llegó de la IA (herramientas MCP, REQ-23) la app avisa si toca
// archivos, la red, otros procesos, el entorno o las tripas de Java (reflexión, código nativo). Es un AVISO para que el alumno lo lea, no un aislamiento:
// el código se ejecuta con los permisos del usuario (RNF-05) y un detector de texto se esquiva con nombres
// compuestos. Por eso la decisión final es siempre del alumno y nunca hay ejecución automática.
//
// IIFE y script clásico (NATIVE_DESKTOP_APPS.md §3). Expone `window.DBVRiesgos`.
//
// @spec REQ-23, RNF-05

(function () {
  'use strict';

  /** Cada riesgo: clave (para el texto de la interfaz) y lo que lo delata. */
  const REGLAS = [
    { clave: 'archivos', patron: /\b(?:File|Files|Path|Paths|FileWriter|FileReader|FileInputStream|FileOutputStream|RandomAccessFile|PrintWriter|FileChannel)\b|\bimport\s+java\.nio\.file\b/ },
    { clave: 'red', patron: /\b(?:Socket|ServerSocket|DatagramSocket|HttpClient|HttpURLConnection|URL|URI|InetAddress)\b|\bimport\s+java\.net\b/ },
    { clave: 'procesos', patron: /\bProcessBuilder\b|\bRuntime\s*\.\s*getRuntime\b|\bProcessHandle\b/ },
    { clave: 'entorno', patron: /\bSystem\s*\.\s*(?:getenv|getProperty|getProperties|setProperty)\b/ },
    { clave: 'internos', patron: /\bjava\.lang\.reflect\b|\bClass\s*\.\s*forName\b|\bsetAccessible\b|\bUnsafe\b|\bSystem\s*\.\s*load(?:Library)?\b|\bClassLoader\b|\bjava\.lang\.foreign\b/ },
  ];

  /** Las claves de riesgo que aparecen en `codigo` (sin repetir, en orden fijo). Ni comentarios ni textos cuentan. */
  function detectar(codigo) {
    const limpio = window.DBVJava.soloCodigo(codigo ?? '');
    return REGLAS.filter((regla) => regla.patron.test(limpio)).map((regla) => regla.clave);
  }

  window.DBVRiesgos = { detectar };
})();
