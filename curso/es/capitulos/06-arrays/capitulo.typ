// =============================================================================
// dbv-java-course — Capítulo 06
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("arrays", "Muchos datos: arrays y matrices", numero: 6, bloque: "Bloque 1. Programar desde cero", ensena: ("arrays", "for-each"), necesita: ("for", "metodos", "return", "if"), adelanta: ("import",))

Has medido tu pulso cada mañana durante una semana. ¿Siete variables, `pulso1`, `pulso2`…? ¿Y si es un año? Un *array* guarda muchos valores del *mismo tipo* bajo un solo nombre.

#codigo("arrays-primero", ```java
public class Pulso {
    public static void main(String[] args) {
        int[] pulsos = {62, 71, 58, 66};
        System.out.println(pulsos[0]);
        System.out.println(pulsos[3]);
        pulsos[1] = 69;
        System.out.println(pulsos[1]);
        System.out.println(pulsos.length);
    }
}
```, ejecutable: true, salida: "62\n66\n69\n4")

- `int[]` se lee «array de enteros».
- Cada hueco tiene un número, su *índice*, y se empieza a contar en *cero*.
- `pulsos.length` es el número de huecos. El último índice es siempre `length - 1`.

#diagrama("arrays-d1", "Un array por dentro", (
  (leyenda: "La variable pulsos guarda la dirección @1, donde está el array con cuatro huecos, del 0 al 3: 62, 71, 58 y 66.", stack: ((titulo: "main"), ("pulsos", "@1")), heap: ((dir: "@1", clase: "int[4]", campos: (("[0]", "62"), ("[1]", "71"), ("[2]", "58"), ("[3]", "66"))),)),
  (leyenda: "Tras pulsos[1] = 69 cambia solo ese hueco.", stack: ((titulo: "main"), ("pulsos", "@1")), heap: ((dir: "@1", clase: "int[4]", campos: (("[0]", "62"), ("[1]", "69", "cambia"), ("[2]", "58"), ("[3]", "66"))),)),
))

La flecha del dibujo es importante: la variable no contiene el array, contiene *dónde está*. En el capítulo 10 veremos qué consecuencias tiene. Son unas cuantas.

Si aún no conoces los valores, se crea con un tamaño y Java lo rellena con ceros (o `false`, o `null` si son textos): `int[] pasos = new int[7];`.

== Salirse del array

#codigo("arrays-fuera", ```java
public class Fuera {
    public static void main(String[] args) {
        int[] pulsos = {62, 71, 58, 66};
        System.out.println("Voy a leer el cuarto");
        System.out.println(pulsos[4]);
    }
}
```, ejecutable: true, falla: true, salida: "Voy a leer el cuarto")

Este programa *compila* y se para al ejecutarse, con `ArrayIndexOutOfBoundsException: Index 4 out of bounds for length 4`. En cristiano: has pedido el índice 4 en un array de 4 huecos, que van del 0 al 3. La línea exacta aparece en el mensaje.

== Recorrerlo

#codigo("arrays-recorrer", ```java
public class Recorrer {
    public static void main(String[] args) {
        int[] pulsos = {62, 71, 58, 66};
        for (int i = 0; i < pulsos.length; i++) {
            System.out.println("Día " + (i + 1) + ": " + pulsos[i]);
        }
        int suma = 0;
        for (int pulso : pulsos) {
            suma += pulso;
        }
        System.out.println("Media: " + (double) suma / pulsos.length);
    }
}
```, ejecutable: true, salida: "Día 1: 62\nDía 2: 71\nDía 3: 58\nDía 4: 66\nMedia: 64.25")

El segundo bucle es un *for-each* y se lee «para cada `pulso` de `pulsos`». No hay índice, así que no te puedes salir. Úsalo siempre que solo quieras leer los valores. Vuelve al `for` con índice si necesitas la posición o vas a cambiar el contenido.

#reto("arrays-foreach", "predecir", "Alguien quiere poner todos los precios a cero. ¿Qué escribe?", codigo: ```java
public class Rebajas {
    public static void main(String[] args) {
        int[] precios = {5, 8};
        for (int p : precios) {
            p = 0;
        }
        System.out.println(precios[0] + " y " + precios[1]);
    }
}
```, respuesta: (imprime: "5 y 8"), explicacion: "En cada vuelta, `p` es una copia del valor. Cambiar la copia no cambia el array. Para modificarlo hace falta el índice: `precios[i] = 0`.", pistas: ("¿`p` es el hueco del array o una variable aparte?",))

== Las recetas de siempre

Contar, acumular y buscar el mayor funcionan igual que en el capítulo 4. Este busca el mínimo:

#codigo("arrays-minimo", ```java
public class Minimo {
    public static void main(String[] args) {
        double[] heladas = {-1.5, 3.0, -4.2, 0.0};
        System.out.println(minimo(heladas));
    }

