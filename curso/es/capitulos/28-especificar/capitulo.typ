// =============================================================================
// dbv-java-course — Capítulo 28
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("especificar", "De tu diseño a un encargo claro", numero: 28, bloque: "Bloque 6. Trabajar con IA", ensena: ("especificar",), necesita: ("diseno", "excepciones", "mapas", "pruebas"))

«Hazme una clase para gestionar préstamos». La IA te la hará, claro. Tomará unas veinte decisiones por ti y no te contará ninguna: cuántos días, qué pasa si está prestado, si los códigos distinguen mayúsculas… No te ha entendido mal. *No se lo has dicho.*

Escribir un buen encargo es la parte de programar que no se puede delegar. Y sirve igual si se lo das a una IA, a otra persona o a ti dentro de seis meses.

== Las cinco piezas

#table(
  columns: (auto, 1fr),
  table.header([Pieza], [Qué contesta]),
  [*Qué*], [Las clases y los métodos, con sus parámetros y lo que devuelven. Es tu diseño.],
  [*Reglas*], [Lo que nunca puede ocurrir.],
  [*Bordes*], [Qué pasa con vacío, repetido, inexistente, justo en el límite.],
  [*Ejemplos*], [Entradas y salidas concretas. Quitan más dudas que un párrafo.],
  [*Límites*], [Lo que *no* tiene que hacer, y qué herramientas puede usar.],
)

Compara. Antes:

```text
Hazme un método que calcule la multa por retraso.
```

Después:

```text
Método estático Multas.multa(int dias): céntimos que se pagan.
- Hasta 30 días incluidos: 0.
- A partir de ahí, 20 céntimos por cada día de más.
- Nunca más de 1000 céntimos.
- Si dias es negativo, IllegalArgumentException.
Ejemplos: 30 -> 0, 31 -> 20, 80 -> 1000, 500 -> 1000.
Sin leer ni escribir nada. Java 25, solo este método.
```

El segundo cuesta tres minutos. Fíjate en que, para escribirlo, has tenido que *decidir*: ese era el trabajo.

#reto("especificar-piezas", "modelar", "¿Qué pieza del encargo es cada frase?",
  opciones: ("qué", "regla", "borde", "límite"),
  piezas: (
    (texto: "«`buscar(String codigo)` devuelve un `Material`»", acepta: ("qué",), porque: ("qué": "Nombre, parámetros y resultado.", "regla": "No prohíbe nada: describe.", "borde": "Faltaría decir qué pasa si no está.", "límite": "No dice qué queda fuera.")),
    (texto: "«Una persona no puede tener más de dos materiales»", acepta: ("regla",), porque: ("qué": "No es un método, sino algo que debe cumplirse siempre.", "regla": "Es verdad en todo momento, llames a lo que llames.", "borde": "Se parece. El borde sería «¿y al pedir el tercero?».", "límite": "Es una regla del problema, no del encargo.")),
    (texto: "«Con la lista vacía, devuelve 0»", acepta: ("borde",), porque: ("qué": "Va más allá: habla de un caso concreto y raro.", "regla": "Solo afecta a un caso.", "borde": "El caso que casi nadie menciona y en el que casi todo falla.", "límite": "Sí tiene que hacerlo.")),
    (texto: "«No uses streams y no escribas en pantalla»", acepta: ("límite",), porque: ("qué": "Dice qué no.", "regla": "No es del problema: es de cómo lo quieres.", "borde": "No es un caso de entrada.", "límite": "Marca lo que queda fuera y con qué herramientas.")),
  ),
  explicacion: "Si a tu encargo le falta una de las cuatro, esa es la que decidirá otro por ti.")

== Primero las pruebas

La forma más precisa de contar lo que quieres es una lista de comprobaciones. Y puedes escribirla *antes* de que exista el código:

```java
Comprobar.igual("justo en plazo", 0, Multas.multa(30));
Comprobar.igual("un día tarde", 20, Multas.multa(31));
Comprobar.igual("llega al tope", 1000, Multas.multa(80));
Comprobar.lanza("días negativos", IllegalArgumentException.class, () -> Multas.multa(-1));
```

Tiene tres ventajas. Te obliga a pensar los bordes. La IA la entiende sin ambigüedad. Y cuando llegue el código, *ya sabes cómo juzgarlo*, sin dejarte llevar por lo convincente que parezca.

#ojo[No le pidas a la misma IA el código *y* sus pruebas para darte por contento. Si ha entendido mal el encargo, lo habrá entendido mal dos veces, y todo saldrá en verde.]

#reto("especificar-romper", "romper", "Este es el encargo de `Multas.multa`, el de arriba. Una IA lo ha programado. Escribe las comprobaciones que harías antes de aceptarlo: alguna debe fallar.",
  pistas: ("Convierte cada frase del encargo en una comprobación.", "Los límites se prueban por los dos lados: 30 y 31.", "¿Y el tope? Busca el primer día en que se alcanza."),
  explicacion: "Con 30 días cobraba 20 céntimos: «hasta 30 incluidos» se había quedado en «hasta 29». Es el fallo más frecuente al pasar una frase a código, y solo aparece si pruebas el número exacto del límite.")

== Trozos pequeños

Un encargo de una clase se puede revisar. Uno de doce, no: aceptarás once sin mirar.

