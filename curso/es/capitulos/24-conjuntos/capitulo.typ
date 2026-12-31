// =============================================================================
// dbv-java-course — Capítulo 24
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("conjuntos", "Sin repetidos: conjuntos", numero: 24, bloque: "Bloque 5. Colecciones", ensena: ("conjuntos", "var"), necesita: ("listas", "equals-propio"))

¿Cuántas personas *distintas* pasaron ayer por el almacén? Omar vino tres veces. Con una lista tendrías que comprobar, uno a uno, si ya lo habías contado. Un *conjunto* lo hace solo:

#codigo("conjuntos-visitas", ```java
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class Visitas {
    public static void main(String[] args) {
        List<String> visitas = List.of("Omar", "Eva", "Omar", "Luis", "Omar");
        Set<String> personas = new HashSet<>(visitas);
        System.out.println(visitas.size() + " visitas, " + personas.size() + " personas");
        System.out.println(personas.add("Eva"));
        System.out.println(personas.contains("Luis"));
    }
}
```, ejecutable: true, salida: "5 visitas, 3 personas\nfalse\ntrue")

`add` devuelve `false` si ya estaba. No es un error: el conjunto ha hecho su trabajo y te lo cuenta.

Un conjunto no tiene posiciones, así que no hay `get(0)`. Se recorre con `for` o se le pregunta con `contains`.

== Tres maneras de recorrerlo

#table(
  columns: (auto, 1fr),
  table.header([Clase], [Al recorrerlo salen…]),
  [`HashSet`], [en un orden cualquiera, que no puedes prever. El más rápido.],
  [`LinkedHashSet`], [por orden de llegada.],
  [`TreeSet`], [ordenados: textos por alfabeto, números de menor a mayor.],
)

#codigo("conjuntos-orden", ```java
import java.util.LinkedHashSet;
import java.util.List;
import java.util.TreeSet;

public class Orden {
    public static void main(String[] args) {
        List<String> colores = List.of("rojo", "azul", "verde", "azul");
        System.out.println(new LinkedHashSet<>(colores));
        System.out.println(new TreeSet<>(colores));
    }
}
```, ejecutable: true, salida: "[rojo, azul, verde]\n[azul, rojo, verde]")

#ojo[Con `HashSet`, el orden puede parecer correcto en tu ordenador durante meses. Si tu programa depende de él, está mal aunque funcione. ¿Te importa el orden? Dilo con la clase que lo promete.]

== Cómo encuentra tan deprisa

Aquí está el guardarropa del capítulo 20. Para saber si algo está, `HashSet`:

+ calcula su `hashCode` y va *directo* a esa percha;
+ compara con `equals` solo con lo que haya allí.

Con un millón de elementos mira uno o dos. Una lista los miraría todos.

El precio: si tu clase no redefine los dos métodos, el conjunto no reconoce los repetidos. Los `record`, los `enum`, `String` y los envoltorios ya vienen preparados.

#reto("conjuntos-record", "predecir", "¿Qué escribe?", codigo: ```java
// Punto.java
public record Punto(int x, int y) { }
// Pieza.java
public class Pieza {
    private final int numero;

    public Pieza(int numero) {
        this.numero = numero;
    }
}
// Main.java
import java.util.HashSet;
import java.util.List;

public class Main {
    public static void main(String[] args) {
        var puntos = new HashSet<>(List.of(new Punto(1, 1), new Punto(1, 1)));
        var piezas = new HashSet<>(List.of(new Pieza(1), new Pieza(1)));
        System.out.println(puntos.size() + " " + piezas.size());
    }
}
```, respuesta: (imprime: "1 2"), explicacion: "`Punto` es un `record` y trae `equals` y `hashCode`: el segundo es repetido. `Pieza` usa los de `Object`, así que son dos objetos distintos. (`var` deja que Java deduzca el tipo de la variable.)", pistas: ("¿Cuál de las dos clases sabe compararse?",))

#reto("conjuntos-mutar", "romper", "Una IA ha escrito `Pegatina` con `equals` y `hashCode` según el color, y además `pintar(color)`. La prueba de partida pasa. Escribe una comprobación que demuestre que un conjunto *puede perder* una pegatina que tiene dentro.",
  pistas: ("Mete una pegatina en un `HashSet`, píntala y pregunta si está.", "La percha se eligió con el color antiguo."),
  explicacion: "Al pintarla cambia su `hashCode`, y el conjunto la busca en la percha nueva cuando está colgada en la vieja. Está dentro y no la encuentra. Los datos que usan `equals` y `hashCode` *no deben cambiar*: por eso son buenos candidatos a `final`. En la solución, `pintar` devuelve otra pegatina.")

== Juntar, coincidir, restar

#codigo("conjuntos-operaciones", ```java
import java.util.Set;
import java.util.TreeSet;

