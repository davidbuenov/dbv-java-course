// =============================================================================
// dbv-java-course — Capítulo 07
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("modelo", "Del problema al modelo: qué merece ser una clase", numero: 7, bloque: "Bloque 2. Pensar en objetos", ensena: ("diseno",), necesita: ("metodos", "arrays"))

En este capítulo casi no hay Java. Es a propósito.

Hasta ahora los programas eran una lista de *acciones*: lee esto, calcula aquello, escribe el resultado. Funciona mientras son pequeños. Cuando crecen, la pregunta «¿qué hago ahora?» se queda corta y hace falta otra: *¿qué cosas existen en este problema?*

#idea[Programar con objetos es decidir *qué existe* y *de qué se encarga* cada cosa. El código viene después.]

== El almacén de Lola

Nos va a acompañar todo el curso. Lola coordina una asociación de barrio que *presta* muletas, sillas de ruedas y andadores a quien los necesita durante una temporada. Lo apunta todo en una libreta y ya no da abasto. Nos cuenta:

#block(inset: (left: 12pt))[_«Cada cosa que prestamos tiene un código pegado y sé cuánto pesa. Cuando viene alguien, apunto su nombre, su teléfono y el día. Si no la devuelven en un mes, llamo. Hay material roto que no se puede prestar. Lo que peor llevo es saber qué hay libre.»_]

Antes de escribir una línea, busca las *cosas* de esa historia. Hay una silla concreta, con el código S-07. Hay una persona, Omar. Hay un préstamo: Omar se llevó la S-07 el 3 de marzo.

== Objetos: estado, comportamiento e identidad

Cada una de esas cosas es un *objeto*, y de un objeto se pueden decir tres cosas:

- *Estado*: lo que se sabe de él ahora mismo. La silla S-07 pesa 14.5 kg y está prestada.
- *Comportamiento*: lo que se le puede pedir. Que diga si está libre, que quede prestada, que se devuelva.
- *Identidad*: es ese y no otro. En el almacén hay dos sillas iguales, del mismo modelo y el mismo peso. Siguen siendo *dos*: si se rompe una, la otra funciona.

== Clases: el molde

Todas las sillas del almacén tienen código, peso y se pueden prestar. Lo que tienen en común se describe *una vez*, en una *clase*:

#clases((ficha("Material", sabe: ("código", "peso", "si está prestado"), hace: ("decir si está libre", "prestarse", "devolverse")), ficha("Persona", sabe: ("nombre", "teléfono"))))

La clase es el plano; el objeto, la casa construida. Con un plano se hacen muchas casas, y nadie vive en el plano. `Material` es la clase. «La silla S-07» es un objeto de esa clase.

#ojo[Es fácil decir «la clase Omar». No: la clase es `Persona` y Omar es *un objeto* de esa clase. Si puedes señalarlo con el dedo, es un objeto.]

#reto("modelo-clase-objeto", "modelar", "¿Clase u objeto?",
  opciones: ("clase", "objeto"),
  piezas: (
    (texto: "Libro", acepta: ("clase",), porque: (clase: "Es la idea general: describe lo que tienen todos los libros.", objeto: "¿Cuál? Si no puedes decir cuál, no es un objeto.")),
    (texto: "El ejemplar del Quijote que me prestaste ayer", acepta: ("objeto",), porque: (clase: "Es uno concreto: hay otros ejemplares del Quijote y no son ese.", objeto: "Concreto, con su historia y sus manchas de café.")),
    (texto: "La silla S-07", acepta: ("objeto",), porque: (clase: "El código identifica una silla concreta.", objeto: "Una de las sillas, y solo esa.")),
    (texto: "Partido de fútbol", acepta: ("clase",), porque: (clase: "Cualquier partido: con su fecha, sus equipos y su resultado.", objeto: "Así dicho, vale para todos. «La final del domingo» sí sería un objeto.")),
  ),
  explicacion: "Prueba a poner «un» y «ese». «Un libro» suena a clase; «ese libro», a objeto.")

