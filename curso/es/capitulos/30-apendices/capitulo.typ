// =============================================================================
// dbv-java-course — Apéndices
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("apendices", "Apéndices")

Material de consulta, para tener a mano. No hace falta leerlo seguido.

== A. Java y Eclipse en tu ordenador

Para este curso *no necesitas instalar nada*: la app trae su propio Java. Cuando quieras trabajar por tu cuenta:

+ *Eclipse.* Descarga «Eclipse IDE for Java Developers» desde #link("https://www.eclipse.org/downloads/")[eclipse.org/downloads]. Elige la versión de tu sistema y, en Mac, la de Apple Silicon (AArch64). Suele traer un Java propio con el que arrancar.
+ *Java 25.* Si quieres exactamente el del curso, está en #link("https://adoptium.net/")[adoptium.net], gratis. En Eclipse se añade en _Preferences → Java → Installed JREs_.
+ *Tu primer proyecto.* _File → New → Java Project_. Ponle nombre y desmarca la opción de crear `module-info.java`: para programas pequeños solo estorba.
+ *Una clase.* Botón derecho sobre `src` → _New → Class_. Escribe un paquete y un nombre, y marca la casilla de `main` si es la que arranca.
+ *Ejecutar.* El triángulo verde. La salida aparece en la pestaña _Console_, y ahí mismo se escribe lo que pida el teclado.

#table(
  columns: (1fr, auto, auto),
  table.header([En Eclipse], [Windows], [Mac]),
  [Completar lo que escribes], [Ctrl + Espacio], [Ctrl + Espacio],
  [Arreglo rápido de un error], [Ctrl + 1], [⌘ + 1],
  [Ordenar el sangrado], [Ctrl + Mayús + F], [⌘ + Mayús + F],
  [Poner los `import` que faltan], [Ctrl + Mayús + O], [⌘ + Mayús + O],
  [Cambiar un nombre en todas partes], [Alt + Mayús + R], [⌥ + ⌘ + R],
  [Punto de parada para depurar], [doble clic en el margen], [doble clic en el margen],
)

*Llevarte un ejercicio.* Crea un proyecto, copia cada pestaña en una clase con el mismo nombre y ejecuta.

== B. Los errores más frecuentes

La app explica estos mensajes debajo del original. Si te salen en Eclipse o en otro ordenador, aquí los tienes.

=== Al compilar

#table(
  columns: (1fr, 1fr),
  table.header([Mensaje], [Qué suele ser]),
  [`';' expected`], [Falta un punto y coma, a menudo en la línea *anterior*.],
  [`cannot find symbol`], [Un nombre mal escrito (cuentan las mayúsculas), sin declarar o sin su `import`.],
  [`reached end of file while parsing`], [Falta una llave de cierre `}`.],
  [`class, interface, enum, or record expected`], [Sobra una llave: la clase se cerró antes de tiempo.],
  [`incompatible types`], [El valor no es del tipo de la variable.],
  [`possible lossy conversion`], [Quieres meter un `double` en un `int`.],
  [`variable x might not have been initialized`], [Hay un camino en el que llega sin valor.],
  [`missing return statement`], [Hay un camino que no devuelve nada.],
  [`non-static … cannot be referenced from a static context`], [Falta un objeto. Capítulo 11.],
  [`x has private access in …`], [Pídelo con un método. Capítulo 9.],
  [`… is not abstract and does not override …`], [Falta un método del contrato. Capítulo 17.],
  [`method does not override … a supertype`], [El nombre o los parámetros no coinciden. Capítulo 14.],
  [`unreported exception …`], [Hay que capturarla o anunciarla con `throws`. Capítulos 19 y 22.],
)

=== Al ejecutar

#table(
  columns: (1fr, 1fr),
  table.header([Excepción], [Qué suele ser]),
  [`NullPointerException`], [Has usado algo que valía `null`. El mensaje dice qué.],
  [`ArrayIndexOutOfBoundsException`], [Un índice de más. Mira el `<=` del bucle.],
  [`ArithmeticException: / by zero`], [División entera entre cero.],
  [`NumberFormatException`], [Ese texto no es un número. Mira los espacios.],
  [`InputMismatchException`], [`nextInt` ha encontrado letras.],
  [`ClassCastException`], [Una conversión sin `instanceof` antes.],
  [`ConcurrentModificationException`], [Has borrado mientras recorrías. `removeIf`.],
  [`UnsupportedOperationException`], [Era una lista de `List.of`, que no se toca.],
  [`StackOverflowError`], [Un método se llama a sí mismo sin parar.],
  [`NoSuchFileException`], [Otro nombre u otra carpeta.],
)

== C. Qué uso para…

#table(
  columns: (1fr, auto),
  table.header([Necesito…], [Uso]),
  [un número entero], [`int` (o `long` si es enorme)],
  [un número con decimales], [`double`; para dinero, céntimos en `int`],
  [una lista cerrada de valores], [`enum`],
  [datos juntos que no cambian], [`record`],
  [algo que cambia y tiene reglas], [`class`],
  [una capacidad común a cosas distintas], [`interface`],
  [guardar en orden], [`ArrayList`],
  [no repetir], [`HashSet`],
  [buscar por clave], [`HashMap`],
  [lo mismo, pero ordenado], [`TreeSet`, `TreeMap`],
  [atender por turno], [`ArrayDeque`],
  [construir un texto en un bucle], [`StringBuilder`],
  [decir «esto no se puede»], [`throw new IllegalArgumentException(…)`],
)

== D. Palabras de Java

`abstract`, `boolean`, `break`, `byte`, `case`, `catch`, `char`, `class`, `continue`, `default`, `do`, `double`, `else`, `enum`, `extends`, `final`, `finally`, `float`, `for`, `if`, `implements`, `import`, `instanceof`, `int`, `interface`, `long`, `new`, `package`, `private`, `protected`, `public`, `return`, `short`, `static`, `super`, `switch`, `this`, `throw`, `throws`, `try`, `void` y `while` están reservadas: no puedes llamar así a una variable. Tampoco `true`, `false` ni `null`. Hay algunas más que no usarás en este curso, como `synchronized` o `volatile`.

`record`, `var` y `yield` son especiales solo en su sitio.

== E. Cómo se escribe

#table(
  columns: (1fr, 1fr),
  table.header([Cosa], [Así]),
  [Clases, interfaces, `enum` y `record`], [`SillaElectrica`],
  [Métodos y variables], [`diasDeRetraso`],
  [Constantes y valores de un `enum`], [`DIAS_MAXIMO`],
  [Paquetes], [`almacen.materiales`],
)

A Java le da igual. A quien lea tu código, no.

== F. Para seguir

- La documentación oficial de Java 25: #link("https://docs.oracle.com/en/java/javase/25/docs/api/")[docs.oracle.com]. Busca `ArrayList` y lee la lista de métodos: ya la entiendes.
- Los tutoriales de #link("https://dev.java/learn/")[dev.java/learn], en inglés.
- Lo siguiente que te conviene aprender: pruebas con JUnit, control de versiones con Git y, después, bases de datos.