public class Grupos {
    public static void main(String[] args) {
        Set<String> lunes = Set.of("Omar", "Eva", "Luis");
        Set<String> martes = Set.of("Eva", "Sara");

        Set<String> algunDia = new TreeSet<>(lunes);
        algunDia.addAll(martes);
        System.out.println(algunDia);

        Set<String> losDos = new TreeSet<>(lunes);
        losDos.retainAll(martes);
        System.out.println(losDos);

        Set<String> soloLunes = new TreeSet<>(lunes);
        soloLunes.removeAll(martes);
        System.out.println(soloLunes);
    }
}
```, ejecutable: true, salida: "[Eva, Luis, Omar, Sara]\n[Eva]\n[Luis, Omar]")

Son la unión, la intersección y la diferencia. Las tres *modifican* el conjunto sobre el que las llamas. De ahí la copia de antes: sin ella, te quedarías sin el original.

#dialogo(
  ("baby", "contento", [He metido mis cromos en un conjunto. ¡Ya no tengo repetidos!]),
  ("rust", [¿Y los que ibas a cambiar en el patio?]),
  ("baby", "duda", [¿Los repetidos?]),
  ("rust", [Los repetidos.]),
  ("baby", "susto", [Era una lista. Necesitaba una lista.]),
)

== ¿Te fías de la IA?

#reto("conjuntos-fias", "fias", "Una IA escribe `Comparador.nuevos(antes, ahora)`: los nombres que están en `ahora` y no estaban en `antes`. La prueba pasa. ¿Te fías?",
  lineas: (6, 7),
  arreglos: (
    (texto: "        Set<String> nuevos = new HashSet<>(ahora);\n        nuevos.removeAll(antes);\n        return nuevos;", bien: true, porque: "Trabaja sobre una copia: los conjuntos que le prestaron vuelven intactos."),
    (texto: "        Set<String> nuevos = ahora;\n        nuevos.removeAll(antes);\n        return nuevos;", porque: "`nuevos` es otro nombre para el mismo conjunto. Dos variables, un objeto."),
    (texto: "        antes.removeAll(ahora);\n        return antes;", porque: "Da los que se han ido y, de paso, estropea el otro."),
  ),
  pistas: ("El resultado es correcto. ¿Y los parámetros, cómo quedan?",),
  explicacion: "Devuelve lo que se pedía y destroza `ahora` por el camino: después de la llamada le faltan nombres. A eso se le llama *efecto secundario*, y hay que comprobarlo aparte: mira el resultado *y también lo que entró*.")

#ejercicio("conjuntos-asistencia", "Quién ha venido",
  enunciado: "`Asistencia` lleva el control de un curso con varias sesiones:\n- `sesion(nombres)`: recibe la lista de quienes han venido ese día, quizá con repetidos;\n- `alguna()`: quienes han venido alguna vez, *en orden alfabético*;\n- `siempre()`: quienes han venido a todas. Sin sesiones, vacío.\nLos dos devuelven un conjunto nuevo cada vez.",
  disena: "¿Hace falta guardar todas las sesiones o basta con dos conjuntos?",
  pistas: ("La primera sesión es especial: `siempre` empieza siendo ella entera.", "Después, `retainAll` con cada sesión nueva.", "`new TreeSet<>(…)` ordena al copiar."))

#ejercicio("conjuntos-pangrama", "Todas las letras",
  enunciado: "- `Letras.distintas(texto)`: cuántas letras distintas tiene, sin distinguir mayúsculas y sin contar espacios, cifras ni signos;\n- `Letras.repetida(texto)`: la primera letra que aparece por segunda vez, en minúscula, o un espacio `' '` si ninguna se repite.",
  disena: "`add` devuelve algo muy útil para el segundo. ¿Qué es?",
  pistas: ("Un `Set<Character>`.", "`Character.isLetter(c)` y `texto.toLowerCase().toCharArray()`.", "Si `add` devuelve `false`, esa letra ya había salido."))

#pide-ia([«¿Tiene sentido aquí un conjunto? ¿Qué información perdería al quitar los repetidos?»], [Fiarte del orden en que salió un `HashSet` en su ejemplo.])

#resumen[
  - Un `Set` no admite repetidos; `add` te dice si ha entrado.
  - `HashSet` es rápido y sin orden; `LinkedHashSet`, por llegada; `TreeSet`, ordenado.
  - Reconoce los repetidos con `hashCode` y `equals`: tu clase tiene que tenerlos.
  - No cambies los datos que usan `equals` y `hashCode`.
  - `addAll`, `retainAll` y `removeAll` modifican: copia antes.
]
