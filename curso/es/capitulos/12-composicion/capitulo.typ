// =============================================================================
// dbv-java-course — Capítulo 12
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("composicion", "Objetos dentro de objetos: composición y listas", numero: 12, bloque: "Bloque 2. Pensar en objetos", ensena: ("composicion", "listas"), necesita: ("clases", "referencias", "import", "null", "for-each"))

El almacén de Lola no es una silla: es un sitio *con* sillas, personas y préstamos. En el capítulo 8 ya lo repartiste en tarjetas. Ahora los objetos van a hablarse.

== Un objeto que tiene otros

Un préstamo une un material con una persona. En Java, eso son atributos cuyo tipo es otra clase:

#codigo("composicion-prestamo", ```java
// Prestamo.java
public class Prestamo {
    private final Material material;
    private final Persona persona;

    public Prestamo(Material material, Persona persona) {
        this.material = material;
        this.persona = persona;
        material.prestar();
    }

    public void cerrar() {
        material.devolver();
    }

    public String resumen() {
        return persona.getNombre() + " tiene " + material.getCodigo();
    }
}
// Persona.java
public class Persona {
    private final String nombre;

    public Persona(String nombre) {
        this.nombre = nombre;
    }

    public String getNombre() {
        return nombre;
    }
}
// Material.java
public class Material {
    private final String codigo;
    private boolean prestado = false;

    public Material(String codigo) {
        this.codigo = codigo;
    }

    public String getCodigo() {
        return codigo;
    }

    public boolean estaLibre() {
        return !prestado;
    }

    public void prestar() {
        prestado = true;
    }

    public void devolver() {
        prestado = false;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Material silla = new Material("S-07");
        Prestamo p = new Prestamo(silla, new Persona("Omar"));
        System.out.println(p.resumen());
        System.out.println("¿Libre? " + silla.estaLibre());
        p.cerrar();
        System.out.println("¿Libre? " + silla.estaLibre());
    }
}
```, ejecutable: true, salida: "Omar tiene S-07\n¿Libre? false\n¿Libre? true")

A esto se le llama *composición*: un objeto *tiene* otros. El préstamo no guarda una copia de la silla, sino su dirección. Por eso, al prestarla, también lo sabe la variable `silla` de `main`:

#diagrama("composicion-d1", "El préstamo apunta a lo que une", (
  (leyenda: "El objeto Prestamo en @3 guarda dos referencias: material apunta a @1, la silla, y persona a @2, Omar. La variable silla apunta también a @1.", stack: ((titulo: "main"), ("silla", "@1"), ("p", "@3")), heap: ((dir: "@1", clase: "Material", campos: (("codigo", "\"S-07\""), ("prestado", "true"))), (dir: "@2", clase: "Persona", campos: (("nombre", "\"Omar\""),)), (dir: "@3", clase: "Prestamo", campos: (("material", "@1"), ("persona", "@2"))))),
))

Y fíjate en `cerrar()`: el préstamo no toca el atributo `prestado`. Le *pide* al material que se devuelva. Eso es *delegar*: cada objeto hace lo suyo y pide lo demás.

== Listas: cuando no sabes cuántos

Un array nace con un tamaño y muere con él. El almacén recibe material todos los meses, así que necesitamos algo que crezca: una *lista*.

#codigo("composicion-lista", ```java
import java.util.ArrayList;
import java.util.List;

public class Compra {
    public static void main(String[] args) {
        List<String> compra = new ArrayList<>();
        compra.add("pan");
        compra.add("tomates");
        compra.add("aceite");
        compra.remove("pan");
        System.out.println(compra.size());
        System.out.println(compra.get(0));
        for (String cosa : compra) {
            System.out.println("- " + cosa);
        }
        System.out.println(compra);
    }
}
```, ejecutable: true, salida: "2\ntomates\n- tomates\n- aceite\n[tomates, aceite]")

`List<String>` se lee «lista de textos». Lo que va entre `<` y `>` es el tipo de lo que contiene, y Java no dejará entrar otra cosa.

#table(
  columns: (1fr, 1fr, 1fr),
  table.header([Para…], [Array], [Lista]),
  [crear], [`new String[3]`], [`new ArrayList<>()`],
  [cuántos hay], [`a.length`], [`l.size()`],
  [leer el primero], [`a[0]`], [`l.get(0)`],
  [cambiarlo], [`a[0] = "x"`], [`l.set(0, "x")`],
  [añadir], [no se puede], [`l.add("x")`],
  [quitar], [no se puede], [`l.remove(…)`],
  [¿está?], [un bucle], [`l.contains("x")`],
)

Al quitar un elemento, los de detrás se adelantan un puesto. Por eso `get(0)` da «tomates».

#ojo[Una lista guarda objetos, no tipos básicos: `List<int>` no compila. Para eso Java tiene «envoltorios», `Integer`, `Double` y `Boolean`: `List<Integer> edades`. Metes y sacas números con normalidad, y Java los envuelve solo.]

#reto("composicion-indices", "predecir", "¿Qué escribe?", codigo: ```java
import java.util.ArrayList;
import java.util.List;

