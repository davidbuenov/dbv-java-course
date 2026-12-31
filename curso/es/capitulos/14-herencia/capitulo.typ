// =============================================================================
// dbv-java-course — Capítulo 14
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("herencia", "Es un…: herencia", numero: 14, bloque: "Bloque 3. Herencia e interfaces", ensena: ("herencia", "super", "override"), necesita: ("clases", "constructor", "tostring", "final"))

En el almacén de Lola ha entrado una silla de ruedas eléctrica. Es una silla como las demás: tiene código, se presta y se devuelve. Pero además tiene batería, y hay que cargarla.

Puedes copiar la clase `Material` entera y añadirle la batería. Tendrás dos clases con lo mismo, y cada arreglo habrá que hacerlo dos veces. O puedes decir: «una silla eléctrica *es un* material, y además…».

#codigo("herencia-silla", ```java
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
// SillaElectrica.java
public class SillaElectrica extends Material {
    private int bateria;

    public SillaElectrica(String codigo, int bateria) {
        super(codigo);
        this.bateria = bateria;
    }

    public void cargar() {
        bateria = 100;
    }

    public int getBateria() {
        return bateria;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        SillaElectrica silla = new SillaElectrica("E-01", 35);
        silla.cargar();
        silla.prestar();
        System.out.println(silla.getCodigo() + ": " + silla.getBateria() + " %");
        System.out.println("¿Libre? " + silla.estaLibre());
    }
}
```, ejecutable: true, salida: "E-01: 100 %\n¿Libre? false")

`extends` significa «es un… y además». `Material` es la *superclase* (o clase madre) y `SillaElectrica`, la *subclase* (o hija). La hija tiene todo lo de la madre sin escribirlo: `getCodigo()`, `prestar()` y `estaLibre()` funcionan.

Una clase solo puede tener *una* madre directa. Y si no dices ninguna, tiene a `Object`, la tatarabuela de todas las clases de Java.

== super: primero, la parte heredada

El objeto es uno solo, con dos partes. Al construirlo hay que rellenar las dos, y la de la madre va antes:

#diagrama("herencia-d1", "Un solo objeto, dos partes", (
  (leyenda: "La silla eléctrica en @1 es un único objeto. Tiene codigo y prestado, que vienen de Material, y bateria, que es suya.", stack: ((titulo: "main"), ("silla", "@1")), heap: ((dir: "@1", clase: "SillaElectrica", campos: (("codigo (de Material)", "\"E-01\""), ("prestado (de Material)", "false"), ("bateria", "35"))),)),
))

`super(codigo)` llama al constructor de `Material`. Si no lo escribes, Java intenta `super()`, sin datos; si la madre no tiene un constructor así, no compila.

#reto("herencia-super", "senalar", "Este programa no compila. ¿En qué línea se queja Java?", codigo: ```java
class Vehiculo {
    private final String matricula;

    Vehiculo(String matricula) {
        this.matricula = matricula;
    }
}

class Moto extends Vehiculo {
    private int cilindrada;

    Moto(String matricula, int cilindrada) {
        this.cilindrada = cilindrada;
    }
}
```, respuesta: (linea: 12), explicacion: "`Moto` no llama a `super(matricula)`, así que Java prueba con `super()` y ese constructor no existe. Se queja donde empieza el constructor de `Moto`. Fíjate además en que la matrícula que le llegaba se estaba perdiendo sin que nadie la guardara.", pistas: ("¿Quién rellena la matrícula?", "La queja aparece donde debería estar la llamada a `super`."))

== Heredado no es lo mismo que accesible

La silla eléctrica *tiene* un `codigo`, pero no puede escribir `codigo` en sus métodos: es `private` de `Material`. Tiene que pedirlo con `getCodigo()`, como todo el mundo. Una caja fuerte heredada de la que solo tu madre sabe la clave.

Existe `protected`, que deja pasar a las hijas y a las clases del mismo paquete. Es cómodo, y abre las reglas de la madre a cualquiera que la extienda. Úsalo con cuentagotas; un getter suele bastar.

== Cambiar lo heredado: \@Override

Si haces `println` de un material, sale algo como `Material@1b28cdfa`. Es lo que hace `toString()`, un método que toda clase hereda de `Object`. Puedes dar tu versión:

#codigo("herencia-tostring", ```java
// Libro.java
public class Libro {
    private final String titulo;

    public Libro(String titulo) {
        this.titulo = titulo;
    }

    @Override
    public String toString() {
        return "«" + titulo + "»";
    }
}
// LibroPrestado.java
public class LibroPrestado extends Libro {
    private final String lector;

    public LibroPrestado(String titulo, String lector) {
        super(titulo);
        this.lector = lector;
    }