    static double minimo(double[] valores) {
        double menor = valores[0];
        for (double v : valores) {
            if (v < menor) {
                menor = v;
            }
        }
        return menor;
    }
}
```, ejecutable: true, salida: "-4.2")

Fíjate en el comienzo: `menor` empieza valiendo *el primer elemento*. Es muy tentador empezar en 0. Vamos a ver qué pasa.

#reto("arrays-fias", "fias", "Le pides a una IA un método que devuelva la temperatura más alta de una lista. Te da este, con una prueba que pasa. ¿Te fías?",
  lineas: (4, 4),
  arreglos: (
    (texto: "        double maxima = -100;", porque: "Mejora, pero sigue siendo inventarse un valor. Con un sensor de nitrógeno líquido, a -196 grados, vuelve a fallar."),
    (texto: "        double maxima = valores.length;", porque: "El número de lecturas no tiene nada que ver con las temperaturas."),
    (texto: "        double maxima = valores[0];", bien: true, porque: "El mejor hasta ahora es el primero que miras: un valor de verdad, no uno inventado."),
  ),
  pistas: ("Todas las lecturas de la prueba son positivas. ¿Y si es enero en Sierra Nevada?",),
  explicacion: "Empezaba en 0 y ninguna temperatura bajo cero supera al 0: con un día entero de heladas respondía 0, una temperatura que nadie había medido. Empezando por el primer elemento, la respuesta siempre es uno de los datos.")

#reto("arrays-explicar", "explicar", "Los métodos de máximo y mínimo leen `valores[0]` al empezar. ¿Qué pasa si les llega un array vacío? ¿Quién debería decidir qué hacer en ese caso?",
  pistas: ("¿Qué índices tiene un array de tamaño 0?",),
  explicacion: "Un array vacío no tiene hueco 0, así que el programa se para con `ArrayIndexOutOfBoundsException`. No existe el máximo de nada: devolver 0 sería inventarse un dato. Lo decide quien conoce el problema: comprobar antes si hay lecturas, avisar… En el capítulo 19 verás una forma de decir claramente «esto no se puede hacer».")

== Pasarlo a un método

En el ejemplo del mínimo, el método recibe el array entero. Ojo: lo que se copia es *la dirección*, no los datos. Si el método cambia un hueco, cambia el array de quien lo llamó:

#codigo("arrays-metodo", ```java
public class Repartir {
    public static void main(String[] args) {
        int[] raciones = {2, 3, 1};
        doblar(raciones);
        System.out.println(raciones[0] + ", " + raciones[1] + ", " + raciones[2]);
    }

    static void doblar(int[] cantidades) {
        for (int i = 0; i < cantidades.length; i++) {
            cantidades[i] *= 2;
        }
    }
}
```, ejecutable: true, salida: "4, 6, 2")

Compáralo con `sumarCinco`, del capítulo 5: allí el cambio no salía. La diferencia está en la flecha del dibujo.

== Ayudas que ya existen

Java trae la clase `Arrays` con lo que más se necesita. Para usarla hay que pedirla arriba con `import`:

#codigo("arrays-utiles", ```java
import java.util.Arrays;

