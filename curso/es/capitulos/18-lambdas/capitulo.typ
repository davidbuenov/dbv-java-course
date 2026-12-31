// =============================================================================
// dbv-java-course — Capítulo 18
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("lambdas", "Pasar comportamiento: de la interfaz a la lambda", numero: 18, bloque: "Bloque 3. Herencia e interfaces", ensena: ("lambdas",), necesita: ("interfaces", "listas"))

Lola quiere tres listados: los materiales libres, los que pesan más de 10 kilos y las muletas. Escribes tres métodos. Se parecen tanto que da vergüenza: recorren la lista, preguntan algo y guardan los que cumplen. *Solo cambia la pregunta.*

A un método le puedes pasar un número o un objeto. ¿Y si le pudieras pasar una *pregunta*?

== Una pregunta es un objeto

Con una interfaz, sí:

#codigo("lambdas-filtro", ```java
// Filtro.java
public interface Filtro {
    boolean cumple(Material m);
}
// PesaMasDe.java
public class PesaMasDe implements Filtro {
    private final double kilos;

    public PesaMasDe(double kilos) {
        this.kilos = kilos;
    }

    @Override
    public boolean cumple(Material m) {
        return m.peso() > kilos;
    }
}
// Material.java
public record Material(String codigo, double peso, boolean libre) {
}
// Main.java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> almacen = List.of(
            new Material("S-07", 14.5, false),
            new Material("M-02", 0.8, true),
            new Material("S-09", 13.0, true));
        for (Material m : filtrar(almacen, new PesaMasDe(10))) {
            System.out.println(m.codigo());
        }
    }

    static List<Material> filtrar(List<Material> todos, Filtro filtro) {
        List<Material> elegidos = new ArrayList<>();
        for (Material m : todos) {
            if (filtro.cumple(m)) {
                elegidos.add(m);
            }
        }
        return elegidos;
    }
}
```, ejecutable: true, salida: "S-07\nS-09")

`filtrar` se escribe una vez y no se vuelve a tocar. Cada pregunta nueva es una clase nueva que cumple el contrato `Filtro`. Esta idea se llama *abstracción funcional*, y ese no tener que tocar lo que ya funciona es el *principio abierto/cerrado*: abierto a añadir, cerrado a modificar.

Tiene una pega: una clase entera, con su fichero, para decir «pesa más de 10».

== La lambda: la pregunta y nada más

Quita todo lo que Java ya puede deducir. La interfaz tiene *un solo método*, así que el nombre sobra. El tipo del parámetro también se sabe. Queda esto:

```java
m -> m.peso() > 10
```

«Dado un `m`, si pesa más de 10». Eso es una *lambda*: un objeto que cumple una interfaz de un solo método, escrito en el sitio donde hace falta.

#codigo("lambdas-lambda", ```java
// Filtro.java
public interface Filtro {
    boolean cumple(Material m);
}
// Material.java
public record Material(String codigo, double peso, boolean libre) {
}
// Main.java
import java.util.ArrayList;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> almacen = List.of(
            new Material("S-07", 14.5, false),
            new Material("M-02", 0.8, true),
            new Material("S-09", 13.0, true));
        System.out.println(filtrar(almacen, m -> m.libre()).size());
        System.out.println(filtrar(almacen, m -> m.peso() > 10).size());
        System.out.println(filtrar(almacen, m -> m.libre() && m.peso() > 10).size());
    }

    static List<Material> filtrar(List<Material> todos, Filtro filtro) {
        List<Material> elegidos = new ArrayList<>();
        for (Material m : todos) {
            if (filtro.cumple(m)) {
                elegidos.add(m);
            }
        }
        return elegidos;
    }
}
```, ejecutable: true, salida: "2\n2\n1")

#table(
  columns: (auto, 1fr),
  table.header([Forma], [Cuándo]),
  [`m -> m.libre()`], [Un parámetro y una expresión. Lo normal.],
  [`(a, b) -> a + b`], [Varios parámetros: entre paréntesis.],
  [`() -> 42`], [Ninguno: paréntesis vacíos.],
  [`m -> { …; return x; }`], [Varias instrucciones: llaves y `return`.],
)

A una interfaz con un solo método abstracto se la llama *funcional*. Puedes marcarla con `@FunctionalInterface` para que nadie le añada otro por descuido.

#reto("lambdas-r1", "predecir", "¿Qué escribe?", codigo: ```java
// Operacion.java
public interface Operacion {
    int hacer(int a, int b);
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Operacion resta = (a, b) -> b - a;
        System.out.println(repetir(resta, 10, 3));
    }

    static int repetir(Operacion op, int x, int y) {
        return op.hacer(op.hacer(x, y), y);
    }
}
```, respuesta: (imprime: "10"), explicacion: "La lambda hace `b - a`, al revés de lo que sugiere su nombre. Dentro: 3 - 10 = -7. Fuera: 3 - (-7) = 10. Las lambdas no se ejecutan donde se escriben, sino donde alguien llama a su método.", pistas: ("Empieza por el `hacer` de dentro: a = 10, b = 3.", "Lee la lambda, no el nombre de la variable."))

== Contratos ya hechos

Java trae las interfaces funcionales más habituales en `java.util.function`, así que no hace falta inventar `Filtro` cada vez:

#table(
  columns: (auto, auto, 1fr),
  table.header([Interfaz], [Método], [Para qué]),
  [`Predicate<T>`], [`test`], [Una pregunta: recibe un T y da sí o no.],
  [`Function<T, R>`], [`apply`], [Una transformación: de T a R.],
  [`Consumer<T>`], [`accept`], [Hacer algo con un T, sin devolver nada.],
  [`Supplier<T>`], [`get`], [Dar un T sin recibir nada.],
)

Y las listas ya saben usarlas:

#codigo("lambdas-listas", ```java
import java.util.ArrayList;
import java.util.List;

