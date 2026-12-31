// =============================================================================
// dbv-java-course — Capítulo 26
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("orden", "Poner orden: Comparable y Comparator", numero: 26, bloque: "Bloque 5. Colecciones", ensena: ("comparar", "streams"), necesita: ("listas", "conjuntos", "lambdas", "interfaces"))

Los números saben ordenarse. Los textos, también. ¿Y las sillas? ¿Por peso, por código, por lo nuevas que son? Java no puede adivinarlo: hay que darle el criterio.

== El orden natural: Comparable

Si una clase tiene *un orden evidente*, lo lleva ella puesto. Firma el contrato `Comparable`, con un método:

#codigo("orden-comparable", ```java
// Version.java
public record Version(int mayor, int menor) implements Comparable<Version> {
    @Override
    public int compareTo(Version otra) {
        int resultado = Integer.compare(mayor, otra.mayor);
        if (resultado == 0) {
            resultado = Integer.compare(menor, otra.menor);
        }
        return resultado;
    }
}
// Main.java
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Version> lista = new ArrayList<>(List.of(new Version(2, 1), new Version(1, 9), new Version(2, 0)));
        Collections.sort(lista);
        System.out.println(lista);
        System.out.println(Collections.max(lista));
    }
}
```, ejecutable: true, salida: "[Version[mayor=1, menor=9], Version[mayor=2, menor=0], Version[mayor=2, menor=1]]\nVersion[mayor=2, menor=1]")

`a.compareTo(b)` devuelve un número, y solo importa su signo:

#table(
  columns: (auto, 1fr),
  table.header([Resultado], [Significa]),
  [negativo], [`a` va antes que `b`],
  [cero], [van en el mismo puesto],
  [positivo], [`a` va después que `b`],
)

`Integer.compare` y `Double.compare` hacen esa cuenta por ti. Los textos ya traen `compareTo`.

#reto("orden-textos", "predecir", "¿Qué escribe?", codigo: ```java
import java.util.List;
import java.util.TreeSet;

