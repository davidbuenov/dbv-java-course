// =============================================================================
// dbv-java-course — Capítulo 16
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("cuando-no-heredar", "Cuándo no heredar", numero: 16, bloque: "Bloque 3. Herencia e interfaces", ensena: (), necesita: ("herencia", "polimorfismo", "composicion", "listas"))

Acabas de aprender a usar un martillo. Este capítulo va de no golpearlo todo.

La herencia tienta porque ahorra código. Pero `extends` no dice «quiero aprovechar tu código»: dice «*soy uno de los tuyos*, y puedes tratarme como tal en cualquier sitio». Si eso no es verdad, los problemas llegan después, y lejos de donde los causaste.

== Prueba 1: dilo en voz alta

«Un informe *es un* paciente». «Un coche *es un* motor». «Un equipo *es una* lista». Suena mal porque está mal. Lo que ocurre es que *tiene*:

#table(
  columns: (1fr, 1fr),
  table.header([Es un → heredar], [Tiene un → un atributo]),
  [Una silla eléctrica es un material], [Un préstamo tiene un material],
  [Un círculo es una figura], [Un coche tiene un motor],
  [Una revista es una publicación], [Una biblioteca tiene publicaciones],
)

#reto("noheredar-clasificar", "modelar", "¿Heredar o tener?",
  opciones: ("es un", "tiene un", "ninguna"),
  piezas: (
    (texto: "Guitarra e Instrumento", acepta: ("es un",), porque: ("es un": "Donde haga falta un instrumento, una guitarra vale.", "tiene un": "No lleva un instrumento dentro: lo es.", "ninguna": "Hay una relación clara.")),
    (texto: "Orquesta y Músico", acepta: ("tiene un",), porque: ("es un": "Una orquesta no es un músico.", "tiene un": "Tiene muchos: una lista de músicos.", "ninguna": "Sin músicos no hay orquesta.")),
    (texto: "Receta e Ingrediente", acepta: ("tiene un",), porque: ("es un": "No se puede echar una receta a la olla.", "tiene un": "Una lista de ingredientes con sus cantidades.", "ninguna": "Están muy relacionados.")),
    (texto: "Avión y Pájaro: los dos vuelan", acepta: ("ninguna",), porque: ("es un": "Un avión no es un pájaro por mucho que vuele.", "tiene un": "Ojalá que no.", "ninguna": "Comparten una *capacidad*. Eso tiene su propia herramienta, y la verás en el próximo capítulo.")),
  ),
  explicacion: "Cuando dos cosas solo comparten algo que *saben hacer*, no son madre e hija.")

== Prueba 2: ¿quieres todo lo que te llevas?

Una pila de platos: se pone encima y se quita de encima. Alguien piensa «esto es casi una lista»:

#codigo("noheredar-pila", ```java
// Pila.java
import java.util.ArrayList;

public class Pila extends ArrayList<String> {
    public void poner(String plato) {
        add(plato);
    }

    public String quitar() {
        return remove(size() - 1);
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Pila pila = new Pila();
        pila.poner("llano");
        pila.poner("hondo");
        pila.add(0, "colado por debajo");
        pila.remove("llano");
        System.out.println(pila);
    }
}
```, ejecutable: true, salida: "[colado por debajo, hondo]")

Al heredar te llevas *todos* los métodos públicos de la madre, también los que rompen tus reglas. Alguien acaba de meter un plato por debajo y de sacar otro de en medio. Con composición solo enseñas lo que quieres:

#codigo("noheredar-pila-bien", ```java
// Pila.java
import java.util.ArrayList;
import java.util.List;

public class Pila {
    private final List<String> platos = new ArrayList<>();

    public void poner(String plato) {
        platos.add(plato);
    }

    public String quitar() {
        return platos.remove(platos.size() - 1);
    }

    public int altura() {
        return platos.size();
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Pila pila = new Pila();
        pila.poner("llano");
        pila.poner("hondo");
        System.out.println(pila.quitar() + ", quedan " + pila.altura());
    }
}
```, ejecutable: true, salida: "hondo, quedan 1")

La clase `Stack` de Java cometió exactamente ese error en los años noventa: hereda de `Vector`, que es una lista. Ya no se puede arreglar sin romper programas ajenos. Hoy se recomienda no usarla.

== Prueba 3: ¿cumple las promesas de la madre?

En matemáticas, un cuadrado es un rectángulo. En código, depende:

#reto("noheredar-cuadrado", "predecir", "¿Qué escribe?", codigo: ```java
// Rectangulo.java
public class Rectangulo {
    protected int ancho = 1;
    protected int alto = 1;

    public void setAncho(int a) {
        ancho = a;
    }

    public void setAlto(int a) {
        alto = a;
    }

    public int area() {
        return ancho * alto;
    }
}
// Cuadrado.java
public class Cuadrado extends Rectangulo {
    @Override
    public void setAncho(int a) {
        ancho = a;
        alto = a;
    }