public class Notas {
    public static void main(String[] args) {
        List<Integer> notas = new ArrayList<>(List.of(4, 7, 9, 3));
        notas.removeIf(n -> n < 5);
        notas.replaceAll(n -> Math.min(10, n + 2));
        notas.forEach(n -> System.out.println(n));
    }
}
```, ejecutable: true, salida: "9\n10")

Cuando la lambda solo llama a un método que ya existe, se puede acortar más: `notas.forEach(System.out::println)`. Se llama *referencia a método*, y la verás mucho en el capítulo 26.

#ojo[Una lambda puede leer variables de fuera, pero solo si *no cambian nunca*. `int total = 0; notas.forEach(n -> total += n);` no compila. Para sumar, un `for` de toda la vida.]

#reto("lambdas-senalar", "senalar", "Una línea no compila. ¿Cuál?", codigo: ```java
import java.util.List;

public class Cuenta {
    public static void main(String[] args) {
        int pares = 0;
        int minimo = 5;
        List<Integer> numeros = List.of(2, 7, 8);
        numeros.forEach(n -> System.out.println(n > minimo));
        numeros.forEach(n -> pares++);
        System.out.println(pares);
    }
}
```, respuesta: (linea: 9), explicacion: "La lambda intenta cambiar `pares`, una variable local de fuera. `minimo` sí se puede leer, porque no cambia. El mensaje es `local variables referenced from a lambda expression must be final or effectively final`.", pistas: ("Una lambda lee `minimo` y la otra cambia `pares`.",))

== Las preguntas se combinan

`Predicate` trae métodos `default` para juntar preguntas: `and`, `or` y `negate`. Con nombres claros se lee casi como una frase:

#codigo("lambdas-combinar", ```java
import java.util.ArrayList;
import java.util.List;
import java.util.function.Predicate;

public class Nombres {
    public static void main(String[] args) {
        Predicate<String> largo = s -> s.length() > 4;
        Predicate<String> conA = s -> s.startsWith("A");
        List<String> nombres = new ArrayList<>(List.of("Ana", "Amelia", "Lola", "Beatriz"));
        nombres.removeIf(largo.and(conA.negate()));
        System.out.println(nombres);
    }
}
```, ejecutable: true, salida: "[Ana, Amelia, Lola]")

#dialogo(
  ("rust", [Clasifica estas tuercas.]),
  ("baby", [¿Con qué criterio?]),
  ("rust", "contento", [Buena pregunta. El criterio te lo doy yo, y clasificar ya sabes.]),
  ("baby", "contento", [`t -> t.brilla()`.]),
  ("rust", "duda", [Quería por tamaño.]),
  ("baby", [Pues cámbiame la flecha, no el robot.]),
)

== ¿Te fías de la IA?

#reto("lambdas-fias", "fias", "`Filtros.entre(min, max)` debe devolver un `Predicate` que acepte los números de `min` a `max`, los dos incluidos. ¿Te fías?",
  pistas: ("Prueba los bordes: `min`, `max`, uno por debajo y uno por encima.", "La IA también acierta. Decide después de probar, no antes."),
  explicacion: "Está bien. Los bordes funcionan, los de fuera se rechazan y cada predicado recuerda sus propios límites. Comprobar y concluir que es correcto también es un resultado: lo que cuenta es que ahora lo *sabes*.")

#ejercicio("lambdas-buscador", "Un buscador para todo",
  enunciado: "En `Buscador`, con `Predicate<String>`:\n- `cuantos(lista, criterio)`: cuántos textos lo cumplen;\n- `primero(lista, criterio)`: el primero que lo cumple, o `null`;\n- `todos(lista, criterio)`: si lo cumplen todos. Con la lista vacía, `true`.",
  disena: "Los tres métodos recorren igual. ¿Podría uno apoyarse en otro?",
  pistas: ("El criterio se pregunta con `criterio.test(texto)`.", "¿Cuántos deben cumplirlo para que lo cumplan todos? `lista.size()`."))

#ejercicio("lambdas-descuentos", "La tienda de los descuentos",
  enunciado: "Un `Descuento` es una interfaz funcional: `int aplicar(int centimos)`. Completa `Tienda`:\n- `porcentaje(p)`: devuelve un descuento que quita el `p` %;\n- `fijo(c)`: quita `c` céntimos, sin bajar de 0;\n- `encadenar(a, b)`: aplica `a` y después `b`;\n- `mejor(a, b)`: para cada precio, el que lo deje más barato.",
  disena: "Estos métodos no calculan un precio: devuelven *algo que sabrá calcularlo*. ¿De qué tipo es ese algo?",
  pistas: ("`return precio -> precio - precio * p / 100;`", "`encadenar`: `precio -> b.aplicar(a.aplicar(precio))`."))

#pide-ia([«Tradúceme esta lambda a una clase con su método, para ver qué está pasando».], [Cadenas de cinco operaciones funcionales en una línea que no sabrías depurar.])

#resumen[
  - Un comportamiento se puede pasar como parámetro: es un objeto que cumple una interfaz.
  - Una lambda es la forma corta de crear ese objeto, si la interfaz tiene un solo método.
  - `Predicate`, `Function`, `Consumer` y `Supplier` ya están hechos.
  - `removeIf`, `replaceAll` y `forEach` reciben lambdas.
  - Una lambda no puede cambiar las variables locales de fuera.
]