public class Alfabeto {
    public static void main(String[] args) {
        System.out.println(new TreeSet<>(List.of("pera", "Uva", "10", "9")));
    }
}
```, respuesta: (imprime: "[10, 9, Uva, pera]"), explicacion: "Los textos se comparan carácter a carácter según su código interno: primero las cifras, luego las mayúsculas y al final las minúsculas. «10» va antes que «9» porque «1» va antes que «9». Para ignorar las mayúsculas está `String.CASE_INSENSITIVE_ORDER`.", pistas: ("Son textos, no números: se compara el primer carácter.", "Las mayúsculas van antes que las minúsculas."))

== Otro orden, el que haga falta: Comparator

El orden natural es uno. Para los demás, el criterio se da *desde fuera*, con una lambda o, mejor, con una receta ya hecha:

#codigo("orden-comparator", ```java
// Material.java
public record Material(String codigo, String tipo, double peso) {
}
// Main.java
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> lista = new ArrayList<>(List.of(
            new Material("S-07", "silla", 14.5),
            new Material("M-02", "muleta", 0.8),
            new Material("S-01", "silla", 12.0)));

        lista.sort(Comparator.comparingDouble(Material::peso));
        escribir(lista);

        lista.sort(Comparator.comparingDouble(Material::peso).reversed());
        escribir(lista);

        lista.sort(Comparator.comparing(Material::tipo).thenComparing(Material::codigo));
        escribir(lista);
    }

    static void escribir(List<Material> lista) {
        for (Material m : lista) {
            System.out.print(m.codigo() + " ");
        }
        System.out.println();
    }
}
```, ejecutable: true, salida: "M-02 S-01 S-07 \nS-07 S-01 M-02 \nM-02 S-01 S-07 ")

`Material::peso` es una referencia a método: «de cada material, su peso». Se lee casi en voz alta: *comparando por tipo y luego por código*. `reversed()` da la vuelta a todo lo que lleva delante.

Por debajo, un `Comparator` es una interfaz funcional con `compare(a, b)`, así que esto también vale: `(a, b) -> Double.compare(a.peso(), b.peso())`.

#ojo[Verás comparadores hechos con una resta: `(a, b) -> a.edad() - b.edad()`. Con números muy grandes la resta se desborda y sale con el signo cambiado. Y con decimales hay que convertir a `int`, y 0.8 se vuelve 0. Usa `Integer.compare` y `Double.compare`.]

#reto("orden-reversed", "predecir", "¿En qué orden salen? Escríbelos separados por un espacio.", codigo: ```java
// Nota.java
public record Nota(String nombre, int valor) {
}
// Main.java
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Nota> notas = new ArrayList<>(List.of(
            new Nota("Eva", 7), new Nota("Ana", 9), new Nota("Luis", 9), new Nota("Bea", 7)));
        notas.sort(Comparator.comparingInt(Nota::valor).reversed().thenComparing(Nota::nombre));
        for (Nota n : notas) {
            System.out.print(n.nombre() + " ");
        }
    }
}
```, respuesta: (imprime: "Ana Luis Bea Eva"), explicacion: "La nota, de mayor a menor. En los empates, el nombre en orden normal, porque `thenComparing` va *después* de `reversed`. Si el `reversed()` estuviera al final, daría la vuelta también a los nombres.", pistas: ("Primero los dos nueves; luego los dos sietes.", "¿A qué afecta `reversed()`: a lo de antes o a lo de después?"))

== Colecciones siempre ordenadas

`TreeSet` y `TreeMap` se mantienen en orden solos. Usan el orden natural o el comparador que les des al crearlos. Y hay una cola con preferencias, `PriorityQueue`, de la que sale siempre el que va antes según el criterio, haya llegado cuando haya llegado:

#codigo("orden-prioridad", ```java
// Tarea.java
public record Tarea(String nombre, int prioridad) {
}
// Main.java
import java.util.Comparator;
import java.util.PriorityQueue;
import java.util.Queue;

