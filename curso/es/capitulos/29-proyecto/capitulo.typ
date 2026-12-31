// =============================================================================
// dbv-java-course — Capítulo 29
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("proyecto", "Proyecto final: el almacén de Lola", numero: 29, bloque: "Bloque 6. Trabajar con IA", ensena: (), necesita: ("composicion", "enum", "record", "excepciones", "mapas", "comparar", "ficheros", "especificar"))

Lola lleva los préstamos en una libreta. Se ha mojado. Toca hacerlo bien, de principio a fin, con todo lo que sabes.

Este capítulo no enseña nada nuevo: *lo junta*. Lo harás en cuatro partes, cada una con sus pruebas. Puedes programarlo tú entero o encargar piezas a una IA; en los dos casos, el diseño es tuyo y respondes de cada línea.

== 1. Comprende

Esto es lo que cuenta Lola:

#quote(block: true)[Tenemos sillas, muletas y andadores, cada uno con su código. Se los prestamos a la gente 30 días. Como máximo, dos cosas por persona. Si alguien va con retraso, no se lleva nada más hasta que lo devuelva. A veces vuelven rotos y van al taller, y del taller vuelven a estar libres. Lo que más me interesa es saber *quién me debe algo*, empezando por quien más tarda.]

#reto("proyecto-reglas", "modelar", "Antes de diseñar: ¿qué es cada frase?",
  opciones: ("una regla", "un dato", "una consulta", "no lo ha dicho"),
  piezas: (
    (texto: "Como máximo, dos cosas por persona", acepta: ("una regla",), porque: ("una regla": "Tiene que cumplirse siempre. Alguien del programa la vigilará.", "un dato": "El 2 sí es un dato: una constante con nombre. Pero lo importante es que limita.", "una consulta": "No pregunta nada.", "no lo ha dicho": "Sí, y muy claro.")),
    (texto: "Cada cosa tiene un código", acepta: ("un dato",), porque: ("una regla": "La regla sería «no se repiten», y eso conviene preguntárselo.", "un dato": "Y la clave para encontrarla.", "una consulta": "No pregunta nada.", "no lo ha dicho": "Sí lo ha dicho.")),
    (texto: "Quién me debe algo, empezando por quien más tarda", acepta: ("una consulta",), porque: ("una regla": "No limita nada.", "un dato": "Se calcula a partir de los datos.", "una consulta": "Un método que devuelve una lista ordenada.", "no lo ha dicho": "Es lo que más le interesa.")),
    (texto: "Qué pasa si alguien pierde una muleta", acepta: ("no lo ha dicho",), porque: ("una regla": "¿Dónde lo pone?", "un dato": "¿Dónde lo pone?", "una consulta": "¿Dónde lo pone?", "no lo ha dicho": "Apúntalo y pregúntaselo. Encontrar huecos es la mitad de este trabajo.")),
  ),
  explicacion: "Reglas, datos, consultas y huecos. Con esas cuatro listas ya casi tienes el diseño.")

== 2. Diseña

Haz tus tarjetas antes de mirar estas. No hay un único reparto bueno; compáralas y defiende las diferencias.

#clases((
  ficha("Material", sabe: ("código, nombre", "su estado"), hace: ("se presta, se devuelve, se repara",), etiqueta: "cambia"),
  ficha("Prestamo", sabe: ("qué, quién, qué día",), hace: ("dice su retraso",), etiqueta: "record"),
  ficha("Almacen", sabe: ("materiales por código", "préstamos abiertos"), hace: ("aplica las reglas", "contesta a Lola"), etiqueta: "reglas"),
  ficha("FicheroPrestamos", sabe: ("dónde se guarda",), hace: ("guarda y carga",), etiqueta: "ficheros"),
), flechas: ("aparece en", "los lleva", "lo guarda"))

#reto("proyecto-quien", "repartir", "¿Quién vigila cada regla?",
  opciones: ("Material", "Prestamo", "Almacen"),
  piezas: (
    (texto: "No se presta algo que está en el taller", acepta: ("Material",), porque: ("Material": "Depende solo de su propio estado: que lo vigile él.", "Prestamo": "Cuando existe el préstamo ya es tarde.", "Almacen": "Puede, pero entonces cualquier otro que use `Material` podría saltársela.")),
    (texto: "Máximo dos por persona", acepta: ("Almacen",), porque: ("Material": "No sabe qué más lleva esa persona.", "Prestamo": "Solo se conoce a sí mismo.", "Almacen": "Es el único que ve todos los préstamos.")),
    (texto: "Cuántos días lleva de retraso", acepta: ("Prestamo",), porque: ("Material": "No sabe qué día salió.", "Prestamo": "Tiene el día de salida y conoce el plazo.", "Almacen": "Tendría que sacarle los datos para calcularlo fuera.")),
    (texto: "Quien va con retraso no se lleva nada más", acepta: ("Almacen",), porque: ("Material": "No sabe de personas.", "Prestamo": "Sabe si *él* va con retraso, no si puede haber otro.", "Almacen": "Pregunta a cada préstamo de esa persona, y decide.")),
  ),
  explicacion: "La regla vive donde están los datos que necesita. Si hacen falta los de varios, sube un piso.")

