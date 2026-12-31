// =============================================================================
// dbv-java-course — Bloques semánticos del curso (Typst)
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
//
// El contenido del curso se escribe con estas funciones. Cada elemento interactivo (reto, ejercicio)
// corta la página y deja un `metadata` etiquetado: `scripts/curso/construir.mjs` convierte cada
// página en un bloque de teoría (SVG) y cada `metadata` en un componente de la app.
//
// Entradas (`--input`): tema = claro | oscuro, escala = normal | ampliada.
//
// @spec REQ-01, REQ-02, REQ-03, REQ-04, REQ-05, REQ-06, REQ-07

#let _tema = sys.inputs.at("tema", default: "claro")
#let _escala = sys.inputs.at("escala", default: "normal")

// Una sola fuente de verdad de las medidas: la ampliada es la de «texto grande» (16 pt, ancho estrecho)
// para poder agrandar sin desplazamiento horizontal.
#let _medidas = if _escala == "ampliada" { (tam: 16pt, ancho: 90mm) } else { (tam: 11pt, ancho: 160mm) }
// `construir.mjs` compila una vez más a HTML para sacar la alternativa textual (lectores de pantalla): ahí no se
// aplica el estilo visual, solo importa la estructura (títulos, párrafos, listas).
#let _esHtml = sys.inputs.at("salida", default: "") == "html"

/// Idioma del capítulo: lo fija `construir.mjs` con `--input idioma=<código>`. Los rótulos que pone este
/// fichero (no los del capítulo) salen en ese idioma; un idioma sin rótulos propios usa los del español.
#let _idioma = sys.inputs.at("idioma", default: "es")
#let _rotulos = (
  es: (capitulo: "Capítulo", adaptado: "Adaptado de", nota: "Nota del profe", columnas: ("Variables (pila)", "Objetos (montón)"), vacios: ("(ninguna)", "(ninguno)")),
)
#let _r = _rotulos.at(_idioma, default: _rotulos.es)
#let _colores = if _tema == "oscuro" {
  (fondo: rgb("#0d1117"), texto: rgb("#e6edf3"), acento: rgb("#58a6ff"), nota: rgb("#d29922"),
   marca: rgb("#f0875b"), marca-oscura: rgb("#f4a98a"), gris: rgb("#9aa7b4"), borde: rgb("#30363d"), codigo: rgb("#161b22"), enlace: rgb("#79b8ff"))
} else {
  (fondo: white, texto: rgb("#1f2328"), acento: rgb("#0969da"), nota: rgb("#9a6700"),
   marca: rgb("#c84122"), marca-oscura: rgb("#8f2913"), gris: rgb("#52606d"), borde: rgb("#d9e2ec"), codigo: rgb("#f6f8fa"), enlace: rgb("#1d5fa7"))
}

// Familias: solo las que lleva Typst por dentro más Inter (OFL, `curso/comun/fuentes/`), para que el resultado sea
// idéntico en cualquier equipo. Se compila con `--ignore-system-fonts`. Cuerpo en serif; títulos, rótulos y
// cabeceras en Inter; el título del capítulo, además, con el espaciado apretado de la portada.
#let _serif = ("Libertinus Serif",)
#let _sans = ("Inter",)
#let _titulo = ("Inter",)
#let _mono = ("DejaVu Sans Mono",)

/// Número del capítulo en curso (lo fija `capitulo`) y contador de sus secciones: «1.1», «1.2»…
#let _numero = state("capitulo-numero", none)
#let _seccion = counter("capitulo-seccion")