+ Diseña tú el conjunto: las tarjetas del capítulo 8.
+ Escribe tú las cabeceras: clases y métodos vacíos, con sus parámetros.
+ Encarga *una pieza* cada vez, con su contexto y sus pruebas.
+ Ejecuta, revisa y solo entonces pasa a la siguiente.

Cuando algo falle, no digas «no funciona». Di qué entrada has dado, qué esperabas y qué ha salido. Si a la tercera sigue mal, el problema suele estar en el encargo o en el diseño, y ahí mandas tú.

#reto("especificar-explicar", "explicar", "Mejora este encargo: «Haz una clase `Cola` para la ventanilla, que no se cuele nadie y que avise si hay mucha gente». Escribe al menos tres decisiones que faltan.",
  pistas: ("¿Cuánta gente es «mucha»?", "¿«Avisar» es escribir, devolver algo o lanzar una excepción?", "¿Y si alguien ya está en la cola? ¿Y si la cola está vacía?"),
  explicacion: "Faltan, entre otras: el número a partir del cual hay «mucha gente» y si ese número cuenta; qué significa «avisar» (por ejemplo, un método `estaLlena()` que devuelva `boolean`, sin escribir en pantalla); qué pasa si alguien se apunta dos veces; qué devuelve `siguiente()` con la cola vacía, y qué datos hay de cada persona. Cada hueco es una decisión que tomará otro.")

#dialogo(
  ("rust", [Tráeme algo de comer.]),
  ("baby", "contento", [¡Marchando!]),
  ("rust", "susto", [¿Qué es esto?]),
  ("baby", [Pienso de gato. Es comida, estaba cerca y no has dicho de quién.]),
  ("rust", "serio", [Cumple el encargo.]),
  ("baby", "contento", [Todas las pruebas en verde, papá.]),
)

== ¿Te fías de la IA?

#reto("especificar-fias", "fias", "Encargo: «`Codigos.normalizar(texto)`: quita los espacios de los lados y lo pasa a mayúsculas. *Si queda vacío, lanza `IllegalArgumentException`*. Ejemplo: \" s-07 \" → \"S-07\"». ¿Te fías de lo que ha hecho?",
  lineas: (3, 3),
  arreglos: (
    (texto: "        if (texto.isBlank()) {", bien: true, porque: "`isBlank` es cierto si está vacío o si solo hay espacios: justo lo que queda vacío al limpiar."),
    (texto: "        if (texto == null) {", porque: "Contempla otro caso y deja sin cubrir los dos que se pedían."),
    (texto: "        if (texto.length() < 2) {", porque: "Rechaza códigos cortos válidos y deja pasar tres espacios."),
  ),
  pistas: ("Lee despacio: «si *queda* vacío».", "¿Qué pasa con un texto de tres espacios?"),
  explicacion: "Comprueba si el texto *llega* vacío, no si *queda* vacío después de limpiarlo. Con tres espacios devuelve un código en blanco. Una palabra del encargo cambia el resultado, y por eso conviene acompañarlo con un ejemplo de ese borde.")

#ejercicio("especificar-pruebas", "Primero las pruebas, luego el código",
  enunciado: "Encargo: «`Contrasenas.valida(texto)` devuelve `true` si tiene *al menos 8* caracteres, *alguna* cifra y *alguna* letra, y *ningún* espacio. Un `null` no es válido: devuelve `false`, sin excepciones».\nEscribe antes en un papel las comprobaciones que harías. Después, programa el método. Las nuestras son nueve: ¿tenías alguna que no esté, o al revés?",
  disena: "Una comprobación por cada palabra en cursiva, y por los dos lados del límite.",
  pistas: ("El `null` se mira lo primero.", "Recorre los caracteres apuntando en `boolean` lo que vas viendo.", "7 y 8 caracteres: las dos."))

#ejercicio("especificar-plazas", "Un encargo completo",
  enunciado: "Clase `Taller` (de actividades).\n- *Qué*: `Taller(int plazas)`, `boolean inscribir(String persona)`, `boolean anular(String persona)`, `int libres()`, `List<String> enEspera()`.\n- *Reglas*: nunca hay más personas inscritas que plazas. Nadie aparece dos veces, ni inscrito ni en espera.\n- *Bordes*: sin plazas libres, `inscribir` apunta en espera y devuelve `false`; si ya estaba, `false` y no cambia nada. Al anular a alguien inscrito, *entra el primero de la espera*. `anular` devuelve si estaba en alguno de los dos sitios. `plazas` menor que 1: `IllegalArgumentException`.\n- *Límites*: no escribe en pantalla. `enEspera()` devuelve una copia.",
  disena: "Antes de empezar, traduce cada borde a una comprobación. Si vas a encargarlo a una IA, hazlo pieza a pieza y con tus pruebas delante.",
  pistas: ("Dos listas: inscritos y espera.", "`lista.remove(persona)` ya dice si estaba.", "Tras quitar a alguien inscrito, si hay espera, `inscritos.add(espera.remove(0))`."))

#pide-ia([«Este es mi encargo. *No lo programes*: dime qué decisiones faltan o se pueden entender de dos maneras».], [Que decida ella las reglas del problema. Lola, no la IA, es quien sabe cuántos días se presta una silla.])

#resumen[
  - Lo que no digas, lo decidirá otro sin avisar.
  - Qué, reglas, bordes, ejemplos y límites.
  - Las pruebas, antes que el código, y tuyas.
  - Piezas pequeñas: una clase, una revisión.
  - Si a la tercera no sale, revisa el encargo.
]