public class Utiles {
    public static void main(String[] args) {
        int[] turnos = {30, 12, 25};
        System.out.println(turnos.length + " turnos: " + Arrays.toString(turnos));
        Arrays.sort(turnos);
        System.out.println("En orden: " + Arrays.toString(turnos));
        int[] mas = Arrays.copyOf(turnos, 5);
        System.out.println("Con sitio para más: " + Arrays.toString(mas));
        int[] otro = {12, 25, 30};
        System.out.println(Arrays.equals(turnos, otro));
    }
}
```, ejecutable: true, salida: "3 turnos: [30, 12, 25]\nEn orden: [12, 25, 30]\nCon sitio para más: [12, 25, 30, 0, 0]\ntrue")

Sin `Arrays.toString`, escribir un array da algo como `[I@1b6d3586`: la clase y un número, no los datos. Y dos arrays se comparan con `Arrays.equals`, no con `==`.

El tamaño de un array *no se puede cambiar*. `copyOf` crea uno nuevo, más grande, y copia lo que había. Si vas a añadir y quitar a menudo, en el capítulo 12 conocerás algo más cómodo: las listas.

== Tablas: arrays de arrays

Una *matriz* es un array en el que cada hueco es otro array. El primer índice es la fila y el segundo, la columna:

#codigo("arrays-matriz", ```java
public class Medicacion {
    public static void main(String[] args) {
        int[][] tomas = {
            {1, 0, 1},
            {0, 2, 0}
        };
        System.out.println("Fila 1, columna 1: " + tomas[1][1]);
        for (int[] dia : tomas) {
            int total = 0;
            for (int pastillas : dia) {
                total += pastillas;
            }
            System.out.println("Pastillas del día: " + total);
        }
    }
}
```, ejecutable: true, salida: "Fila 1, columna 1: 2\nPastillas del día: 2\nPastillas del día: 2")

`tomas.length` es el número de filas y `tomas[0].length`, el de columnas de la primera. Cada fila puede tener un tamaño distinto.

#dialogo(
  ("baby", [Papá, ¿por qué los arrays empiezan en cero? Nadie cuenta así.]),
  ("rust", [Porque el índice no es el puesto: es cuántos pasos hay que dar desde el principio. Para el primero, ninguno.]),
  ("baby", "duda", [Entonces soy tu hijo número cero.]),
  ("rust", "contento", [Eres mi hijo en el índice cero de un array de tamaño uno.]),
  ("baby", "contento", [O sea, el primero, el último y el mejor. Lo dice el array.]),
)

#ejercicio("arrays-riego", "El huerto con sed",
  enunciado: "Un sensor mide la humedad de cada planta (de 0 a 100). Completa la clase `Huerto`:\n- `secas(humedades, limite)`: cuántas están *por debajo* del límite.\n- `primeraSeca(humedades, limite)`: el índice de la primera por debajo del límite, o -1 si no hay ninguna.\n- `regar(humedades, cantidad)`: suma la cantidad a todas, sin que ninguna pase de 100.",
  pistas: ("Para `secas` no necesitas la posición; para las otras dos, sí.", "En `primeraSeca`, en cuanto la encuentras puedes devolver el índice.", "Si el resultado pasa de 100, se queda en 100."))

#ejercicio("arrays-cine", "Butacas juntas",
  enunciado: "En una sala, cada fila es un array de `boolean`: `true` significa ocupada. Escribe:\n- `libres(sala)`: cuántas butacas libres hay en toda la sala.\n- `hayDosJuntas(fila)`: si en esa fila hay dos butacas libres seguidas.",
  pistas: ("Para la sala entera, un bucle dentro de otro.", "En `hayDosJuntas` se comparan la butaca `i` y la `i + 1`. ¿Cuál es entonces el último valor de `i`?"))

#pide-ia([«Dame cinco arrays con los que probar este método, incluidos los raros». Piensa si salen el vacío, el de un solo elemento, los negativos y los repetidos.], [Darlo por bueno porque funciona con tres números positivos.])

#resumen[
  - Un array guarda muchos valores del mismo tipo. Índices del 0 al `length - 1`.
  - `for-each` para leer; `for` con índice para cambiar o saber la posición.
  - Para buscar el mayor o el menor se empieza por el primer elemento, no por 0.
  - La variable guarda dónde está el array: un método puede cambiar su contenido.
]