    @Override
    public void setAlto(int a) {
        ancho = a;
        alto = a;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Rectangulo r = new Cuadrado();
        r.setAncho(5);
        r.setAlto(2);
        System.out.println(r.area());
    }
}
```, respuesta: (imprime: "4"), explicacion: "Quien usa un `Rectangulo` espera 5 × 2 = 10. El cuadrado, para seguir siendo cuadrado, ha cambiado los dos lados. Nadie ha hecho nada «mal», pero la hija rompe lo que la madre prometía. Si los dos fueran inmutables, por ejemplo `record`, no habría conflicto: el problema eran los *setters*.", pistas: ("Contesta el objeto, que es un `Cuadrado`.", "¿Cuánto vale el ancho después de `setAlto(2)`?"))

La regla tiene nombre, *principio de sustitución de Liskov*, y cabe en una línea: *donde sirve la madre, tiene que servir la hija, sin sorpresas*.

== Prueba 4: ¿puede cambiar de papel?

En la asociación hay socias y voluntarios. ¿`Voluntario extends Persona`? ¿Y `Socio extends Persona`? Suena bien hasta que Omar, que es socio, se hace voluntario. Un objeto *no puede cambiar de clase*, ni ser de dos ramas a la vez.

Si algo puede cambiar o acumularse, es un dato:

#codigo("noheredar-roles", ```java
// Persona.java
import java.util.ArrayList;
import java.util.List;

public class Persona {
    private final String nombre;
    private final List<Papel> papeles = new ArrayList<>();

    public Persona(String nombre) {
        this.nombre = nombre;
    }

    public void asumir(Papel p) {
        if (!papeles.contains(p)) {
            papeles.add(p);
        }
    }

    @Override
    public String toString() {
        return nombre + " " + papeles;
    }
}
// Papel.java
public enum Papel {
    SOCIO, VOLUNTARIO
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Persona omar = new Persona("Omar");
        omar.asumir(Papel.SOCIO);
        omar.asumir(Papel.VOLUNTARIO);
        System.out.println(omar);
    }
}
```, ejecutable: true, salida: "Omar [SOCIO, VOLUNTARIO]")

#idea[Ante la duda, *composición*. Es más fácil pasar de «tiene un» a «es un» que al revés. La herencia merece la pena cuando «es un» es verdad para siempre *y además* vas a usar el polimorfismo.]

#dialogo(
  ("baby", "contento", [He hecho `BabyRust extends Nevera`. Así ya sé enfriar.]),
  ("rust", "duda", [¿Y qué más sabes ahora?]),
  ("baby", [Descongelarme, hacer hielo y… que me pongan imanes.]),
  ("rust", "serio", [Heredas todo, hijo. También los imanes.]),
  ("baby", "susto", [¿Y no puedo quedarme solo con lo del frío?]),
  ("rust", "contento", [Ten una nevera. No seas una nevera.]),
)

== ¿Te fías de la IA?

#reto("noheredar-fias", "fias", "Pides una `ListaInvitados` sin repetidos. La IA hereda de `ArrayList` y redefine `add`. La prueba pasa. ¿Te fías?",
  lineas: (1, 12),
  arreglos: (
    (texto: "import java.util.ArrayList;\nimport java.util.List;\n\npublic class ListaInvitados {\n    private final List<String> nombres = new ArrayList<>();\n\n    public boolean add(String nombre) {\n        boolean nuevo = !nombres.contains(nombre);\n        if (nuevo) {\n            nombres.add(nombre);\n        }\n        return nuevo;\n    }\n\n    public int size() {\n        return nombres.size();\n    }\n}", bien: true, porque: "Solo existe una puerta, y tiene portero."),
    (texto: "import java.util.ArrayList;\n\npublic class ListaInvitados extends ArrayList<String> {\n    @Override\n    public boolean add(String nombre) {\n        remove(nombre);\n        return super.add(nombre);\n    }\n}", porque: "Sigue habiendo otras puertas: `add(0, nombre)`, `addAll`, `set`…"),
    (texto: "import java.util.ArrayList;\n\npublic class ListaInvitados extends ArrayList<String> {\n    @Override\n    public int size() {\n        return super.size() / 2;\n    }\n}", porque: "Esto no evita repetidos: falsea la cuenta."),
  ),
  pistas: ("¿De cuántas maneras se puede añadir algo a un `ArrayList`?",),
  explicacion: "`add(nombre)` está vigilado, pero `add(0, nombre)` es otro método heredado y nadie lo vigila. Tapar los agujeros uno a uno es una carrera perdida: Java puede añadir métodos nuevos en la próxima versión, y de hecho lo hace.")

#ejercicio("noheredar-agenda", "Desheredar",
  enunciado: "`Agenda extends ArrayList<String>` guarda citas como textos y no admite más de 3. Alguien se la salta con `add(0, …)`. Reescríbela con composición:\n- `apuntar(cita)`: `false` si ya hay 3;\n- `tachar(cita)`: `false` si no estaba;\n- `cuantas()`;\n- `citas()`: una copia de las citas.\nNo debe quedar ninguna otra forma de cambiarla.",
  disena: "Escribe la lista de lo que se puede hacer con la agenda *desde fuera*. Nada más debe ser público.",
  pistas: ("Un atributo `private final List<String>`.", "`lista.remove(cita)` devuelve si estaba.", "`new ArrayList<>(citas)` hace la copia."))

#pide-ia([«¿Alguna de mis clases hereda solo para aprovechar código?»], [Aceptar un `extends ArrayList` o un `extends HashMap` porque «queda más corto».])

#resumen[
  - `extends` es una promesa: soy uno de los tuyos, siempre.
  - Si suena raro decir «es un», usa un atributo.
  - Al heredar te llevas todo lo público, también lo que rompe tus reglas.
  - La hija debe servir donde sirva la madre, sin sorpresas.
  - Lo que puede cambiar o acumularse es un dato, no una clase.
]