public class Turnos {
    public static void main(String[] args) {
        List<String> cola = new ArrayList<>();
        cola.add("Ana");
        cola.add("Luis");
        cola.add("Eva");
        cola.remove(0);
        cola.add("Ana");
        System.out.println(cola.get(1) + " " + cola.size());
    }
}
```, respuesta: (imprime: "Eva 3"), explicacion: "Tras quitar el puesto 0 queda [Luis, Eva]. Ana vuelve a entrar, pero al final: [Luis, Eva, Ana]. En el puesto 1 está Eva.", pistas: ("Escribe la lista después de cada línea.",))

== Una clase que cuida una lista

El almacén *tiene* una lista de materiales. ¿Quién sabe buscar uno libre? El que tiene los datos:

#codigo("composicion-almacen", ```java
// Almacen.java
import java.util.ArrayList;
import java.util.List;

public class Almacen {
    private final List<Material> materiales = new ArrayList<>();

    public void guardar(Material m) {
        materiales.add(m);
    }

    public int cuantosLibres() {
        int libres = 0;
        for (Material m : materiales) {
            if (m.estaLibre()) {
                libres++;
            }
        }
        return libres;
    }

    public Material buscar(String codigo) {
        Material encontrado = null;
        for (Material m : materiales) {
            if (m.getCodigo().equals(codigo)) {
                encontrado = m;
            }
        }
        return encontrado;
    }
}
// Material.java
public class Material {
    private final String codigo;
    private boolean prestado = false;

    public Material(String codigo) {
        this.codigo = codigo;
    }

    public String getCodigo() {
        return codigo;
    }

    public boolean estaLibre() {
        return !prestado;
    }