== ¿Qué merece ser una clase?

El truco de «subraya los sustantivos y haz una clase con cada uno» es un mal truco. En la historia de Lola hay código, peso, nombre, teléfono, día, mes… y casi ninguno es una clase. Pregúntate:

+ *¿Tiene identidad?* ¿Importa cuál es, aunque haya otro con los mismos datos?
+ *¿Hace algo o cambia con el tiempo?* ¿Hay preguntas que solo puede responder ello?
+ *¿Le importa a este problema?* ¿Lola la menciona cuando explica su trabajo?

Si todo son noes, seguramente es un *atributo*: un dato de otra cosa. El peso no es nada por sí solo; es el peso *de* una silla.

#reto("modelo-que-es", "modelar", "Con la historia de Lola en la mano, ¿qué harías con cada palabra?",
  opciones: ("clase", "atributo", "ninguna de las dos"),
  piezas: (
    (texto: "Préstamo", acepta: ("clase",), porque: (clase: "Une una persona, un material y una fecha, y responde a «¿va con retraso?». Es la clase que más se olvida, porque no se puede tocar.", atributo: "¿De quién? Si lo metes en la persona, ¿qué pasa cuando se lleva dos cosas? Si lo metes en el material, pierdes quién lo tuvo antes.", "ninguna de las dos": "Es el centro de la historia: si desaparece, no sabemos quién tiene qué.")),
    (texto: "Teléfono", acepta: ("atributo",), porque: (clase: "Aquí solo se lee para llamar. En el programa de una compañía telefónica sí podría ser una clase: depende del problema.", atributo: "Es un dato de la persona.", "ninguna de las dos": "Lola lo necesita para llamar si no devuelven algo.")),
    (texto: "Peso", acepta: ("atributo",), porque: (clase: "Un número con su unidad. Aquí no hace nada por su cuenta.", atributo: "El peso de un material.", "ninguna de las dos": "Lola dice que lo apunta, así que hace falta.")),
    (texto: "Libreta", acepta: ("ninguna de las dos",), porque: (clase: "Es como lo resuelve Lola hoy, en papel. Es justo lo que vamos a sustituir.", atributo: "No es un dato de nadie.", "ninguna de las dos": "La libreta es la solución antigua, no parte del problema. Lo que sí queda es la idea de que alguien tiene que llevar la lista de préstamos.")),
    (texto: "Array de sillas", acepta: ("ninguna de las dos",), porque: (clase: "Un array es una herramienta de Java. Lola no ha dicho nunca «array».", atributo: "Es una manera de guardar cosas. Decidir cómo se guardan viene después de decidir qué cosas hay.", "ninguna de las dos": "Pertenece al programa, no al problema. Ya habrá tiempo de elegir dónde se guardan.")),
  ),
  explicacion: "«Préstamo» es la palabra clave: no se puede tocar y, sin embargo, es lo que da sentido a todo lo demás. Muchos diseños se aclaran cuando aparece la clase que faltaba.")

== El problema y el programa

Fíjate en las dos últimas piezas. `Material`, `Persona` y `Prestamo` pertenecen al *problema*: Lola las entendería. `Array`, `GestorDatos` o `Utilidades` pertenecen al *programa*. Empieza siempre por las primeras.

Una comprobación infalible: lee tus clases en voz alta a alguien que trabaje en ello. Si tienes que explicarle las palabras, te has adelantado.

#dialogo(
  ("baby", "contento", [Ya tengo las clases del almacén: `Silla`, `Muleta`, `Peso`, `Lunes`, `Martes`, `Lola`…]),
  ("rust", "duda", [¿`Lunes` qué hace?]),
  ("baby", [Ser lunes.]),
  ("rust", [¿Y `Lola`? ¿Cuántas Lolas va a haber?]),
  ("baby", "duda", [Una. Bueno, entonces es un objeto. ¿Y `Peso`?]),
  ("rust", "contento", [Eso es un dato de la silla. Vas a acabar con tres clases, hijo, y serán mejores que tus quince.]),
)