/// Ajustes comunes: página de altura automática (un SVG por bloque) y sin fondo propio (se ve el del tema de la app: blanco, negro, sepia…), tema, tipografía y tamaño.
#let base(doc) = {
  set page(width: _medidas.ancho, height: auto, margin: (x: 4mm, y: 3mm), fill: none)
  set text(size: _medidas.tam, fill: _colores.texto, lang: _idioma, font: _serif)
  if _esHtml {
    show raw.where(block: true): it => block(fill: rgb("#8883"), inset: 6pt, radius: 4pt, width: 100%, it)
    doc
  } else {
    set raw(theme: "/comun/codigo-" + _tema + ".tmTheme")
    set par(justify: _escala == "normal", leading: 0.66em, spacing: 1em)
    set text(hyphenate: _escala == "normal")
    set list(indent: 0.9em, body-indent: 0.5em, marker: text(fill: _colores.marca)[•])
    set enum(indent: 0.9em, body-indent: 0.5em)

    // Título del capítulo: filete de color debajo, como en el libro compilado.
    show heading.where(level: 1): it => block(width: 100%, breakable: false, below: 0.9em)[
      #set text(font: _titulo, size: 1.75em, weight: "bold", fill: _colores.texto, tracking: -0.03em, hyphenate: false)
      #set par(justify: false, leading: 0.4em)
      #it.body
      #v(0.35em, weak: true)
      #line(length: 100%, stroke: 1.6pt + _colores.marca)
    ]
    show heading.where(level: 2): it => {
      _seccion.step()
      block(above: 1.5em, below: 0.6em, breakable: false, sticky: true)[
        #set text(font: _sans, size: 1.22em, weight: "bold", fill: _colores.texto, hyphenate: false)
        #set par(justify: false)
        #context {
          let n = _numero.get()
          if n != none { text(fill: _colores.marca)[#(str(n) + "." + str(_seccion.get().first()))#h(0.45em)] }
        }#it.body
        #v(0.55em)
      ]
    }
    show heading.where(level: 3): it => block(above: 1.1em, below: 0.4em, breakable: false, sticky: true)[
      #set text(font: _sans, size: 1.02em, weight: "semibold", fill: _colores.marca-oscura)
      #set par(justify: false)
      #it.body
      #v(0.3em)
    ]

    show raw.where(block: false): it => box(
      fill: _colores.codigo, stroke: 0.4pt + _colores.borde,
      inset: (x: 3pt, y: 0pt), outset: (y: 2.4pt), radius: 3pt,
      text(font: _mono, size: 0.82em, fill: _colores.marca-oscura, it),
    )
    show raw.where(block: true): it => block(
      width: 100%, above: 0.9em, below: 1em,
      fill: _colores.codigo,
      stroke: (left: 3pt + _colores.marca, rest: 0.5pt + _colores.borde),
      inset: (x: 10pt, y: 7pt), radius: (right: 5pt, left: 0pt),
    )[
      #if it.lang != none {
        align(right, box(
          fill: _colores.borde, inset: (x: 4pt, y: 1.5pt), radius: 2pt,
          text(font: _sans, size: 0.55em, weight: "bold", fill: _colores.gris, tracking: 0.05em)[#upper(it.lang)],
        ))
        v(-0.9em)
      }
      #set text(font: _mono, size: 0.8em, fill: _colores.texto)
      #set par(leading: 0.55em, justify: false)
      #it
    ]
    show link: it => text(fill: _colores.enlace, underline(stroke: 0.4pt + _colores.enlace, offset: 2pt, it))
    set table(
      stroke: (x, y) => (
        top: if y == 0 { 1.2pt + _colores.marca } else { none },
        bottom: if y == 0 { 1.2pt + _colores.marca } else { 0.4pt + _colores.borde },
      ),
      inset: (x: 6pt, y: 4.5pt),
    )
    show table.cell: set par(justify: false)
    show table.cell.where(y: 0): set text(font: _sans, weight: "semibold", size: 0.85em)
    doc
  }
}

/// Marca para la alternativa textual: solo existe en la exportación a HTML.
#let _marca(id) = context if target() == "html" { html.elem("hr", attrs: (data-bloque: id)) }

/// Un cuerpo mínimo: si un reto o ejercicio es lo último del capítulo, su página existe (sin él, Typst no crearía
/// la página de después y la posición del `metadata` sería la de la teoría anterior).
#let _ancla = block(height: 0.1pt, width: 100%)