    public void prestar() {
        prestado = true;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Almacen almacen = new Almacen();
        almacen.guardar(new Material("S-07"));
        almacen.guardar(new Material("M-02"));
        almacen.buscar("S-07").prestar();
        System.out.println(almacen.cuantosLibres());
        System.out.println(almacen.buscar("X-99"));
    }
}
```, ejecutable: true, salida: "1\nnull")

La lista es `private` y no hay `getMateriales()`. Desde fuera nadie sabe que hay una lista, ni falta que hace: se le *pregunta al almacén*. Si algún día cambia la lista por otra cosa (lo hará, en el capítulo 25), fuera no se entera nadie.

`buscar` devuelve `null` si no existe ese código. Es correcto, pero deja a quien llama la tarea de comprobarlo. En el capítulo 19 verás otra opción.

#idea[*Pide, no preguntes.* `silla.prestar()` es mejor que sacar los datos de la silla, decidir fuera y volver a meterlos. Si ves una cadena como `almacen.getLista().get(0).getEstado().setLibre(false)`, alguien está haciendo el trabajo de otro.]

#reto("composicion-tarjetas", "repartir", "Una lista de reproducción tiene canciones. ¿Quién debería hacer cada cosa?",
  opciones: ("Cancion", "Lista", "Main"),
  piezas: (
    (texto: "Saber cuánto dura una canción", acepta: ("Cancion",), porque: ("Cancion": "Es un dato suyo.", "Lista": "Tendría que guardar aparte la duración de cada una.", "Main": "Main no guarda datos de canciones.")),
    (texto: "Calcular la duración total", acepta: ("Lista",), porque: ("Cancion": "Una canción no sabe qué otras hay.", "Lista": "Es quien tiene todas. A cada una le pregunta la suya.", "Main": "Tendría que sacar las canciones de la lista para sumarlas fuera.")),
    (texto: "Impedir que se repita una canción", acepta: ("Lista",), porque: ("Cancion": "No puede saber si ya está dentro.", "Lista": "Al añadir, mira si ya la tiene. La regla vive donde viven los datos.", "Main": "Cada sitio que añada tendría que acordarse de comprobarlo.")),
    (texto: "Escribir el resultado en pantalla", acepta: ("Main",), porque: ("Cancion": "Mañana la querrás en una web, no en una consola.", "Lista": "Que devuelva el dato; enseñarlo es otro trabajo.", "Main": "El programa decide cómo se enseña.")),
  ),
  explicacion: "Es el reparto del capítulo 8, ahora con listas: quien tiene los datos hace las cuentas.")

#dialogo(
  ("baby", "contento", [Papá, dame la llave de la despensa y ya cojo yo lo que haga falta.]),
  ("rust", [No. Pídeme lo que quieras y te lo doy.]),
  ("baby", "duda", [¿No te fías?]),
  ("rust", "serio", [La última vez dejaste la lista de la compra dentro de la nevera y la nevera dentro de la lista.]),
  ("baby", [Se llama composición.]),
  ("rust", [Se llama llave privada.]),
)

== ¿Te fías de la IA?

#reto("composicion-fias", "fias", "Encargas una clase `Equipo`: guarda nombres sin repetir y no admite más de 3. La IA la entrega con una prueba que pasa. ¿Te fías?",
  lineas: (18, 18),
  arreglos: (
    (texto: "        return new ArrayList<>(nombres);", bien: true, porque: "Entrega una copia. Quien la reciba puede hacer lo que quiera con ella, que el equipo sigue igual."),
    (texto: "        return null;", porque: "Protege la lista, eso sí. También la vuelve inútil."),
    (texto: "        nombres.clear();\n        return nombres;", porque: "Borra el equipo cada vez que alguien pregunta quién está."),
  ),
  pistas: ("Las reglas de `fichar` están bien. ¿Hay otra forma de meter a alguien?", "`getNombres()` devuelve… ¿una lista o la dirección de la lista?"),
  explicacion: "El atributo es `private`, pero `getNombres()` entrega la dirección de la lista de verdad. Con `equipo.getNombres().add(\"Otro\")` se cuela cualquiera sin pasar por las reglas. Es el mismo problema que el array del capítulo 10.")

#ejercicio("composicion-playlist", "Lista de reproducción",
  enunciado: "Con la clase `Cancion` ya hecha, escribe `ListaReproduccion`:\n- `anadir(cancion)`: devuelve `false` y no la añade si ya hay una con el mismo título.\n- `duracionTotal()`, en segundos.\n- `masLarga()`: devuelve la canción más larga, o `null` si la lista está vacía.",
  disena: "Hay una pregunta que te harás dos veces: «¿está ya este título?». ¿Dónde la pondrías?",
  pistas: ("Un método privado `contiene(String titulo)` deja `anadir` en tres líneas.", "Los títulos se comparan con `equals`.", "Para la más larga, empieza con `null` y cambia si no hay ninguna o si la nueva dura más."))

#ejercicio("composicion-lola", "El almacén presta",
  enunciado: "Amplía el `Almacen` de Lola. `Material` te lo damos: sabe su código y su tipo («silla», «muleta»…).\n- `guardar(material)`.\n- `prestar(tipo)`: busca el primer material libre de ese tipo, lo presta y lo devuelve. Si no hay, devuelve `null`.\n- `devolver(codigo)`: devuelve `true` si ese material estaba prestado y lo deja libre; si no existe o ya estaba libre, `false`.",
  disena: "¿Qué hace el almacén y qué le pide al material? Escribe las dos listas.",
  pistas: ("Al recorrer, quédate solo con el primero: comprueba que aún no has encontrado ninguno.", "Un método privado `buscar(codigo)` te sirve para `devolver`."))

#pide-ia([«Estas son mis clases y lo que sabe y hace cada una. ¿Ves alguna que haga el trabajo de otra?»], [«Hazme el sistema de préstamos». Recibirás ocho clases, cuatro sin sentido, y ninguna será tuya.])

#resumen[
  - Composición: un objeto tiene otros, y guarda sus direcciones.
  - Delegar: pide a cada objeto lo que sabe hacer.
  - `List<Tipo>` crece y mengua: `add`, `get`, `set`, `remove`, `size`, `contains`.
  - La lista es privada: quien la tiene pone las reglas.
  - Devolver la lista tal cual abre la puerta de atrás. Devuelve una copia.
]
