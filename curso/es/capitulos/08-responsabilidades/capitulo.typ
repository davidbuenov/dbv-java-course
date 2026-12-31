// =============================================================================
// dbv-java-course — Capítulo 08
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("responsabilidades", "Quién hace qué: responsabilidades", numero: 8, bloque: "Bloque 2. Pensar en objetos", ensena: (), necesita: ("diseno",), adelanta: ("clases", "objetos", "constructor", "metodos", "return"))

Ya sabemos qué existe en el almacén de Lola: material, personas y préstamos. Ahora viene la parte difícil: *repartir el trabajo*.

== Saber y hacer

Una *responsabilidad* es algo de lo que un objeto se hace cargo. Puede ser de dos tipos:

- *Saber*: guardar un dato o poder calcularlo. El préstamo sabe qué día empezó.
- *Hacer*: llevar a cabo una acción. El material se marca como prestado.

La pregunta que decide casi todo es: *¿quién tiene los datos para hacerlo?* Quien los tiene, que lo haga.

#clases((ficha("Material", sabe: ("código", "peso", "si está prestado"), hace: ("decir si está libre", "prestarse")), ficha("Préstamo", sabe: ("qué material", "a qué persona", "desde qué día"), hace: ("decir si va con retraso",)), ficha("Persona", sabe: ("nombre", "teléfono"))))

¿Quién dice si hay retraso? El material no sabe fechas. La persona no sabe qué día se llevó cada cosa. El préstamo sí: le toca a él.

#reto("responsabilidades-reparto", "repartir", "¿Quién debería encargarse de cada tarea en el almacén de Lola?",
  opciones: ("Material", "Persona", "Préstamo", "Almacén"),
  piezas: (
    (texto: "Saber si una silla está rota", acepta: ("Material",), porque: ("Material": "Es algo de la propia silla, la tenga quien la tenga.", "Persona": "Omar no guarda el estado de las sillas del mundo.", "Préstamo": "¿Y si se rompe en la estantería, sin que nadie la tenga?", "Almacén": "Podría apuntarlo en una lista aparte, pero habría que mantener a la vez la silla y la lista. Se desajustarán.")),
    (texto: "Encontrar una silla libre", acepta: ("Almacén",), porque: ("Material": "Una silla sabe si ella está libre. No conoce a las demás.", "Persona": "Tendría que conocer todo el material: demasiado para alguien que solo tiene nombre y teléfono.", "Préstamo": "El préstamo empieza después, cuando ya se ha encontrado la silla.", "Almacén": "Es quien las tiene todas. Les pregunta una a una «¿estás libre?».")),
    (texto: "Calcular los días que lleva fuera", acepta: ("Préstamo",), porque: ("Material": "Habría que darle fechas que no son suyas.", "Persona": "Si tiene tres cosas prestadas, ¿de cuál?", "Préstamo": "Tiene la fecha de inicio: solo le falta la de hoy.", "Almacén": "Puede pedírselo al préstamo. Si lo calcula él, tendrá que hurgar en las fechas de otro.")),
    (texto: "Guardar el teléfono al que llamar", acepta: ("Persona",), porque: ("Material": "La silla no tiene teléfono.", "Persona": "Es suyo. Si cambia de número, se cambia en un solo sitio.", "Préstamo": "Si Omar tiene tres préstamos, el teléfono estaría escrito tres veces. Cambiará en dos.", "Almacén": "Acabaría guardándolo todo.")),
  ),
  explicacion: "Quien tiene los datos hace el trabajo. Y los datos se guardan en un solo sitio: el de quien son.")

== Pedir en lugar de hurgar

Los objetos trabajan juntos *enviándose mensajes*: uno le pide algo a otro, y el otro lo hace a su manera. Para prestar una silla:

+ El almacén le pregunta a cada silla: «¿estás libre?».
+ A la primera que dice que sí le pide: «préstate».
+ Crea un préstamo con esa silla, Omar y la fecha.

El almacén no mira dentro de la silla ni le cambia nada por su cuenta. Se lo pide. Si mañana «estar libre» significa también «haber pasado la revisión», cambia solo `Material`, y el almacén ni se entera.

En Java, un mensaje es una llamada a un método con el objeto delante. Todavía no hemos escrito clases así, pero ya se lee solo:

```java
if (silla.estaLibre()) {
    silla.prestar();
}
```

== La clase que lo hace todo

Es la tentación permanente: una clase `Sistema` que guarda, calcula, decide y escribe en la pantalla. Al principio es cómoda. Se la conoce como *clase dios*.

#clases((ficha("SistemaAlmacen", etiqueta: "clase dios", sabe: ("códigos", "pesos", "nombres", "teléfonos", "fechas"), hace: ("buscar libres", "calcular retrasos", "avisar por SMS", "escribir el informe", "guardar en el disco")),))

¿Qué pasa cuando cambia el formato del informe? Hay que tocar la misma clase que calcula los retrasos. ¿Y si el SMS pasa a ser un correo? La misma. Cada cambio pone en peligro cosas que no tienen nada que ver.

Dos palabras que oirás mucho describen lo contrario:

- *Cohesión* (mirando hacia dentro): todo lo que hay en la clase gira en torno a lo mismo. Queremos *mucha*.
- *Acoplamiento* (mirando hacia fuera): cuánto depende una clase de los detalles de las otras. Queremos *poco*.