== 3. Programa y comprueba

=== Parte A: las piezas pequeñas

Los días son números enteros: el día 1 es cuando empezó la asociación. Así no necesitamos fechas.

#ejercicio("proyecto-material", "Parte A. Material y Prestamo",
  enunciado: "`Estado` te lo damos. Escribe:\n- `Material`: nace `LIBRE`. `prestar()` solo si está libre. `devolver(roto)` solo si está prestado: queda `LIBRE` o, si vuelve roto, `EN_TALLER`. `reparar()` solo si está en el taller. En cualquier otro caso, `IllegalStateException` y el estado no cambia.\n- `Prestamo`, un `record` con código, persona y día. `retraso(hoy)`: días que se pasa de 30, nunca negativo.",
  disena: "Dibuja los tres estados como tres círculos y une con flechas lo que está permitido. Todo lo que no tenga flecha es una excepción.",
  pistas: ("Un método privado `exigir(Estado esperado)` evita escribir tres veces la misma comprobación.", "Comprueba primero, cambia después.", "`Math.max(0, hoy - dia - PLAZO)`."))

=== Parte B: las reglas

#ejercicio("proyecto-almacen", "Parte B. El almacén",
  enunciado: "Con `Material` y `Prestamo` ya hechos, completa `Almacen`:\n- `guardar(material)`: código repetido, `IllegalArgumentException`.\n- `prestar(codigo, persona, hoy)`: código inexistente, `IllegalArgumentException`. Si la persona ya tiene dos o tiene alguno con retraso, `IllegalStateException`. Si falla, *no cambia nada*.\n- `devolver(codigo, roto)`: cierra el préstamo. Si no estaba prestado, `IllegalStateException`.\n- `retrasados(hoy)`: los préstamos con retraso, de más a menos; si empatan, por código.",
  disena: "Hay dos cosas que buscar por código y una por persona. ¿Qué colecciones eliges y por qué?",
  pistas: ("Dos mapas por código: uno de materiales y otro de préstamos abiertos.", "Un método privado `deLaPersona(persona)` te da sus préstamos.", "Haz todas las comprobaciones antes de `material.prestar()`.", "`Comparator.comparingInt((Prestamo p) -> p.retraso(hoy)).reversed().thenComparing(Prestamo::codigo)`."))

Ahora, ponte al otro lado. Alguien ha encargado esta misma parte a una IA:

#reto("proyecto-romper", "romper", "Este `Almacen` presta, limita a dos y mira los retrasos. La prueba de partida pasa. Pero incumple tres palabras del encargo: «no cambia nada». Demuéstralo.",
  pistas: ("Haz que un préstamo falle y mira después cómo ha quedado el material.", "Si a Omar no se le puede prestar, ¿se le puede prestar a Eva ese mismo material?", "Para que un préstamo falle sin parar la prueba: `Comprobar.lanza(…)`."),
  explicacion: "Marcaba el material como prestado *antes* de comprobar cuántos llevaba la persona. Al fallar, el material se quedaba prestado a nadie: ni está libre ni aparece en ningún préstamo. En el almacén real, una silla fantasma. *Comprueba todo y cambia al final.*")

=== Parte C: que dure

#ejercicio("proyecto-fichero", "Parte C. Guardar y cargar",
  enunciado: "`FicheroPrestamos(ruta)`:\n- `guardar(prestamos)`: una línea por préstamo, «código;persona;día».\n- `cargar()`: la lista en el mismo orden. Sin fichero, vacía. Las líneas en blanco se saltan.\n- Si una línea está mal, `IllegalArgumentException` con el mensaje «Línea 3: » seguido de la línea. La primera es la 1, y las líneas en blanco también cuentan.",
  disena: "Si el fichero tiene una línea mala, ¿es mejor saltársela o avisar? Piensa en Lola y en lo que perdería sin saberlo.",
  pistas: ("Lleva un contador de líneas en el bucle.", "Está mal si no hay 3 campos o si el día no es un número.", "Un método privado `leerLinea(linea, numero)` deja limpio el bucle."))