/// Datos del capítulo (identificador estable). Con `numero` se pone el rótulo «CAPÍTULO N» y las secciones se numeran
/// «N.1», «N.2»… `bloque` es la parte del curso en la que sale en el índice.
/// `ensena` y `necesita` son palabras clave del vocabulario de `scripts/curso/conceptos.mjs`: `npm run revisar` comprueba
/// que nada se usa antes de explicarse. `adelanta` lista lo que sale antes de tiempo con un aviso en el texto. @spec REQ-02
#let capitulo(id, titulo, numero: none, bloque: none, ensena: (), necesita: (), adelanta: (), etiqueta: auto) = {
  let etiqueta = if etiqueta == auto { _r.capitulo } else { etiqueta }
  [#metadata((clase: "capitulo", id: id, titulo: titulo, numero: numero, parte: bloque, ensena: ensena, necesita: necesita, adelanta: adelanta)) <bloque>]
  _numero.update(numero)
  _seccion.update(0)
  if not _esHtml and numero != none {
    block(above: 0.4em, below: 0.5em, text(font: _sans, size: 0.78em, weight: "bold", fill: _colores.marca, tracking: 0.12em)[#upper(etiqueta) #numero])
  }
  heading(level: 1, titulo)
}

/// Reto. Según `tipo`:
/// - predecir: `codigo` y `respuesta: (compila: true|false)` o `(imprime: "texto")`.
/// - senalar: `codigo` (no compila) y `respuesta: (linea: N)`, la línea que rechaza el compilador.
/// - arreglar: sus ficheros van en `ejercicios/<id>/{inicial,solucion,pruebas}/`, como un ejercicio.
/// - explicar: solo el enunciado.
/// - modelar y repartir: `opciones` son las casillas y `piezas` lo que se clasifica:
///   `(texto: "la edad", acepta: ("atributo",), porque: (atributo: "…", clase: "…"))`, con una consecuencia por opción.
/// - romper: el alumno escribe la prueba que delata al código de la IA: `ejercicios/<id>/{ia,solucion,inicial,prueba}/`,
///   donde `inicial` y `prueba` son la `MiPrueba.java` de partida y la de referencia.
/// - fias: «¿Te fías de la IA?»: `ejercicios/<id>/{ia,solucion,facil,pruebas}/`; `lineas: (desde, hasta)` son las del
///   fallo en el código de la IA y `arreglos`, las opciones `(texto: "…", bien: true, porque: "…")` que las sustituyen.
///   Si el código de la IA es correcto, sin `lineas` ni `arreglos`.
/// `explicacion` se enseña después de responder; `pistas` van de la más sutil a la más clara.
#let reto(id, tipo, enunciado, codigo: none, respuesta: none, explicacion: none, pistas: (), opciones: (), piezas: (), lineas: none, arreglos: ()) = {
  _marca(id)
  pagebreak(weak: true)
  _ancla
  [#metadata((
    clase: "reto", id: id, tipo: tipo, enunciado: enunciado,
    codigo: if codigo == none { none } else { codigo.text },
    respuesta: respuesta, explicacion: explicacion, pistas: pistas,
    opciones: opciones, piezas: piezas, lineas: lineas, arreglos: arreglos,
  )) <bloque>]
}

/// Ejercicio con pruebas: el código vive en `ejercicios/<id>/{inicial,solucion,pruebas}/*.java` junto al capítulo.
/// `disena` pide antes el diseño (clases y responsabilidades): se escribe en la tarjeta y se ve junto al editor. @spec REQ-06
#let ejercicio(id, titulo, enunciado: "", pistas: (), disena: none) = {
  _marca(id)
  pagebreak(weak: true)
  _ancla
  [#metadata((clase: "ejercicio", id: id, titulo: titulo, enunciado: enunciado, pistas: pistas, disena: disena)) <bloque>]
}