public class Main {
    public static void main(String[] args) {
        Queue<Tarea> taller = new PriorityQueue<>(Comparator.comparingInt(Tarea::prioridad));
        taller.offer(new Tarea("engrasar", 3));
        taller.offer(new Tarea("cambiar freno", 1));
        taller.offer(new Tarea("pintar", 5));
        System.out.println(taller.poll().nombre());
        System.out.println(taller.poll().nombre());
    }
}
```, ejecutable: true, salida: "cambiar freno\nengrasar")

#ojo[`TreeSet` *no usa* `equals`: decide si algo está repetido con el comparador. Si ordenas personas por apellido, dos García son «la misma» y la segunda no entra. Añade criterios hasta que el empate signifique de verdad «es la misma»: apellido, nombre y número de socio.]

== Un vistazo a los streams

Con lambdas y comparadores ya puedes leer un estilo muy frecuente en Java moderno. Un *stream* es una cinta transportadora: los elementos pasan por una serie de pasos y al final se recogen.

#codigo("orden-stream", ```java
// Material.java
public record Material(String codigo, String tipo, double peso) {
}
// Main.java
import java.util.Comparator;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Material> lista = List.of(
            new Material("S-07", "silla", 14.5),
            new Material("M-02", "muleta", 0.8),
            new Material("S-01", "silla", 12.0));
        List<String> sillas = lista.stream()
            .filter(m -> m.tipo().equals("silla"))
            .sorted(Comparator.comparing(Material::codigo))
            .map(Material::codigo)
            .toList();
        System.out.println(sillas);
    }
}
```, ejecutable: true, salida: "[S-01, S-07]")

*Quédate con las que son silla, ordénalas por código, toma el código y hazme una lista.* La lista original no cambia. No necesitas escribirlos en este curso; sí reconocerlos, porque las IA los usan constantemente.

#dialogo(
  ("rust", [Ordena la caja de herramientas.]),
  ("baby", "contento", [Hecho.]),
  ("rust", "duda", [¿Por qué está el martillo encima de los fusibles?]),
  ("baby", [Las he ordenado por lo bien que me caen.]),
  ("rust", [Es un criterio.]),
  ("baby", "contento", [Y tengo un `thenComparing` por color.]),
)

== ¿Te fías de la IA?

#reto("orden-fias", "fias", "Pides ordenar productos de más barato a más caro. La IA lo hace con una resta y la prueba pasa. ¿Te fías?",
  lineas: (7, 7),
  arreglos: (
    (texto: "        productos.sort((a, b) -> Double.compare(a.precio(), b.precio()));", bien: true, porque: "Compara los decimales de verdad, sin redondear nada."),
    (texto: "        productos.sort((a, b) -> (int) (b.precio() - a.precio()));", porque: "El mismo problema, y además al revés."),
    (texto: "        productos.sort((a, b) -> a.precio() < b.precio() ? -1 : 0);", porque: "Nunca devuelve positivo: `a` y `b` pueden ir antes y a la vez empatar. El resultado depende de cómo vengan."),
  ),
  pistas: ("¿Qué da `(int) (2.90 - 2.10)`?", "Prueba con precios que se diferencien en céntimos."),
  explicacion: "Al convertir a `int`, una diferencia de menos de 1 € se queda en 0: «empate», y se quedan como estaban. Con precios enteros no se ve. Nunca compares decimales restando.")

#ejercicio("orden-clasificacion", "La clasificación",
  enunciado: "`Equipo` es un `record` con nombre, puntos, goles a favor y en contra. En `Liga.ordenar(equipos)` devuelve una lista *nueva* ordenada por: más puntos; si empatan, mayor diferencia de goles; si siguen empatados, nombre alfabético.",
  disena: "Escribe el criterio en una frase con «y si empatan…». Cada «y si empatan» es un `thenComparing`.",
  pistas: ("Un método `diferencia()` en `Equipo` hará el comparador más legible.", "Para «de mayor a menor» en un criterio suelto: `Comparator.comparingInt(Equipo::diferencia).reversed()` dentro del `thenComparing`.", "Copia la lista antes de ordenar: `new ArrayList<>(equipos)`."))

#ejercicio("orden-prestamos", "Quién devuelve antes",
  enunciado: "`Prestamo` es un `record` con código, persona y día de salida.\n- Hazlo `Comparable`: antes el que salió antes; si coinciden, por código.\n- `Prestamos.masAntiguo(lista)`: el que lleva más tiempo fuera, o `null`.\n- `Prestamos.porPersona(lista)`: los préstamos de cada persona, con las personas en orden alfabético y los préstamos de cada una en su orden natural.",
  disena: "Tres cosas del bloque en un ejercicio: orden natural, mapa y lista. ¿Cuál resuelve cada parte?",
  pistas: ("`Collections.min` usa el orden natural, pero falla con una lista vacía.", "`Map<String, List<Prestamo>>` con un `TreeMap`.", "Si ordenas la lista *antes* de repartir, cada grupo sale ya ordenado."))

#pide-ia([«Tradúceme este stream a un bucle `for`, paso a paso».], [Un comparador hecho con restas. Si lo ves, cámbialo.])

#resumen[
  - `Comparable`: el orden natural, dentro de la clase, con `compareTo`.
  - `Comparator`: cualquier otro orden, desde fuera: `comparing`, `thenComparing`, `reversed`.
  - Solo importa el signo. Compara con `Integer.compare` y `Double.compare`, sin restar.
  - `TreeSet` y `TreeMap` consideran repetido lo que empata.
  - Un stream es una cinta con pasos: filtrar, ordenar, transformar, recoger.
]