    @Override
    public String toString() {
        return super.toString() + ", lo tiene " + lector;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(new Libro("Nada"));
        System.out.println(new LibroPrestado("Momo", "Eva"));
    }
}
```, ejecutable: true, salida: "«Nada»\n«Momo», lo tiene Eva")

A esto se le llama *redefinir*. `super.toString()` es «lo que diría mi madre», y luego añades lo tuyo. Así, si algún día cambia cómo se escribe un libro, los prestados se enteran solos.

`@Override` le dice al compilador «esto ya existía y lo estoy cambiando». Es opcional, y sin embargo hay que ponerlo siempre:

#reto("herencia-override", "predecir", "¿Qué escribe?", codigo: ```java
// Gato.java
public class Gato {
    private final String nombre;

    public Gato(String nombre) {
        this.nombre = nombre;
    }

    public String tostring() {
        return "Gato " + nombre;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Gato g = new Gato("Muelle");
        String texto = g.toString();
        System.out.println(texto.equals("Gato Muelle"));
    }
}
```, respuesta: (imprime: "false"), explicacion: "Se llama `tostring`, con la S minúscula: es un método nuevo que nadie usa, y `println` sigue con el de `Object`. Con `@Override` delante, el compilador habría dicho `method does not override or implement a method from a supertype`.", pistas: ("Compara letra a letra el nombre de los dos métodos.",))

== Cerrar la puerta: final

Una clase `final` no puede tener hijas, y un método `final` no se puede redefinir. `String` es `final`: si no lo fuera, alguien podría hacer un texto que mintiera sobre su contenido. Los `record` y los `enum` tampoco se pueden heredar.

#dialogo(
  ("rust", "contento", [Baby Rust `extends` Profesor Rust. Has heredado mis tornillos y mi paciencia.]),
  ("baby", [¿Y tu clave del banco?]),
  ("rust", [También está ahí. Es `private`.]),
  ("baby", "duda", [¿O sea, la tengo pero no la puedo ver?]),
  ("rust", [Exacto. Y `reirse()` lo has redefinido, por desgracia.]),
  ("baby", "contento", [¡Con `@Override`, como mandan los libros!]),
)

== ¿Te fías de la IA?

#reto("herencia-fias", "fias", "Una IA extiende `Entrada` con `EntradaVip`, que cuesta 20 € más que la normal. La prueba pasa. ¿Te fías?",
  lineas: (9, 9),
  arreglos: (
    (texto: "        return super.precio() + 20;", bien: true, porque: "Parte de lo que cueste la entrada normal, sea lo que sea."),
    (texto: "        return precio() + 20;", porque: "Sin `super`, el método se llama a sí mismo una y otra vez hasta agotar la memoria de la pila."),
    (texto: "        return 20;", porque: "Una entrada VIP de 20 € justos. Cola garantizada."),
  ),
  pistas: ("Prueba con una entrada que no cueste 30 €.",),
  explicacion: "Devolvía `50`, el resultado correcto para la entrada de 30 € del ejemplo. En cuanto la base cueste otra cosa, falla. Copiar en la hija un dato que sabe la madre es perder justo lo que da la herencia.")

#ejercicio("herencia-electrica", "La silla que se queda sin batería",
  enunciado: "`Material` ya está hecha. Escribe `SillaElectrica`:\n- nace con un código y una batería en tanto por ciento;\n- `cargar()` la deja al 100;\n- `rodar(km)` gasta un 4 % por kilómetro, sin bajar de 0;\n- `estaLibre()` solo es cierto si no está prestada *y* tiene al menos un 50 % de batería;\n- `toString()` añade la batería a lo que diga `Material`: «E-01 (35 %)».",
  disena: "¿Qué métodos de `Material` sirven tal cual, cuáles hay que cambiar y cuáles son nuevos? Haz tres columnas.",
  pistas: ("El constructor empieza con `super(codigo)`.", "`estaLibre()` se redefine usando `super.estaLibre()`.", "`Math.max(0, …)` evita bajar de cero."))

#ejercicio("herencia-publicaciones", "Biblioteca de barrio",
  enunciado: "`Publicacion` tiene título y año, y se escribe «Título (año)». Crea dos hijas:\n- `Revista` añade el número: «Título (año), n.º 7».\n- `Comic` añade el dibujante: «Título (año), dibujos de Eva». Un cómic además `esAntiguo(actual)` si tiene más de 25 años.",
  disena: "¿Qué necesita `Comic` de su madre que ahora mismo no puede ver? ¿Cómo se lo pide?",
  pistas: ("El título y el año se los queda la madre: `super(titulo, anio)`.", "Para `esAntiguo` hace falta el año: hay un `getAnio()`."))

#pide-ia([«¿Qué métodos de esta clase hija repiten lo que ya hace la madre?»], [Que te diseñe la jerarquía. Tiende a proponer cinco niveles donde basta uno.])

#resumen[
  - `extends`: la hija es un… y además. Hereda todo y añade lo suyo.
  - `super(…)` construye la parte de la madre, y va lo primero.
  - Lo `private` se hereda, pero se usa a través de los métodos de la madre.
  - `@Override` siempre: detecta los nombres mal escritos.
  - `super.metodo()` aprovecha la versión de la madre para ampliarla.
]