/// Bloque de código de la teoría: se ve igual que un `raw`, pero además deja su texto en el manifiesto para poder
/// copiarlo y, si `ejecutable`, abrirlo en el editor. Con varios ficheros, una línea `// Paciente.java` empieza cada uno.
/// `salida` es lo que imprime: se dibuja debajo y `npm run verificar` lo comprueba. `falla: true` si el programa se para
/// con una excepción a propósito; `entrada` es lo que se escribe en el teclado al comprobarlo.
#let codigo(id, bloque, ejecutable: false, salida: none, falla: false, entrada: none) = {
  bloque
  if salida != none {
    if _esHtml { [Salida:] + raw(salida, block: true) } else {
      block(width: 100%, above: -0.4em, below: 1.1em, inset: (x: 10pt, y: 6pt), radius: 5pt, stroke: 0.5pt + _colores.borde)[
        #text(font: _sans, size: 0.6em, weight: "bold", fill: _colores.gris, tracking: 0.08em)[SALIDA]
        #v(-0.5em)
        #set text(font: _mono, size: 0.8em, fill: _colores.texto)
        #set par(leading: 0.55em, justify: false)
        #salida.split("\n").map(l => if l == "" { " " } else { l }).join(linebreak())
      ]
    }
  }
  [#metadata((clase: "codigo", id: id, ejecutable: ejecutable, codigo: bloque.text, salida: salida, falla: falla, entrada: entrada)) <bloque>]
  // La teoría se corta aquí para que la app ponga los botones justo debajo del código, y no al final del tramo.
  _marca(id)
  pagebreak(weak: true)
  _ancla
}

