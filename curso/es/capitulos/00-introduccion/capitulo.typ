// =============================================================================
// dbv-java-course — Capítulo 00
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("introduccion", "Cómo funciona este curso", numero: 0, bloque: "Antes de empezar", ensena: (), adelanta: ("variables", "metodos", "return", "if", "programa", "pruebas", "imprimir", "clases"))

Vas a aprender a programar. No hace falta que sepas nada: ni Java, ni ningún otro lenguaje, ni qué es un compilador. Empezamos desde cero y, cuando salga una palabra rara, la explicamos.

Ahora bien, este curso tiene una particularidad. Hoy cualquiera puede pedirle un programa a una inteligencia artificial y tenerlo en diez segundos. Entonces, ¿para qué aprender?

#idea[*Tú diseñas. La IA ayuda. Tú respondes de cada línea.* Quien no sabe programar no puede saber si el programa que le han dado está bien.]

== Programar es decidir

Un *programa* es una lista de instrucciones que un ordenador sigue al pie de la letra. No interpreta, no adivina y no te pregunta si estás segura o seguro. Hace lo que pone, que a veces no es lo que querías.

Por eso lo difícil casi nunca es escribir las instrucciones. Lo difícil es *decidir*: qué tiene que pasar, qué no puede pasar nunca, qué cosas existen en el problema y cuál se encarga de cada tarea. Eso se llama *diseñar*, y es la mitad de este curso.

La otra mitad es *Java*, el lenguaje con el que escribirás esas decisiones. Lo usan bancos, hospitales, tiendas y teléfonos, y se parece a otros muchos lenguajes: lo que aprendas aquí te servirá en ellos.

#dialogo(
  ("baby", "contento", [Papá, ya no hace falta aprender a programar. Le pido el programa a una IA y listo.]),
  ("rust", [¿Y si el programa está mal?]),
  ("baby", [Pues le digo que lo arregle.]),
  ("rust", "serio", [¿Y cómo sabes que está mal, hijo?]),
  ("baby", "duda", [… Por la cara que pones tú.]),
)

== Los cinco pasos

En todo el curso trabajaremos igual, con IA o sin ella:

#table(
  columns: (auto, 1fr, 1fr),
  table.header([Paso], [Qué haces tú], [En qué puede ayudar la IA]),
  [1. *Comprende*], [Qué hace falta y qué no puede ocurrir], [Aclarar dudas],
  [2. *Diseña*], [Qué cosas hay y de qué se encarga cada una], [En nada: este paso es tuyo],
  [3. *Programa*], [Lo escribes en Java], [Explicar un error, ayudar con un trozo],
  [4. *Comprueba*], [Lo pruebas, sobre todo con el caso que lo rompe], [Proponer casos; tú decides si sirven],
  [5. *Explica*], [Qué hace y por qué], [Hacerte preguntas],
)

El paso 2 no se delega. Si la IA decide por ti qué piezas tiene el programa, no podrás juzgar si las eligió bien. Y el paso 5 es la prueba de que has entendido: *si no sabes explicarlo, no lo entregues*.

#reto("introduccion-reparto", "repartir", "Estás haciendo un programa para una biblioteca y tienes una IA a mano. ¿A quién le toca cada tarea?",
  opciones: ("Me toca a mí", "La IA puede ayudar"),
  piezas: (
    (texto: "Decidir si un libro prestado se puede reservar", acepta: ("Me toca a mí",), porque: ("Me toca a mí": "Es una regla de la biblioteca. Hay que preguntarla, no inventarla.", "La IA puede ayudar": "La IA te dirá algo razonable, pero no conoce las normas de esa biblioteca. Si te equivocas, el programa hará cumplir una regla falsa.")),
    (texto: "Explicarte un mensaje de error en inglés", acepta: ("La IA puede ayudar",), porque: ("Me toca a mí": "Puedes hacerlo, y con el tiempo lo harás. Pero aquí la ayuda es útil y no decide nada por ti.", "La IA puede ayudar": "Es uno de sus mejores usos. Después comprueba tú que la explicación encaja con lo que ves.")),
    (texto: "Decidir qué piezas tendrá el programa", acepta: ("Me toca a mí",), porque: ("Me toca a mí": "Es el diseño. Es justo lo que has venido a aprender.", "La IA puede ayudar": "Si te lo da hecho, no sabrás por qué está así ni qué tocar cuando algo cambie.")),
    (texto: "Proponer casos raros con los que probarlo", acepta: ("La IA puede ayudar", "Me toca a mí"), porque: ("Me toca a mí": "Bien: piensa primero los tuyos. Después puedes pedir más y descartar los que no tengan sentido.", "La IA puede ayudar": "Se le da bien. Tú decides cuáles valen y qué debería pasar en cada uno.")),
    (texto: "Responder cuando el programa falle", acepta: ("Me toca a mí",), porque: ("Me toca a mí": "Tu nombre va en la entrega. La IA no aprueba ni suspende.", "La IA puede ayudar": "«Lo hizo la IA» no arregla nada. Quien entrega el programa responde de él.")),
  ),
  explicacion: "La línea es sencilla: la IA puede aclarar, proponer y revisar. Decidir y responder es cosa tuya.")