=== Parte D: ¿lo aceptas?

#reto("proyecto-fias", "fias", "Falta el aviso para el tablón. Encargo: «`Aviso.texto(prestamos, hoy)`: una línea por préstamo *con retraso*, «Omar: S-07 (12 días)», en el orden recibido. Con *un* día, «1 día». Si no hay ninguno, «Todo en orden»». ¿Te fías?",
  lineas: (10, 10),
  arreglos: (
    (texto: "                sb.append(p.persona() + \": \" + p.codigo() + \" (\" + dias + (dias == 1 ? \" día)\\n\" : \" días)\\n\"));", bien: true, porque: "Distingue el singular, como decía el encargo."),
    (texto: "                sb.append(p.persona() + \": \" + p.codigo() + \" (\" + dias + \" día)\\n\");", porque: "Arregla el caso de 1 y estropea todos los demás."),
    (texto: "                sb.append(p.persona() + \": \" + p.codigo() + \" (\" + dias + (dias > 0 ? \" día)\\n\" : \" días)\\n\"));", porque: "Aquí `dias` siempre es mayor que 0, así que escribiría siempre «día»."),
  ),
  pistas: ("Haz una prueba por cada palabra en cursiva del encargo.",),
  explicacion: "Con un día de retraso escribía «1 días». No se cae nada ni se pierde nada, pero es lo que Lola va a colgar en la pared. Las pruebas salen del encargo, frase a frase, y las pequeñas también cuentan.")

== 4. Explica

Un programa que no sabes defender no está terminado. Contesta en voz alta, sin mirar el código:

+ ¿Qué pasa, paso a paso, cuando Omar pide su tercer material?
+ ¿Por qué `Prestamo` es un `record` y `Material` no?
+ Lola amplía el plazo a 45 días. ¿Cuántas líneas tocas?
+ Mañana llegan bastones. ¿Y cuántas ahora?
+ ¿Qué parte te ha escrito una IA y cómo sabes que está bien?

#reto("proyecto-explicar", "explicar", "Elige una decisión tuya de este proyecto (una colección, un reparto, una excepción) y defiéndela: qué otra opción había y qué se perdería con ella.",
  pistas: ("«He usado un mapa porque…» y «con una lista, en cambio, …».", "Una buena defensa reconoce también lo malo de lo elegido."),
  explicacion: "Por ejemplo: «Guardo los préstamos abiertos en un mapa por código. Con una lista tendría que recorrerla para devolver algo, y podría colarse el mismo código dos veces; el mapa lo impide. A cambio, para saber qué lleva una persona tengo que recorrer los valores. Con el tamaño de este almacén no importa; si creciera, añadiría otro mapa por persona».")

== Hazlo tuyo

Ideas para seguir, de menos a más:

- *Lista de espera* cuando no quede un tipo de material (capítulo 23).
- *Estadísticas*: qué se presta más y qué se rompe más (capítulo 25).
- *Tipos de material* con revisiones distintas: la silla eléctrica necesita batería (capítulos 14 a 17).
- *Un menú* por consola, en una clase aparte, que no sepa ninguna regla (capítulo 22).

O cambia de historia: una ludoteca, el banco de semillas del barrio, las llaves de un gimnasio. Las clases cambian de nombre. La manera de pensar, no.

#dialogo(
  ("rust", [Has llegado al final, hijo.]),
  ("baby", "contento", [¡Ya sé Java!]),
  ("rust", [Sabes algo mejor. Sabes cuándo desconfiar de lo que has escrito.]),
  ("baby", "duda", [¿Y de lo que has escrito tú?]),
  ("rust", "contento", [También. Sobre todo de lo que escribí a tu edad.]),
  ("baby", [Papá… ¿y si ahora hacemos uno para ordenar tus tornillos?]),
  ("rust", [Empieza por el diseño. Yo voy a por el aceite.]),
)

#pide-ia([Todo lo que has aprendido a pedir: objeciones al diseño, casos raros, una pieza con sus pruebas, una explicación.], [Que lo haga entero. Tendrías un almacén y ningún programador.])

#resumen[
  - Comprende, diseña, programa, comprueba y explica. En ese orden.
  - Cada regla vive donde están los datos que necesita.
  - Comprueba todo antes de cambiar nada.
  - Tú diseñas, la IA ayuda y tú respondes de cada línea.
]
