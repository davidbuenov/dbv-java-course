// =============================================================================
// dbv-java-course — Capítulo 23
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("listas", "Listas, colas y la caja que sirve para todo", numero: 23, bloque: "Bloque 5. Colecciones", ensena: ("iteradores",), necesita: ("listas", "interfaces", "equals-propio", "lambdas"))

Llevas once capítulos usando `List<String>` sin preguntar qué hacen ahí esos picos. Toca mirarlos de cerca, y conocer al resto de la familia.

== Genéricos: una caja con etiqueta

Quieres una caja que guarde una cosa y diga cuándo se guardó. ¿Una clase para textos, otra para sillas y otra para números? Serían idénticas. La alternativa es dejar el tipo *en blanco* y rellenarlo al usarla:

#codigo("listas-caja", ```java
// Caja.java
public class Caja<T> {
    private T contenido;

    public void guardar(T cosa) {
        contenido = cosa;
    }

    public T sacar() {
        T cosa = contenido;
        contenido = null;
        return cosa;
    }

    public boolean estaVacia() {
        return contenido == null;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Caja<String> notas = new Caja<>();
        notas.guardar("llamar a Eva");
        String nota = notas.sacar();
        System.out.println(nota.toUpperCase() + " " + notas.estaVacia());
        Caja<Integer> numeros = new Caja<>();
        numeros.guardar(7);
        System.out.println(numeros.sacar() + 1);
    }
}
```, ejecutable: true, salida: "LLAMAR A EVA true\n8")

`T` es un hueco para un tipo. En `Caja<String>`, donde pone `T` se lee `String`. El compilador lo vigila: `notas.guardar(7)` no compila. Eso son los *genéricos*, y por eso `sacar()` devuelve un texto sin necesidad de convertir nada.

Antes de que existieran, las listas guardaban `Object`: cabía cualquier cosa, y al sacarla rezabas. El error que ahora ves al compilar, entonces lo veía el cliente.

#reto("listas-generico", "senalar", "Una línea no compila. ¿Cuál?", codigo: ```java
import java.util.ArrayList;
import java.util.List;

public class Tallas {
    public static void main(String[] args) {
        List<Integer> tallas = new ArrayList<>();
        tallas.add(38);
        tallas.add("40");
        int primera = tallas.get(0);
        System.out.println(primera + tallas.size());
    }
}
```, respuesta: (linea: 8), explicacion: "`\"40\"` es un texto y la lista es de `Integer`. Sin genéricos, ese texto habría entrado y el fallo aparecería mucho después, al sumar.", pistas: ("Mira el tipo de cada cosa que entra en la lista.",))

== La familia

#table(
  columns: (auto, 1fr, 1fr),
  table.header([Contrato], [Promete], [Clase habitual]),
  [`List`], [un orden y posiciones; admite repetidos], [`ArrayList`],
  [`Set`], [que no hay repetidos], [`HashSet`],
  [`Queue`], [sale primero quien llegó antes], [`ArrayDeque`],
  [`Map`], [buscar un valor por su clave], [`HashMap`],
)

`List`, `Set` y `Queue` son también `Collection`, y comparten `add`, `remove`, `contains`, `size`, `isEmpty` y `clear`. `Map` va por libre. Todos son *interfaces*: declaras la variable con el contrato, y solo el `new` nombra la clase.

== Borrar mientras recorres

#codigo("listas-concurrente", ```java
import java.util.ArrayList;
import java.util.List;

public class Limpiar {
    public static void main(String[] args) {
        List<Integer> notas = new ArrayList<>(List.of(3, 4, 8, 9));
        for (Integer n : notas) {
            if (n < 5) {
                notas.remove(n);
            }
        }
        System.out.println(notas);
    }
}
```, ejecutable: true, falla: true)

`ConcurrentModificationException`. Estabas pasando lista y alguien ha quitado una silla: Java prefiere pararse a saltarse a nadie. La solución corta ya la conoces:

```java
notas.removeIf(n -> n < 5);
```

La larga enseña qué hay debajo del `for`. Un *iterador* es un dedo que va señalando elementos: `hasNext()` dice si quedan, `next()` da el siguiente y `remove()` quita el que acaba de dar.

#codigo("listas-iterador", ```java
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

public class Limpiar {
    public static void main(String[] args) {
        List<Integer> notas = new ArrayList<>(List.of(3, 4, 8, 9));
        Iterator<Integer> it = notas.iterator();
        while (it.hasNext()) {
            if (it.next() < 5) {
                it.remove();
            }
        }
        System.out.println(notas);
    }
}
```, ejecutable: true, salida: "[8, 9]")

El `for` de los dos puntos hace esto mismo por ti. Funciona con todo lo que sea `Iterable`, es decir, con todo lo que sepa dar un iterador.

#ojo[En una `List<Integer>`, `remove(3)` quita *el puesto 3* y no el número 3. Para quitar el número: `remove(Integer.valueOf(3))`.]

#reto("listas-remove", "predecir", "¿Qué escribe?", codigo: ```java
import java.util.ArrayList;
import java.util.List;

