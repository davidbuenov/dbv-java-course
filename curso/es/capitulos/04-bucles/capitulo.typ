// =============================================================================
// dbv-java-course — Capítulo 04
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("bucles", "Repetir: bucles", numero: 4, bloque: "Bloque 1. Programar desde cero", ensena: ("while", "for", "break"), necesita: ("if", "variables", "operadores"), adelanta: ("import", "metodos", "return", "pruebas"))

Un ordenador no se aburre. Puede hacer lo mismo un millón de veces sin protestar, y ahí es donde de verdad ayuda. Repetir se hace con un *bucle*.

== Mientras se cumpla: while

#codigo("bucles-while", ```java
public class Hucha {
    public static void main(String[] args) {
        int ahorrado = 0;
        int semanas = 0;
        while (ahorrado < 100) {
            ahorrado += 15;
            semanas++;
        }
        System.out.println("Tardas " + semanas + " semanas y tienes " + ahorrado + " euros");
    }
}
```, ejecutable: true, salida: "Tardas 7 semanas y tienes 105 euros")

`while` pregunta *antes* de cada vuelta. Si la condición es verdadera, ejecuta el bloque y vuelve a preguntar. Cuando es falsa, sigue adelante. Úsalo cuando no sabes de antemano cuántas vueltas harán falta.

Todo bucle necesita tres cosas, y si falla una, falla el bucle:

+ *Un comienzo*: las variables con su primer valor.
+ *Una pregunta*: la condición para seguir.
+ *Un paso*: algo que cambie en cada vuelta y acerque al final.

#ojo[Si olvidas el paso, la condición será verdadera para siempre: es un *bucle infinito*. No rompe nada. Pulsa «Detener», busca qué debería cambiar en cada vuelta y sigue.]

== Seguirlo con el dedo

Para entender un bucle, haz una tabla con el valor de cada variable en cada vuelta. Con la hucha:

#table(
  columns: (1fr, 1fr, 1fr, 1fr),
  table.header([Vuelta], [`ahorrado` al entrar], [`ahorrado` al salir], [`semanas`]),
  [1], [0], [15], [1], [2], [15], [30], [2], [3], [30], [45], [3], [4], [45], [60], [4], [5], [60], [75], [5], [6], [75], [90], [6], [7], [90], [105], [7],
)

Eso mismo hace un *depurador*, una herramienta que tienen Eclipse y otros entornos: para el programa en la línea que le digas y te deja avanzar paso a paso viendo cuánto vale cada variable. Cuando trabajes en Eclipse, haz doble clic a la izquierda de una línea para poner un punto de parada y arranca con el botón del bicho. En esta aplicación no hay depurador: usa la tabla o un `println` dentro del bucle, que enseña lo mismo.

== Contar: for

Cuando sí sabes cuántas veces, `for` junta las tres cosas en una línea:

#codigo("bucles-for", ```java
public class Subida {
    public static void main(String[] args) {
        for (int piso = 1; piso <= 4; piso++) {
            System.out.println("Piso " + piso);
        }
        System.out.println("Azotea");
    }
}
```, ejecutable: true, salida: "Piso 1\nPiso 2\nPiso 3\nPiso 4\nAzotea")

`int piso = 1` se hace una vez, al empezar. `piso <= 4` se pregunta antes de cada vuelta. `piso++` se hace al terminar cada una. La variable `piso` solo existe dentro del bucle.

Verás a menudo que se empieza en 0 y se usa `<`: `for (int i = 0; i < 4; i++)` también da cuatro vueltas (0, 1, 2 y 3). Es la forma habitual, y en el capítulo 6 verás lo cómoda que resulta.

#reto("bucles-vueltas", "predecir", "¿Qué escribe?", codigo: ```java
public class Escalera {
    public static void main(String[] args) {
        int total = 0;
        for (int i = 0; i < 5; i += 2) {
            total += i;
            System.out.println(i + " -> " + total);
        }
    }
}
```, respuesta: (imprime: "0 -> 0\n2 -> 2\n4 -> 6"), explicacion: "`i` va de dos en dos: 0, 2 y 4. Cuando llega a 6 ya no es menor que 5 y el bucle termina. `total` acumula: 0, después 2 y después 6.", pistas: ("El paso es `i += 2`, no `i++`.", "Haz la tabla: una columna para `i` y otra para `total`."))

== Tres recetas que se repiten

Casi todos los bucles de los primeros meses son una de estas tres ideas:

- *Contar*: un contador que empieza en 0 y sube solo cuando se cumple algo.
- *Acumular*: una suma que empieza en 0 y crece en cada vuelta.
- *Buscar el mayor (o el menor)*: una variable con el mejor hasta ahora, que se cambia cuando aparece otro mejor.

#codigo("bucles-recetas", ```java
public class Recetas {
    public static void main(String[] args) {
        int pares = 0;
        int suma = 0;
        for (int n = 1; n <= 10; n++) {
            suma += n;
            if (n % 2 == 0) {
                pares++;
            }
        }
        System.out.println("Suma: " + suma);
        System.out.println("Pares: " + pares);
    }
}
```, ejecutable: true, salida: "Suma: 55\nPares: 5")

== Al menos una vez: do-while

`do … while` pregunta al *final*, así que el bloque se ejecuta como mínimo una vez. Viene bien para pedir un dato hasta que sea válido:

#codigo("bucles-do", ```java
import java.util.Scanner;