#idea[*La prueba de la frase.* Describe tu clase en una frase. Si necesitas un «y además», probablemente son dos clases. «El préstamo une un material y una persona desde una fecha y sabe si va con retraso.» Bien. «El sistema guarda las personas y además calcula los retrasos y además manda mensajes.» Mal.]

#reto("responsabilidades-frase", "modelar", "Aplica la prueba de la frase. ¿Qué te parece cada clase?",
  opciones: ("bien", "hace demasiado", "no hace falta"),
  piezas: (
    (texto: "Canción: sabe su título y su duración", acepta: ("bien",), porque: (bien: "Pequeña y clara. Que una clase haga poco no es un defecto.", "hace demasiado": "¿Qué le quitarías?", "no hace falta": "La lista de reproducción necesita sumar duraciones: alguien tiene que saberlas.")),
    (texto: "Reproductor: suena, busca letras en internet, cobra la suscripción y recomienda amigos", acepta: ("hace demasiado",), porque: (bien: "Cuenta los «y además».", "hace demasiado": "Son al menos cuatro clases. Cambiar el modo de pago no debería poder estropear el sonido.", "no hace falta": "Algo tiene que sonar. Le sobra el resto.")),
    (texto: "AyudanteDeCosas: tiene métodos sueltos que no sabíamos dónde poner", acepta: ("no hace falta",), porque: (bien: "¿Puedes describirla sin decir «cosas»?", "hace demasiado": "También, pero el problema es otro: no representa nada.", "no hace falta": "Es un cajón desastre. Cada método tiene un dueño: búscalo preguntando de quién son los datos que usa.")),
    (texto: "Marcador: sabe los goles de cada equipo y dice quién gana", acepta: ("bien",), porque: (bien: "Tiene los datos y responde a la pregunta que depende de ellos.", "hace demasiado": "Saber los goles y decir quién gana es la misma responsabilidad.", "no hace falta": "Si no está, alguien tendrá que comparar los goles en cada sitio donde haga falta.")),
  ),
  explicacion: "Tan malo es una clase que lo hace todo como otra que no significa nada. Lo que buscas es que cada una tenga un motivo claro para existir.")

== Una conversación antes del código

Una manera estupenda de probar un reparto es *representarlo*. Coged papeles, escribid en cada uno el nombre de una clase, lo que sabe y lo que hace, y repartidlos. Después, alguien hace de Lola: «Omar quiere una silla». Quien tenga el papel del almacén empieza a hablar.

Las reglas: solo puedes usar lo que pone en tu papel, y si te falta algo tienes que pedírselo a otra persona. En cinco minutos descubriréis quién no tiene los datos que necesita y quién lleva tres minutos hablando sin parar. Esa es vuestra clase dios.

#dialogo(
  ("baby", "contento", [Yo hago de almacén, de silla, de Omar y de préstamo. Así vamos más rápido.]),
  ("rust", "duda", [¿Y yo qué hago?]),
  ("baby", [Aplaudir.]),
  ("rust", [Omar ha cambiado de teléfono, la silla se ha pinchado y hay que renovar el préstamo. Todo a la vez.]),
  ("baby", "susto", [… ¿Quién era yo ahora?]),
  ("rust", "contento", [Una clase dios, hijo. Dame dos papeles.]),
)

== El diseño en una tabla

Antes de programar, escribe esto. No hace falta más:

#table(
  columns: (auto, 1fr, 1fr, 1fr),
  table.header([Clase], [Sabe], [Hace], [Pide ayuda a]),
  [Material], [código, peso, si está prestado], [decir si está libre, prestarse, devolverse], [nadie],
  [Persona], [nombre, teléfono], [—], [nadie],
  [Préstamo], [material, persona, día], [decir si va con retraso], [nadie],
  [Almacén], [todo el material y los préstamos], [prestar, buscar libres, decir a quién llamar], [Material y Préstamo],
)

En los ejercicios que vienen encontrarás un hueco para escribir tu diseño *antes* de abrir el editor. Después lo tendrás a la vista mientras programas.

#reto("responsabilidades-explicar", "explicar", "Diseña el reparto de una app de recetas: «Quiero buscar recetas con lo que tengo en la nevera y que, al cocinar una, se descuenten los ingredientes». Escribe tus clases y, para cada una, qué sabe y qué hace. ¿Quién decide si se puede cocinar una receta?",
  pistas: ("Para saber si se puede cocinar hacen falta dos cosas: lo que pide la receta y lo que hay.", "¿Quién tiene lo que hay?"),
  explicacion: "Un reparto razonable: Ingrediente (nombre y cantidad), Receta (sabe lo que necesita) y Nevera (sabe lo que hay, y puede decir si tiene cierta cantidad y descontarla). «¿Se puede cocinar?» admite dos respuestas buenas: la receta, preguntando a la nevera por cada ingrediente; o la nevera, preguntando a la receta qué necesita. En las dos, una pide y la otra responde. Lo que no conviene es que una tercera clase saque los datos de ambas y compare por su cuenta.")

#pide-ia([Que haga de abogado del diablo: «¿Qué cambio pequeño en los requisitos obligaría a tocar más de una de mis clases?».], [Que te haga el reparto. La IA no conoce a Lola; tú has hablado con ella.])

#resumen[
  - Una responsabilidad es algo que un objeto sabe o hace.
  - Quien tiene los datos hace el trabajo. Los demás se lo piden.
  - Mucha cohesión dentro, poco acoplamiento fuera.
  - Si describir una clase necesita un «y además», son dos.
]
