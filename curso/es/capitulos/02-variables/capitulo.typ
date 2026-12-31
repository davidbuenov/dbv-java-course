// =============================================================================
// dbv-java-course — Capítulo 02
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("variables", "Guardar datos: variables, tipos y cuentas", numero: 2, bloque: "Bloque 1. Programar desde cero", ensena: ("variables", "operadores", "conversion", "teclado"), necesita: ("programa", "imprimir", "errores"), adelanta: ("import",))

Un programa que siempre escribe lo mismo no da para mucho. Lo interesante empieza cuando *recuerda* cosas: un nombre, una temperatura, cuántas pastillas quedan. Para eso están las variables.

== Una caja con nombre y tipo

Una *variable* es un hueco en la memoria con tres cosas: un *nombre*, un *tipo* (qué clase de dato cabe) y un *valor* (lo que hay dentro ahora).

#codigo("variables-caja", ```java
public class Botella {
    public static void main(String[] args) {
        int vasos = 3;
        System.out.println(vasos);
        vasos = 4;
        System.out.println(vasos);
    }
}
```, ejecutable: true, salida: "3\n4")

- `int vasos = 3;` *declara* la variable: «quiero una caja llamada `vasos`, para números enteros, y mete un 3».
- `vasos = 4;` le *asigna* otro valor. El 3 desaparece: en la caja solo cabe uno.
- El tipo se escribe una sola vez, al declararla.

#diagrama("variables-d1", "Qué pasa en la memoria", (
  (leyenda: "Tras int vasos = 3; hay una variable vasos en main con el valor 3.", stack: ((titulo: "main"), ("vasos", "3", "nueva"))),
  (leyenda: "Tras vasos = 4; la misma variable guarda un 4. El 3 ya no está en ninguna parte.", stack: ((titulo: "main"), ("vasos", "4", "cambia"))),
))

#ojo[El signo `=` quiere decir «guarda», no «es igual a». Se lee de derecha a izquierda: calcula lo de la derecha y guárdalo en la caja de la izquierda. Por eso `vasos = vasos + 1;` tiene todo el sentido: coge lo que hay, súmale uno y vuelve a guardarlo.]

== Los tipos que usarás casi siempre

#table(
  columns: (auto, 1.3fr, 1fr),
  table.header([Tipo], [Guarda], [Ejemplo]),
  [`int`], [Números enteros, hasta unos 2.147 millones], [`42`, `-7`],
  [`double`], [Números con decimales. Con *punto*, no con coma], [`36.8`],
  [`boolean`], [Verdadero o falso], [`true`, `false`],
  [`char`], [Una sola letra o símbolo, entre comillas simples], [`'A'`],
  [`String`], [Texto, entre comillas dobles], [`"Lola"`],
)

Los cuatro primeros son *tipos básicos* y se escriben en minúscula. Java tiene otros cuatro que verás menos: `long` (enteros enormes, terminados en `L`), `byte`, `short` y `float`. `String` va con mayúscula porque es otra cosa: una clase. Lo entenderás del todo en el capítulo 10.

#reto("variables-tipos", "modelar", "En una asociación de barrio prestan muletas y sillas de ruedas. ¿Con qué tipo guardarías cada dato?",
  opciones: ("int", "double", "boolean", "String"),
  piezas: (
    (texto: "Cuántas muletas quedan", acepta: ("int",), porque: ("int": "Se cuentan de una en una: entero.", "double": "¿Media muleta? Si no puede haber decimales, que el tipo lo impida.", "boolean": "Eso solo diría si quedan o no, sin decir cuántas.", "String": "Con un texto no podrías restar una al prestarla.")),
    (texto: "Lo que pesa una silla, en kilos", acepta: ("double",), porque: ("int": "Una silla puede pesar 14.5 kg y perderías el medio kilo.", "double": "Es una medida: lleva decimales.", "boolean": "Un peso no es verdadero ni falso.", "String": "No podrías compararlo ni sumarlo.")),
    (texto: "Si la silla está prestada ahora mismo", acepta: ("boolean",), porque: ("int": "Con 0 y 1 funciona, pero habrá que recordar qué era cada uno. ¿Y si alguien pone un 7?", "double": "No es una cantidad.", "boolean": "Dos posibilidades, sí o no: `boolean`.", "String": "¿«sí», «Sí» o «si»? Un texto admite de todo, también las erratas.")),
    (texto: "El teléfono de quien se la lleva", acepta: ("String",), porque: ("int": "No vas a sumar teléfonos, y un `int` perdería el 0 o el + del principio. Además, 612345678 cabe, pero con el prefijo ya no.", "double": "Un teléfono no es una cantidad.", "boolean": "Eso sería si tiene teléfono o no.", "String": "Aunque tenga cifras, es un texto: no se hacen cuentas con él.")),
  ),
  explicacion: "La pregunta útil es qué vas a hacer con el dato. Si se cuenta, `int`; si se mide, `double`; si es sí o no, `boolean`; si solo se lee, `String`.")

== Poner buenos nombres

`t` no dice nada. `temperaturaMaxima`, sí. Las reglas de Java y las costumbres de quien programa en Java son estas:

- Letras, cifras y `_`. No puede empezar por una cifra ni ser una palabra del lenguaje, como `class`.
- Las variables empiezan en *minúscula* y cada palabra siguiente, en mayúscula: `pesoEnKilos`.
- Las clases empiezan en *mayúscula*: `Botella`.
- Si hay unidades, dilas: `minutosDeEspera` evita más de un disgusto.

== Hacer cuentas

`+`, `-`, `*` y `/` hacen lo que esperas, con la multiplicación y la división por delante. Si dudas, paréntesis. Y hay uno que quizá no conozcas: `%` da el *resto* de la división.

#codigo("variables-cuentas", ```java
public class Pastillas {
    public static void main(String[] args) {
        int pastillas = 17;
        int porDia = 3;
        int diasCompletos = pastillas / porDia;
        int sobran = pastillas % porDia;
        System.out.println("Hay para " + diasCompletos + " días");
        System.out.println("Sobran " + sobran);
    }
}
```, ejecutable: true, salida: "Hay para 5 días\nSobran 2")

El `+` con un texto *pega*: convierte lo demás en texto y lo une. Vigila los paréntesis cuando mezcles las dos cosas:

#reto("variables-mas", "predecir", "¿Qué escribe?", codigo: ```java
public class Suma {
    public static void main(String[] args) {
        System.out.println("Total: " + 2 + 3);
        System.out.println("Total: " + (2 + 3));
        System.out.println(2 + 3 + " en total");
    }
}
```, respuesta: (imprime: "Total: 23\nTotal: 5\n5 en total"), explicacion: "Se evalúa de izquierda a derecha. En la primera línea ya hay un texto cuando llega el 2, así que pega «2» y luego «3». Los paréntesis obligan a sumar antes. En la tercera, los dos números se encuentran antes de llegar al texto.", pistas: ("Ve de izquierda a derecha y pregúntate en cada `+`: ¿hay ya un texto a uno de los dos lados?",))

Para cambiar una variable a partir de su propio valor hay atajos: `vasos += 2` es `vasos = vasos + 2`, y `vasos++` suma uno. También existen `-=`, `*=`, `/=` y `--`.

== La división que engaña

#codigo("variables-division", ```java
public class Media {
    public static void main(String[] args) {
        int suma = 7;
        int partes = 2;
        System.out.println(suma / partes);
        System.out.println(suma / 2.0);
        double media = suma / partes;
        System.out.println(media);
    }
}
```, ejecutable: true, salida: "3\n3.5\n3.0")

*Entero entre entero da entero*: Java tira los decimales, sin redondear y sin avisar. La última línea es la más traicionera. `media` es `double`, pero cuando el resultado llega a la caja el medio ya se ha perdido: primero se divide y después se guarda.

La solución es que al menos uno de los dos sea decimal antes de dividir. Para eso se usa la *conversión*: `(double) suma / partes` trata `suma` como decimal.

== Convertir entre tipos

De `int` a `double` Java convierte solo, porque no se pierde nada. Al revés no quiere, y hace bien:

#codigo("variables-conversion", ```java
public class Convertir {
    public static void main(String[] args) {
        double exacto = 3.99;
        int cortado = (int) exacto;
        System.out.println(cortado);
        int suma = 7;
        System.out.println((double) suma / 2);
    }
}
```, ejecutable: true, salida: "3\n3.5")

Escribir `(int)` delante es decirle a Java: «ya sé que se pierde algo, hazlo». Fíjate en que *corta*, no redondea: 3.99 pasa a ser 3.

#reto("variables-perdida", "predecir", "¿Compila?", codigo: ```java
public class Fiebre {
    public static void main(String[] args) {
        double temperatura = 37.8;
        int redondeada = temperatura;
        System.out.println(redondeada);
    }
}
```, respuesta: (compila: false), explicacion: "Java no guarda un `double` en un `int` por su cuenta, porque perdería los decimales. Dice `possible lossy conversion from double to int`. Si de verdad quieres cortarlos, escribe `(int) temperatura`.", pistas: ("¿Cabe todo lo que hay en la primera caja dentro de la segunda?",))

#ojo[Los `double` guardan los decimales de forma *aproximada*: `0.1 + 0.2` da `0.30000000000000004`. Para medir va bien. Para el dinero, cuenta céntimos con un `int`: 12,50 € son 1250.]

== Que hable quien usa el programa

Para leer del teclado se usa un `Scanner`. Todavía no podemos explicar cada palabra, así que por ahora tómalo como una receta: una línea arriba del todo y otra dentro de `main`.

#codigo("variables-teclado", ```java
import java.util.Scanner;