== Cómo está hecho cada capítulo

- *Teoría corta* con ejemplos. Los que llevan el botón «Abrir en el editor» se pueden ejecutar y cambiar. Rómpelos sin miedo: se recuperan con un clic.
- *Dibujos* de lo que pasa dentro de la memoria, paso a paso.
- *Retos* rápidos: adivinar qué hará un programa, buscar un error, repartir tareas, decidir si te fías de una IA.
- *Ejercicios*: escribes tú y la aplicación comprueba con pruebas si funciona. Si no, te dice qué esperaba y qué salió.
- *El Profesor Rust y Baby Rust*, un robot oxidado y su hijo. Él sabe mucho Java. El pequeño cree que sabe más.

Nada se bloquea: puedes saltar al capítulo que quieras. Eso sí, cada capítulo cuenta con lo que explican los anteriores, así que si empiezas de cero, ve en orden.

#ojo[Que el ordenador te diga que hay un error es lo normal, también para quien lleva veinte años. Un error es una pista gratis. Aquí aprenderás a leerlos.]

== Y la IA, ¿la uso o no?

El curso entero se puede hacer sin IA. Si conectas una, el Profesor Rust te hará de tutor: primero te dará una pista, después te lo explicará y solo te dará la solución si se la pides. Lo que no hará es elegir tu diseño.

En tus trabajos de clase manda otra regla, la de tu asignatura. Mira qué se permite y, cuando uses una IA, *dilo*: qué le pediste y qué hiciste con la respuesta. Presentar como tuyo algo que no has hecho ni entiendes es copiar, lo haya escrito una persona o una máquina.

== ¿Te fías de la IA?

Vamos con el primer reto de este tipo, el más importante del curso. Todavía no sabes Java y aun así puedes hacerlo, porque lo que hay que mirar es si el programa cumple *la regla*.

Una sala de escape cobra 12 € por persona. *A partir de 10 personas*, cada una paga 9 €. Alguien le ha pedido a una IA el cálculo del total. Para leerlo te basta con esto: `if` quiere decir «si», `>` quiere decir «mayor que», `>=` quiere decir «mayor o igual que» y `*` multiplica.

#reto("introduccion-fias", "fias", "La IA dice: «Aquí tienes el cálculo del precio para grupos. Está probado». La regla era: 12 € por persona y, a partir de 10 personas, 9 € cada una. ¿Te fías?",
  lineas: (5, 5),
  arreglos: (
    (texto: "        if (personas == 10) {", porque: "Ahora 10 personas pagan bien, pero 12 vuelven a pagar 12 € cada una: `==` es «exactamente igual»."),
    (texto: "        if (personas >= 10) {", bien: true, porque: "«A partir de 10» incluye el 10: mayor o igual."),
    (texto: "        if (personas > 11) {", porque: "Se aleja todavía más: ahora tampoco tienen descuento los grupos de 11."),
  ),
  pistas: ("Haz la cuenta a mano para un grupo de 9, uno de 10 y uno de 11.", "¿Qué pasa con «mayor que 10» cuando vienen justo 10?"),
  explicacion: "El programa aplicaba el descuento a partir de 11 personas. Con 3 o con 12 personas acertaba, y por eso parecía probado. El fallo estaba en el borde: justo en 10. Los bordes son el primer sitio donde hay que mirar.")

#reto("introduccion-explicar", "explicar", "Una amiga te dice: «He pedido a la IA el trabajo entero, lo he ejecutado y funciona, así que está bien». ¿Qué le contestas? Usa el ejemplo de la sala de escape.",
  pistas: ("«Funciona» ¿con qué datos?", "¿Qué pasará cuando le pregunten por una línea concreta?"),
  explicacion: "Que funcione con un caso no dice nada de los demás: el programa de la sala de escape también funcionaba con 3 y con 12 personas. Tendría que conocer la regla, buscar los casos del borde y poder explicar cada línea. Si no puede, no sabe si está bien: solo sabe que no ha visto el fallo.")

#resumen[
  - Programar es decidir. Escribir viene después.
  - Los cinco pasos: comprende, diseña, programa, comprueba y explica.
  - La IA aclara y propone. El diseño y la responsabilidad son tuyos.
  - Un programa que acierta en el caso fácil todavía no ha demostrado nada: mira los bordes.
]