public class Quitar {
    public static void main(String[] args) {
        List<Integer> l = new ArrayList<>(List.of(5, 1, 3, 1));
        l.remove(1);
        l.remove(Integer.valueOf(1));
        System.out.println(l);
    }
}
```, respuesta: (imprime: "[5, 3]"), explicacion: "`remove(1)` quita el puesto 1, que es el primer 1: queda [5, 3, 1]. `remove(Integer.valueOf(1))` busca el número 1 y quita el primero que encuentra.", pistas: ("Un `int` es una posición; un `Integer`, un objeto que buscar.",))

== Listas que no se tocan

`List.of(…)` da una lista *inmutable*: `add`, `set` y `remove` lanzan `UnsupportedOperationException`. Si necesitas cambiarla, haz una copia: `new ArrayList<>(List.of(…))`.

`List.copyOf(lista)` hace una foto inmutable de otra. Es una respuesta excelente para un `getMateriales()`: quien la recibe puede mirar y no tocar.

== ArrayList o LinkedList

`ArrayList` guarda los elementos seguidos, como los asientos de un cine: ir al 40 es inmediato, y colarse en medio obliga a mover a todos los de detrás. `LinkedList` es una fila de personas de la mano: meter a alguien es fácil *si ya estás en el sitio*, pero para llegar al 40 hay que pasar por los 39 anteriores.

En la práctica, `ArrayList` casi siempre. El tiempo que gana leyendo compensa de sobra.

== Colas: por orden de llegada

#codigo("listas-cola", ```java
import java.util.ArrayDeque;
import java.util.Queue;

public class Ventanilla {
    public static void main(String[] args) {
        Queue<String> cola = new ArrayDeque<>();
        cola.offer("Omar");
        cola.offer("Eva");
        System.out.println("Va " + cola.peek());
        System.out.println("Sale " + cola.poll());
        System.out.println("Sale " + cola.poll());
        System.out.println("Sale " + cola.poll());
    }
}
```, ejecutable: true, salida: "Va Omar\nSale Omar\nSale Eva\nSale null")

`offer` pone al final, `peek` mira al primero sin sacarlo y `poll` lo saca. Si no queda nadie, los dos últimos dan `null`.

Una cola dice en el código algo que una lista no dice: *aquí nadie se cuela*. Por eso no tiene `get(3)`.

#dialogo(
  ("rust", [¿Qué hay en esta caja?]),
  ("baby", "contento", [`Caja<Object>`. Cabe de todo.]),
  ("rust", "duda", [Mete la mano y sácame un destornillador.]),
  ("baby", "susto", [¡Ay!]),
  ("rust", "contento", [Por eso se ponen etiquetas.]),
)

== ¿Te fías de la IA?

#reto("listas-fias", "fias", "Una IA escribe `Limpieza.sinNegativos(lista)`, que quita de la lista los números negativos. La prueba pasa. ¿Te fías?",
  lineas: (5, 9),
  arreglos: (
    (texto: "        numeros.removeIf(n -> n < 0);", bien: true, porque: "Recorre y borra sin saltarse ninguno, y se lee de un vistazo."),
    (texto: "        for (Integer n : numeros) {\n            if (n < 0) {\n                numeros.remove(n);\n            }\n        }", porque: "Borra mientras recorre con el `for` de los dos puntos: `ConcurrentModificationException`."),
    (texto: "        for (int i = 0; i <= numeros.size(); i++) {\n            if (numeros.get(i) < 0) {\n                numeros.remove(i);\n            }\n        }", porque: "Sigue saltándose vecinos y además se sale por el final."),
  ),
  pistas: ("Al quitar el puesto 2, ¿quién pasa a ocuparlo?", "Prueba con dos negativos seguidos."),
  explicacion: "Al borrar el puesto `i`, el siguiente ocupa su lugar, y el `i++` lo salta sin mirarlo. Con negativos sueltos va bien; con dos seguidos, el segundo sobrevive. No hay error ni aviso: solo un dato que no debería estar.")

#ejercicio("listas-par", "Tu primer genérico",
  enunciado: "Escribe `Historial<T>`: recuerda los últimos elementos, con un máximo que se da al crearlo.\n- `anadir(T)`: si está lleno, se olvida el más antiguo;\n- `ultimo()`: el más reciente, o `null`;\n- `deshacer()`: quita el más reciente y lo devuelve, o `null`;\n- `todos()`: una copia que no se pueda modificar, del más antiguo al más reciente.",
  disena: "Hay que quitar por delante y por detrás. ¿Qué colección te conviene por dentro? ¿Se nota desde fuera?",
  pistas: ("Un `List<T>` por dentro basta.", "El último está en `size() - 1`.", "`List.copyOf(…)` hace la foto."))

#ejercicio("listas-turnos", "Lista de espera",
  enunciado: "Cuando no quedan sillas, la gente espera. `ListaEspera`:\n- `apuntar(nombre)`: al final; si ya estaba, no se repite y devuelve `false`;\n- `siguiente()`: saca y devuelve al primero, o `null`;\n- `puesto(nombre)`: 1 para el primero, 0 si no está;\n- `borrarse(nombre)`: devuelve si estaba.",
  disena: "Una cola no deja preguntar «¿en qué puesto voy?» directamente. ¿Cómo lo averiguas?",
  pistas: ("`cola.contains(nombre)` y `cola.remove(nombre)` funcionan en cualquier colección.", "Para el puesto, recorre contando con un `for`."))

#pide-ia([«¿Qué colección usarías aquí? Dame dos opciones y qué se pierde con cada una».], [Que te convierta los bucles en cadenas de una línea antes de que sepas escribir el bucle.])

#resumen[
  - `Clase<T>`: un hueco para un tipo que se rellena al usarla. El compilador lo vigila.
  - Declara con el contrato (`List`, `Queue`) y elige la clase en el `new`.
  - No borres dentro de un `for` de dos puntos: `removeIf` o un iterador.
  - `List.of` y `List.copyOf` dan listas que no se tocan.
  - Cola: el primero en llegar es el primero en salir.
]