public class Saludo {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        System.out.print("¿Cómo te llamas? ");
        String nombre = teclado.nextLine();
        System.out.print("¿Cuántos años tienes? ");
        int edad = teclado.nextInt();
        System.out.println(nombre + ", el año que viene cumples " + (edad + 1));
    }
}
```, ejecutable: true, entrada: "Lola\n67\n")

`nextLine()` lee una línea de texto, `nextInt()` un entero y `nextDouble()` un número con decimales. Cuando lo ejecutes aparecerá una casilla para escribir: el programa se queda esperándote.

#dialogo(
  ("baby", "contento", [Tres notas: 7, 8 y 8. La media es 7. He hecho el programa yo solito.]),
  ("rust", "duda", [¿Siete? Suman 23.]),
  ("baby", [Y 23 entre 3 son 7. Lo dice Java.]),
  ("rust", "serio", [Java dice que en 23 caben siete treses _enteros_. Los decimales los has tirado tú, hijo, al dividir dos `int`.]),
  ("baby", "duda", [¿Y puedo recuperarlos?]),
  ("rust", [Divide entre `3.0`. Y busca los míos, que perdí un tornillo haciendo lo mismo.]),
)

#ejercicio("variables-pasos", "Media de pasos",
  enunciado: "El programa ya tiene los pasos de tres días. Calcula la media con decimales y escribe exactamente:\nMedia: 6666.666666666667 pasos\nTienes que declarar una variable para la suma y otra para la media.",
  pistas: ("La suma de tres enteros es un entero.", "Entero entre entero da entero: haz que uno de los dos sea decimal."))

#ejercicio("variables-tiempo", "Minutos a horas",
  enunciado: "Una sesión dura 135 minutos y la pantalla tiene que decir «2 h 15 min». Completa el programa para que calcule las horas y los minutos a partir de la variable `total`. Después cambia `total` y mira si sigue funcionando.",
  pistas: ("¿Cuántas horas enteras caben en 135 minutos? Usa la división entera, que aquí te viene bien.", "Los minutos que sobran son el resto: `%`."))

#pide-ia([«¿Por qué `7 / 2` da 3 en Java?». Y luego comprueba su respuesta con un ejemplo tuyo en el editor.], [Que elija los tipos o los nombres por ti. Es una decisión pequeña, pero ya es diseño.])

#resumen[
  - Una variable tiene nombre, tipo y valor. `=` guarda lo de la derecha en la izquierda.
  - `int` cuenta, `double` mide, `boolean` responde sí o no y `String` es texto.
  - Entero entre entero da entero. `(double)` lo evita; `(int)` corta los decimales.
  - `+` suma números y pega textos. Con la duda, paréntesis.
]