/// Término del glosario (REQ-20): `definicion` es una cadena en marcado Typst. Se ve como una entrada («nombre: definición») y deja sus datos en el manifiesto.
/// `capitulo` es el identificador del capítulo donde se explica (el glosario enlaza a él); `alias` son otras formas
/// de buscarlo (por ejemplo, el nombre en el otro idioma).
#let termino(id, nombre, definicion, capitulo: none, alias: ()) = {
  block(width: 100%, above: 0.7em, below: 0.3em, breakable: false)[*#nombre*: #eval(definicion, mode: "markup")]
  [#metadata((clase: "termino", id: id, nombre: nombre, definicion: definicion, capitulo: capitulo, alias: alias)) <bloque>]
}

/// Colores de las direcciones de los diagramas: la misma dirección, siempre el mismo color.
#let _tintes = if _tema == "oscuro" {
  (rgb("#58a6ff"), rgb("#f0875b"), rgb("#56d364"), rgb("#d2a8ff"), rgb("#e3b341"), rgb("#ff9bce"))
} else {
  (rgb("#0969da"), rgb("#b93a1c"), rgb("#1a7f37"), rgb("#8250df"), rgb("#8a5d00"), rgb("#bf3989"))
}
/// `@1` → su color. Las direcciones son ilustrativas: `@1`, `@2`… en orden de creación.
// «@3» es un objeto; cualquier otro rótulo (por ejemplo «clase») usa el primer tinte.
#let _tinte(dir) = {
  let n = dir.trim("@")
  if n.match(regex("^\\d+$")) == none { _tintes.at(0) } else { _tintes.at(calc.rem(int(n) - 1, _tintes.len())) }
}
#let _esDir(v) = type(v) == str and v.match(regex("^@\d+$")) != none
#let _valor(v) = if _esDir(v) {
  box(fill: _tinte(v).transparentize(82%), stroke: 0.7pt + _tinte(v), radius: 8pt, inset: (x: 5pt), outset: (y: 2.5pt), text(font: _mono, size: 0.8em, weight: "bold", fill: _tinte(v))[→ #v])
} else { text(font: _mono, size: 0.8em)[#v] }

#let _apila(zonas) = std.stack(spacing: 8pt, ..zonas)

/// Diagrama de memoria de un instante. A la izquierda, las variables: `(nombre, valor)` o `(nombre, valor, marca)`; un
/// valor `"@1"` es una referencia. A la derecha, los objetos: `(dir: "@1", clase: "Paciente", campos: (("nombre",
/// "\"Ana\""),), marca: "nuevo")`, o un par como los de la izquierda. La marca se escribe además de colorearse.
/// Una variable `(titulo: "main")` rotula el método al que pertenecen las que la siguen.
#let diagrama-memoria(stack: (), heap: (), columnas: auto, vacios: auto) = {
  let columnas = if columnas == auto { _r.columnas } else { columnas }
  let vacios = if vacios == auto { _r.vacios } else { vacios }
  let marcada(m, color) = text(font: _sans, size: 0.68em, weight: "bold", fill: color)[ #upper(m)]
  let fila(item, color) = grid(
    columns: (auto, 1fr), gutter: 6pt, align: horizon,
    text(font: _mono, size: 0.8em, weight: "bold", fill: color)[#item.at(0)],
    align(right)[#_valor(item.at(1))#if item.len() > 2 { marcada(item.at(2), color) }],
  )
  let celda(item, color) = if type(item) == dictionary and "titulo" in item {
    block(above: 6pt, below: 4pt, text(font: _sans, size: 0.72em, weight: "bold", fill: _colores.gris)[#item.titulo])
  } else if type(item) == dictionary {
    let c = _tinte(item.dir)
    let viva = item.at("marca", default: none) != "sin referencias"
    block(width: 100%, stroke: (paint: c, thickness: 1.1pt, dash: if viva { "solid" } else { "dashed" }), radius: 5pt, below: 7pt, clip: true)[
      #block(width: 100%, fill: c.transparentize(82%), inset: (x: 7pt, y: 4pt), below: 0pt, grid(columns: (1fr, auto),
        text(font: _sans, size: 0.8em, weight: "bold")[#item.clase#if "marca" in item { marcada(item.marca, c) }],
        text(font: _mono, size: 0.8em, weight: "bold", fill: c)[#item.dir]))
      #let campos = item.at("campos", default: ())
      #block(width: 100%, inset: (x: 7pt, y: 5pt), above: 0pt, std.stack(spacing: 7pt, ..campos.map(k => fila(k, _colores.texto))))
    ]
  } else {
    block(width: 100%, stroke: 0.6pt + color, radius: 3pt, inset: (x: 7pt, y: 5pt), below: 4pt, fila(item, color))
  }
  let columna(titulo, color, items, vacio) = block(
    width: 100%, stroke: 0.8pt + color, radius: 4pt, inset: 8pt,
    [#text(font: _sans, weight: "bold", fill: color, size: 0.8em)[#titulo]
     #v(0.3em)
     #if items.len() == 0 { text(style: "italic", size: 0.85em)[#vacio] } else { for it in items { celda(it, color) } }],
  )
  let zonas = (columna(columnas.at(0), _colores.acento, stack, vacios.at(0)), columna(columnas.at(1), _colores.nota, heap, vacios.at(1)))
  block(breakable: false, if _escala == "ampliada" { _apila(zonas) } else { grid(columns: (5fr, 6fr), gutter: 8pt, align: top, ..zonas) })
}

/// Diagrama paso a paso: cada paso es un SVG; la app los recorre con «Anterior» y «Siguiente».
/// `pasos` es una lista de `(leyenda: "…", stack: (…), heap: (…))`. La `leyenda` es el texto que leen los lectores
/// de pantalla, así que debe describir lo que se ve (qué hay en cada zona y qué cambió).
#let diagrama(id, titulo, pasos, columnas: auto, vacios: auto) = {
  for (i, p) in pasos.enumerate() {
    _marca(id + "-" + str(i + 1))
    pagebreak(weak: true)
    diagrama-memoria(stack: p.at("stack", default: ()), heap: p.at("heap", default: ()), columnas: columnas, vacios: vacios)
    [#metadata((clase: "paso", id: id, titulo: titulo, n: i + 1, total: pasos.len(), leyenda: p.leyenda)) <bloque>]
  }
  _marca(id + "-fin")
  pagebreak(weak: true)
  _ancla
}

/// Ficha de una clase para la teoría: qué sabe (atributos) y qué hace (métodos). Varias, en fila, con `clases`.
#let ficha(nombre, sabe: (), hace: (), etiqueta: "clase") = (nombre: nombre, sabe: sabe, hace: hace, etiqueta: etiqueta)
#let _pinta-ficha(f) = block(width: 100%, stroke: 1pt + _colores.acento, radius: 5pt, clip: true, breakable: false)[
  #block(width: 100%, fill: _colores.acento.transparentize(85%), inset: (x: 8pt, y: 5pt), below: 0pt)[
    #text(font: _sans, size: 0.62em, fill: _colores.gris)[#f.etiqueta] \ #text(font: _mono, size: 0.88em, weight: "bold")[#f.nombre]]
  #for (rotulo, cosas) in (("Sabe", f.sabe), ("Hace", f.hace)) {
    if cosas.len() > 0 {
      block(width: 100%, inset: (x: 8pt, y: 5pt), above: 0pt, below: 0pt, stroke: (top: 0.5pt + _colores.borde))[
        #text(font: _sans, size: 0.62em, weight: "bold", fill: _colores.marca)[#rotulo] \ #text(font: _mono, size: 0.74em)[#cosas.join(linebreak())]]
    }
  }
]
/// `#clases((ficha("Paciente", sabe: ("nombre",)), ficha("Medida")), flechas: ("tiene",))`: una flecha entre cada par.
#let clases(fichas, flechas: ()) = if _esHtml {
  list(..fichas.enumerate().map(((i, f)) => [#f.etiqueta #raw(f.nombre)#if f.sabe.len() > 0 [, sabe: #f.sabe.join(", ")]#if f.hace.len() > 0 [, hace: #f.hace.join(", ")]#if i < flechas.len() [; #flechas.at(i) → #raw(fichas.at(i + 1).nombre)]]))
} else {
  let flecha(t, v) = align(center + horizon, text(font: _sans, size: 0.7em, weight: "bold", fill: _colores.marca)[#t \ #text(size: 1.7em)[#v]])
  let trozos = fichas.enumerate().map(((i, f)) => (_pinta-ficha(f),) + if i < flechas.len() { (flecha(flechas.at(i), if _escala == "ampliada" { sym.arrow.b } else { sym.arrow.r }),) } else { () }).flatten()
  block(width: 100%, above: 1em, below: 1.1em, breakable: false,
    if _escala == "ampliada" { _apila(trozos) }
    else if flechas.len() > 0 { grid(columns: trozos.enumerate().map(((i, _)) => if calc.odd(i) { auto } else { 1fr }), gutter: 7pt, align: horizon, ..trozos) }
    else { grid(columns: fichas.map(_ => 1fr), gutter: 9pt, align: top, ..trozos) })
}

/// Recuadros de la teoría. `ojo`: un error habitual. `idea`: lo que hay que llevarse. `resumen`: el final del capítulo.
#let _recuadro(rotulo, color, cuerpo) = if _esHtml { [*#rotulo:* #cuerpo] } else {
  block(width: 100%, inset: (x: 10pt, y: 8pt), radius: 5pt, above: 1em, below: 1em, fill: color.transparentize(90%), stroke: (left: 3pt + color))[
    #set par(justify: false) // en un recuadro estrecho, un código largo abriría huecos entre las palabras
    #text(font: _sans, size: 0.74em, weight: "bold", fill: color, tracking: 0.05em)[#upper(rotulo)] \ #cuerpo]
}
#let ojo(cuerpo) = _recuadro("Ojo", _colores.marca, cuerpo)
#let idea(cuerpo) = _recuadro("La idea", _colores.acento, cuerpo)
#let resumen(cuerpo) = _recuadro("Para llevarte", _colores.acento, cuerpo)

/// Qué se le puede pedir a la IA con lo que ya se sabe, y qué no todavía. @spec REQ-17
#let pide-ia(si, no) = _recuadro("Con lo que sabes, a la IA", _colores.nota)[
  *Pídele:* #si \ *Todavía no:* #no
]

/// Personajes de los diálogos: el nombre que se lee y los gestos que tienen cara (`curso/comun/personajes/`,
/// generadas con `npm run personajes:fotos`).
#let _personajes = (
  rust: (nombre: (es: "Profesor Rust"), lado: left),
  baby: (nombre: (es: "Baby Rust"), lado: right),
)
#let _gestos = ("normal", "contento", "duda", "serio", "susto")
#let _nombre(quien) = _personajes.at(quien).nombre.at(_idioma, default: _personajes.at(quien).nombre.es)
#let _cara(quien, gesto, alto) = box(
  width: alto, height: alto, clip: true, radius: 50%, fill: _colores.codigo, stroke: 0.6pt + _colores.borde,
  image("/comun/personajes/" + quien + "-" + gesto + ".webp", width: 100%, height: 100%, fit: "cover", alt: ""),
)

/// Nota del profe: se queda dentro de la teoría, con borde, rótulo y la cara del Profesor Rust.
#let nota-profe(cuerpo) = if _esHtml {
  par[*#_r.nota:* #cuerpo]
} else {
  block(width: 100%, inset: (left: 8pt, y: 4pt), stroke: (left: 2pt + _colores.nota), grid(
    columns: (auto, 1fr), gutter: 8pt, align: (top, top),
    _cara("rust", "normal", 2.3em),
    [#text(font: _sans, size: 0.8em, weight: "bold", fill: _colores.nota, tracking: 0.06em)[#upper[#_r.nota]] \ #cuerpo],
  ))
}

/// Diálogo entre el Profesor Rust y Baby Rust. Cada turno es `("baby", [texto])` o `("rust", "duda", [texto])`,
/// con un gesto de `_gestos`. Se dibuja como una viñeta (el Profesor Rust a la izquierda, Baby Rust a la derecha) y en
/// la alternativa textual queda «Nombre: texto», sin imágenes: se entiende sin verlas.
///
/// Al escribir uno: (1) se entiende solo, sin el texto de alrededor: el primer turno dice el problema; (2) Baby Rust es pícaro: chulea, pica al alumno y a su padre («papá»), y si le pillan lo
/// reconoce a regañadientes; (3) el Profesor Rust es justo, de humor seco (óxido, tuercas, café) y llama «hijo» a
/// Baby, nunca humilla; (4) lo técnico, comprobado.
#let dialogo(..turnos) = {
  let turnos = turnos.pos().map(t => {
    assert(type(t) == array and t.len() in (2, 3), message: "#dialogo: cada turno es (\"rust\" o \"baby\", [texto]) o (quién, gesto, [texto])")
    let quien = t.at(0)
    assert(quien in _personajes, message: "#dialogo: «" + str(quien) + "» no es un personaje (rust o baby)")
    let gesto = if t.len() == 3 { t.at(1) } else { "normal" }
    assert(gesto in _gestos, message: "#dialogo: el gesto «" + str(gesto) + "» no existe; hay " + _gestos.join(", "))
    (quien: quien, gesto: gesto, cuerpo: t.last())
  })
  [#metadata((clase: "dialogo", turnos: turnos.len())) <bloque>]
  if _esHtml {
    for t in turnos { par[*#_nombre(t.quien):* #t.cuerpo] }
  } else {
    block(width: 100%, above: 1em, below: 1.1em, {
      for t in turnos {
        let izquierda = _personajes.at(t.quien).lado == left
        let color = if t.quien == "rust" { _colores.marca } else { _colores.nota }
        let bocadillo = block(
          width: 100%, inset: (x: 9pt, y: 6pt), radius: 7pt, fill: _colores.codigo, stroke: 0.6pt + color,
          [#text(font: _sans, size: 0.78em, weight: "bold", fill: color)[#_nombre(t.quien)] \ #t.cuerpo],
        )
        let cara = _cara(t.quien, t.gesto, 2.6em)
        block(breakable: false, below: 0.55em, grid(
          columns: if izquierda { (auto, 1fr, 2.2em) } else { (2.2em, 1fr, auto) }, gutter: 7pt, align: horizon,
          ..if izquierda { (cara, bocadillo, []) } else { ([], bocadillo, cara) },
        ))
      }
    })
  }
}