== No hay una única solución

Dos personas pueden llegar a modelos distintos y que los dos estén bien. ¿`Silla` y `Muleta` son dos clases, o basta `Material` con un dato que diga qué es? Depende de si *se comportan distinto*. Si solo cambia el nombre, con una basta. Si las sillas pasan revisiones y las muletas no, quizá no.

Que haya varias buenas no significa que todas valgan. Un modelo es malo si no puede responder a las preguntas del problema. Haz la lista de preguntas de Lola y pásala por tu diseño: ¿qué hay libre?, ¿quién tiene la S-07?, ¿a quién hay que llamar hoy?

#reto("modelo-explicar", "explicar", "Alguien propone que `Material` tenga un atributo «nombre de quien lo tiene» y olvidarse de `Prestamo`. ¿Qué preguntas de Lola podría responder ese modelo y cuáles no?",
  pistas: ("¿Dónde se guardaría el día en que se lo llevó?", "¿Y quién la tuvo el mes pasado?"),
  explicacion: "Sabría quién tiene cada cosa ahora. No sabría desde cuándo, así que tampoco a quién llamar. Al devolver la silla se borraría el nombre y con él toda la historia. Se podrían añadir más y más datos a `Material`, pero ya no hablarían del material: hablarían del préstamo. Esa es la señal de que falta una clase.")

== Los cuatro tropiezos

- *Empezar por el código.* Escribes `public class` sin saber para qué y luego el problema se adapta al código, que es ir al revés.
- *Una clase por sustantivo.* Quince clases que no hacen nada.
- *Pensar en arrays antes que en personas.* El cómo, antes que el qué.
- *Que lo decida la IA.* Te dará una lista de clases en dos segundos. Quizá sea buena. No lo sabrás, porque no has hecho las preguntas.

#reto("modelo-cine", "modelar", "Otro problema: «Un cine vende entradas. Cada sesión proyecta una película en una sala, a una hora. No se puede vender dos veces la misma butaca en una sesión». ¿Qué es cada cosa?",
  opciones: ("clase", "atributo"),
  piezas: (
    (texto: "Sesión", acepta: ("clase",), porque: (clase: "Une película, sala y hora, y sabe qué butacas quedan. Es el «préstamo» de este problema.", atributo: "La regla de las butacas es «en una sesión»: alguien tiene que hacerse cargo.")),
    (texto: "Hora", acepta: ("atributo",), porque: (clase: "La hora por sí sola no hace nada aquí.", atributo: "La hora de una sesión.")),
    (texto: "Película", acepta: ("clase",), porque: (clase: "La misma película está en muchas sesiones: título y duración se escriben una vez.", atributo: "Si solo es un título, podría valer. En cuanto quieras la duración, tendrás que repetirla en cada sesión.")),
    (texto: "Título", acepta: ("atributo",), porque: (clase: "Es un texto.", atributo: "El título de una película.")),
  ),
  explicacion: "Busca la clase que une a las demás. En el almacén era el préstamo; aquí, la sesión.")

#pide-ia([«Este es mi modelo y estas son las preguntas que tiene que responder. Ponme pegas». Eliges tú cuáles son razonables.], [«¿Qué clases uso?». Es la pregunta que has venido a aprender a responder.])

#resumen[
  - Un objeto tiene estado, comportamiento e identidad. La clase es su molde.
  - Merece ser clase lo que tiene identidad, hace algo e importa en el problema. Lo demás suele ser un atributo.
  - Busca la clase que une a las otras: suele ser la que no se puede tocar.
  - Un modelo se prueba con las preguntas del problema, antes de escribir código.
]