public class Dolor {
    public static void main(String[] args) {
        Scanner teclado = new Scanner(System.in);
        int nivel;
        do {
            System.out.print("Del 0 al 10, ¿cuánto te duele? ");
            nivel = teclado.nextInt();
        } while (nivel < 0 || nivel > 10);
        System.out.println("Apuntado: " + nivel);
    }
}
```, ejecutable: true, entrada: "14\n-3\n6\n")

== Salir antes: break y continue

`break` abandona el bucle. `continue` se salta lo que queda de esta vuelta y pasa a la siguiente.

#codigo("bucles-break", ```java
public class Escalon {
    public static void main(String[] args) {
        for (int i = 1; i <= 10; i++) {
            if (i == 3) {
                continue;
            }
            if (i == 6) {
                break;
            }
            System.out.println(i);
        }
    }
}
```, ejecutable: true, salida: "1\n2\n4\n5")

Úsalos con moderación. Si la condición del bucle puede decir cuándo se acaba, es mejor que lo diga ella: quien lee se entera desde la primera línea.

== Un bucle dentro de otro

#codigo("bucles-anidados", ```java
public class Tableta {
    public static void main(String[] args) {
        for (int fila = 1; fila <= 3; fila++) {
            for (int onza = 1; onza <= 5; onza++) {
                System.out.print("# ");
            }
            System.out.println();
        }
    }
}
```, ejecutable: true, salida: "# # # # # \n# # # # # \n# # # # # ")

Por cada vuelta del de fuera, el de dentro da *todas* las suyas: 3 × 5 = 15 onzas. El `println()` vacío solo salta de línea, al acabar cada fila.

#dialogo(
  ("baby", "contento", [He programado una cuenta atrás para el cohete: 3, 2, 1… y no para. Va por el menos cuatro mil.]),
  ("rust", [Enséñame el bucle.]),
  ("baby", [`while (n != 0) { n = n - 2; }`. Empieza en 3.]),
  ("rust", "duda", [3, 1, menos 1… ¿Cuándo vale cero?]),
  ("baby", "susto", [Uy. Se lo salta.]),
  ("rust", "serio", [Con `n > 0` habría parado. Pregunta siempre algo que el bucle no pueda esquivar.]),
)

== Uno de más, uno de menos

El fallo clásico de los bucles es dar una vuelta de más o de menos. Se combate igual que en los `if`: mira la primera vuelta, la última y qué pasa si no hay ninguna.

#reto("bucles-fias", "fias", "Una botella de 500 ml se rellena con vasos de 200 ml. Le pides a una IA cuántos vasos *enteros* hacen falta para llenarla (aunque el último rebose). Te da esto y dice que lo ha probado. Mira solo el bucle: lo de alrededor (`static int…`, `return`) llega en el capítulo siguiente. ¿Te fías?",
  lineas: (6, 6),
  arreglos: (
    (texto: "        while (litros != capacidad) {", porque: "Si la capacidad no es múltiplo del vaso, nunca son iguales: el bucle no termina. Con 500 y 200 se queda dando vueltas."),
    (texto: "        while (litros < capacidad) {", bien: true, porque: "Mientras falte agua, otro vaso. Cuando está justo llena, ya no hace falta más."),
    (texto: "        while (litros < capacidad - 1) {", porque: "Con números redondos lo disimula, pero con una botella de 201 ml y vasos de 200 se queda corto."),
  ),
  pistas: ("Prueba con una botella de 400 ml: ¿cuántos vasos de 200 son?", "¿Qué pasa en la vuelta en la que la botella ya está justo llena?"),
  explicacion: "Con `<=` se echa otro vaso cuando la botella ya está justo llena. Con 500 ml no se nota, porque se pasa de 400 a 600. Con 400 ml da 3 en lugar de 2. Era un fallo de borde escondido en la condición del bucle.")

#ejercicio("bucles-tabla", "La tabla de multiplicar",
  enunciado: "El programa lee un número y escribe su tabla del 1 al 10, con este formato:\n7 x 1 = 7\n7 x 2 = 14\n…\n7 x 10 = 70",
  pistas: ("Diez vueltas: ¿`while` o `for`?", "Dentro del bucle, una sola línea que pegue el número, « x », el contador, « = » y el producto."))

#ejercicio("bucles-goteo", "El gotero",
  enunciado: "Un gotero tiene cierta cantidad de suero (en ml) y baja lo mismo cada hora. Lee las dos cantidades y escribe cuántas horas *completas* pasan hasta que queden menos de 50 ml, que es cuando hay que avisar.\nCon 500 ml y 125 ml por hora son 4 horas: 375, 250, 125 y 0.\nSi al empezar ya quedan menos de 50, son 0 horas.",
  pistas: ("No sabes cuántas vueltas serán: `while`.", "Se sigue mientras queden 50 o más.", "En cada vuelta cambian dos cosas: el suero que queda y las horas."))

#pide-ia([Que te haga una tabla con los valores de un bucle, vuelta a vuelta. Compruébala con un `println`: a veces se equivoca contando.], [Fiarte de un bucle suyo sin mirar la primera y la última vuelta.])

#resumen[
  - `while` si no sabes cuántas vueltas; `for` si las cuentas; `do-while` si hay al menos una.
  - Comienzo, pregunta y paso. Sin paso no hay final.
  - Contar, acumular y buscar el mayor resuelven casi todo.
  - Revisa siempre la primera vuelta, la última y el caso de ninguna.
]
