// =============================================================================
// dbv-java-course — Capítulo 03
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("decisiones", "Decidir: if y switch", numero: 3, bloque: "Bloque 1. Programar desde cero", ensena: ("if", "logicos", "switch", "ternario"), necesita: ("variables", "operadores", "teclado"), adelanta: ("import", "break"))

Hasta ahora el programa hacía siempre lo mismo. Con `if` puede elegir.

#codigo("decisiones-if", ```java
public class Termometro {
    public static void main(String[] args) {
        double temperatura = 38.2;
        if (temperatura >= 38) {
            System.out.println("Tienes fiebre");
        } else {
            System.out.println("Todo normal");
        }
        System.out.println("Bebe agua");
    }
}
```, ejecutable: true, salida: "Tienes fiebre\nBebe agua")

Se lee casi como una frase: *si* la temperatura es mayor o igual que 38, haz lo de las primeras llaves; *si no*, lo de las segundas. Lo que viene después de las llaves se hace siempre.

La parte de `else` es opcional. Si no hay nada que hacer en ese caso, no se pone.

== Preguntas que se responden con sí o no

Lo que va entre paréntesis es una *condición*: algo que vale `true` o `false`.

#table(
  columns: (1fr, 1fr),
  table.header([Se escribe], [Se lee]),
  [`a < b`, `a > b`], [menor que, mayor que],
  [`a <= b`, `a >= b`], [menor o igual, mayor o igual],
  [`a == b`], [igual a (*dos* signos)],
  [`a != b`], [distinto de],
)

Un `=` guarda; dos `==` preguntan. Es la confusión más repetida del mundo, y por suerte Java casi siempre la detecta:

#reto("decisiones-igual", "senalar", "¿Qué línea rechaza el compilador?", codigo: ```java
public class Puerta {
    public static void main(String[] args) {
        int codigo = 1234;
        if (codigo = 1234) {
            System.out.println("Abierta");
        }
    }
}
```, respuesta: (linea: 4), explicacion: "En la línea 4 hay un solo `=`: guarda 1234 en `codigo` y entonces la condición sería un `int`. Java responde `int cannot be converted to boolean`. Con `==` pregunta si son iguales.", pistas: ("Busca el sitio en el que se quería preguntar y se está guardando.",))

#ojo[Para comparar *textos* no uses `==`. Se escribe `nombre.equals("Lola")`. El motivo se explica en el capítulo 10; de momento, quédate con la costumbre.]

== Varias posibilidades

Con `else if` se encadenan preguntas. Java las prueba *en orden* y se queda con la primera que se cumple. Las demás ni las mira.

#codigo("decisiones-cadena", ```java
public class Aire {
    public static void main(String[] args) {
        int calidad = 72;
        if (calidad <= 50) {
            System.out.println("Aire bueno");
        } else if (calidad <= 100) {
            System.out.println("Aire aceptable");
        } else {
            System.out.println("Mejor quédate en casa");
        }
    }
}
```, ejecutable: true, salida: "Aire aceptable")

#reto("decisiones-orden", "predecir", "Cuidado con el orden. ¿Qué escribe?", codigo: ```java
public class Descuento {
    public static void main(String[] args) {
        int puntos = 500;
        if (puntos >= 100) {
            System.out.println("Descuento del 5 %");
        } else if (puntos >= 400) {
            System.out.println("Descuento del 20 %");
        } else {
            System.out.println("Sin descuento");
        }
    }
}
```, respuesta: (imprime: "Descuento del 5 %"), explicacion: "500 ya cumple la primera condición, así que las demás no se miran. Nadie podrá llegar nunca al 20 %. Cuando los tramos se solapan, empieza por el más exigente.", pistas: ("¿Cuál es la primera pregunta a la que 500 responde que sí?",))

== Juntar condiciones

- `&&` es «y»: se tienen que cumplir las dos.
- `||` es «o»: basta con una (o las dos).
- `!` es «no»: da la vuelta.

#codigo("decisiones-logicos", ```java
public class Prestamo {
    public static void main(String[] args) {
        boolean esSocia = true;
        int prestadas = 1;
        if (esSocia && prestadas < 2) {
            System.out.println("Puede llevarse la silla");
        }
        int dia = 6;
        boolean finDeSemana = dia == 6 || dia == 7;
        if (!finDeSemana) {
            System.out.println("Abierto");
        } else {
            System.out.println("Cerrado");
        }
    }
}
```, ejecutable: true, salida: "Puede llevarse la silla\nCerrado")

Mira `finDeSemana`: el resultado de una condición se puede guardar en un `boolean`. Con un buen nombre, el `if` se entiende sin pensar.

#ojo[En matemáticas escribirías 18 ≤ edad ≤ 65. En Java hay que decirlo entero: `edad >= 18 && edad <= 65`.]

Java es práctico: si la primera parte de un `&&` es falsa, ni mira la segunda. Eso permite escribir cosas como `personas != 0 && total / personas > 10`, que nunca divide entre cero.

== Elegir entre valores concretos: switch

Cuando comparas *la misma variable* con varios valores exactos, `switch` queda más claro que una fila de `else if`:

#codigo("decisiones-switch", ```java
public class Agenda {
    public static void main(String[] args) {
        int dia = 3;
        String plan = switch (dia) {
            case 1, 3, 5 -> "Piscina";
            case 2, 4 -> "Paseo";
            case 6, 7 -> "Descanso";
            default -> "Ese día no existe";
        };
        System.out.println(plan);
    }
}
```, ejecutable: true, salida: "Piscina")

Cada `case` lleva uno o varios valores y, detrás de la flecha, el resultado. `default` recoge todo lo que no encaja. Observa el `;` del final: el `switch` entero es un valor que se guarda en `plan`.

También puede ejecutar instrucciones en vez de dar un valor:

#codigo("decisiones-switch-acciones", ```java
public class Boton {
    public static void main(String[] args) {
        char tecla = 'p';
        switch (tecla) {
            case 'e' -> System.out.println("Empezar");
            case 'p' -> {
                System.out.println("Pausa");
                System.out.println("Pulsa e para seguir");
            }
            default -> System.out.println("Tecla desconocida");
        }
    }
}
```, ejecutable: true, salida: "Pausa\nPulsa e para seguir")

=== La forma antigua, que te vas a encontrar

En mucho código verás `case 1:` con dos puntos y un `break;` al final de cada caso. Si falta un `break`, Java *sigue con el caso siguiente* aunque no coincida:

#reto("decisiones-break", "predecir", "Un `switch` a la antigua, con un olvido. ¿Qué escribe?", codigo: ```java
public class Alerta {
    public static void main(String[] args) {
        int nivel = 2;
        switch (nivel) {
            case 1:
                System.out.println("Verde");
                break;
            case 2:
                System.out.println("Amarillo");
            case 3:
                System.out.println("Rojo");
                break;
            default:
                System.out.println("Apagado");
        }
    }
}
```, respuesta: (imprime: "Amarillo\nRojo"), explicacion: "Al caso 2 le falta su `break;`, así que Java cae al caso 3 y escribe también «Rojo». Con las flechas esto no puede pasar, y por eso son la forma recomendada.", pistas: ("¿Dónde está el primer `break` después de «Amarillo»?",))

== Una elección en una línea

Para elegir entre dos valores existe un atajo: `condición ? siSeCumple : siNo`.

#codigo("decisiones-ternario", ```java
public class Plazas {
    public static void main(String[] args) {
        int plazas = 1;
        String texto = plazas == 1 ? "plaza" : "plazas";
        System.out.println("Queda " + plazas + " " + texto);
    }
}
```, ejecutable: true, salida: "Queda 1 plaza")

Va bien para cosas así de cortas. Si tienes que pararte a leerlo, vuelve al `if`.

== Los bordes, otra vez

¿Te acuerdas de la sala de escape? «A partir de», «hasta», «más de», «como mínimo»… Cada `if` tiene un borde, y ahí es donde se cuelan los fallos. Para cada condición prueba *tres valores*: el de justo antes, el del borde y el de justo después.

#dialogo(
  ("baby", "contento", [La atracción es para quien mide más de 120. He puesto `altura > 120`. Perfecto.]),
  ("rust", [¿Qué dice el cartel?]),
  ("baby", [«Altura mínima: 120».]),
  ("rust", "duda", [Entonces, ¿quien mide 120 justos sube?]),
  ("baby", "susto", [… ¡Yo mido 120 justos!]),
  ("rust", "contento", [Mira qué interés te ha entrado ahora por los bordes.]),
)

#ejercicio("decisiones-farmacia", "La nevera de las vacunas",
  enunciado: "Una nevera de vacunas tiene que estar entre 2 y 8 grados, los dos incluidos. El programa lee la temperatura del teclado y escribe:\n- «Demasiado fría» si está por debajo,\n- «Correcta» si está en el intervalo,\n- «Demasiado caliente» si está por encima.\nLa lectura ya está hecha.",
  pistas: ("Tres posibilidades: `if`, `else if` y `else`.", "Los bordes 2 y 8 son correctos: ¿va `<` o `<=`?", "Si ya has descartado las frías, en el `else if` no hace falta volver a preguntar por el 2."))

#ejercicio("decisiones-bisiesto", "¿Es bisiesto?",
  enunciado: "Un año es bisiesto si es divisible entre 4, salvo que sea divisible entre 100. Pero si es divisible entre 400, sí lo es. Lee el año y escribe «Bisiesto» o «Normal».\nPiensa antes qué debería salir con 2024, 2023, 1900 y 2000.",
  pistas: ("`anio % 4 == 0` pregunta si es divisible entre 4.", "Son dos caminos para ser bisiesto, unidos por un «o»: divisible entre 400, o bien entre 4 y no entre 100."))

#pide-ia([Que te proponga valores para probar tu condición. Decide tú antes qué tiene que salir con cada uno.], [Aceptar un `if` suyo sin haber probado los bordes.])

#resumen[
  - `if` elige según una condición; con `else if` gana la primera que se cumple.
  - `=` guarda y `==` pregunta. Los textos se comparan con `equals`.
  - `&&` es «y», `||` es «o» y `!` es «no».
  - `switch` con flechas, para valores exactos de una misma variable.
  - En cada condición prueba antes del borde, el borde y después.
]
