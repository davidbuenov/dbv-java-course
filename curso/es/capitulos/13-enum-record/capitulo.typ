// =============================================================================
// dbv-java-course — Capítulo 13
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("enum-record", "Valores con nombre: enum y record", numero: 13, bloque: "Bloque 2. Pensar en objetos", ensena: ("enum", "record", "tostring"), necesita: ("clases", "switch", "listas", "static"))

Una silla puede estar libre, prestada o en el taller. ¿Cómo se guarda eso?

Con dos `boolean`, `prestada` y `enTaller`, puede salir una silla prestada *y* en el taller a la vez. Con un texto, alguien escribirá `"Taller"`, otro `"taller"` y un tercero `"tayer"`. Java tragará con todo.

== enum: solo estos valores

#codigo("enum-estado", ```java
// Estado.java
public enum Estado {
    LIBRE, PRESTADO, EN_TALLER
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Estado estado = Estado.LIBRE;
        estado = Estado.PRESTADO;
        System.out.println(estado);
        System.out.println(estado == Estado.PRESTADO);
        for (Estado e : Estado.values()) {
            System.out.println("- " + e);
        }
    }
}
```, ejecutable: true, salida: "PRESTADO\ntrue\n- LIBRE\n- PRESTADO\n- EN_TALLER")

`Estado` es un tipo con *tres valores posibles y ninguno más*. `Estado.TAYER` no compila: el error aparece mientras escribes y no un martes por la tarde con la silla perdida.

Se comparan con `==` sin miedo. De cada valor existe un solo objeto, así que aquí comparar direcciones es justo lo correcto.

Con `switch` hacen muy buena pareja:

#codigo("enum-switch", ```java
// Dia.java
public enum Dia {
    LUNES, MARTES, MIERCOLES, JUEVES, VIERNES, SABADO, DOMINGO
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(horario(Dia.SABADO));
        System.out.println(horario(Dia.MARTES));
    }

    static String horario(Dia dia) {
        return switch (dia) {
            case SABADO -> "de 10 a 13";
            case DOMINGO -> "cerrado";
            case LUNES, MARTES, MIERCOLES, JUEVES, VIERNES -> "de 9 a 18";
        };
    }
}
```, ejecutable: true, salida: "de 10 a 13\nde 9 a 18")

No hay `default`, y es a propósito. Como están todos los días, Java lo acepta. Si mañana añades un valor al `enum`, este `switch` *dejará de compilar* y te llevará de la mano al sitio que falta. Un `default` te habría dejado sin ese aviso.

#reto("enum-switch-falta", "predecir", "Se añade el estado `PERDIDO` y nadie toca el método. ¿Compila?", codigo: ```java
// Estado.java
public enum Estado {
    LIBRE, PRESTADO, EN_TALLER, PERDIDO
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(aviso(Estado.LIBRE));
    }

    static String aviso(Estado e) {
        return switch (e) {
            case LIBRE -> "Llévatela";
            case PRESTADO -> "Vuelve otro día";
            case EN_TALLER -> "La están arreglando";
        };
    }
}
```, respuesta: (compila: false), explicacion: "`the switch expression does not cover all possible input values`. Falta `PERDIDO`. Es una molestia estupenda: el compilador te da la lista de sitios que tienes que revisar.", pistas: ("Este `switch` tiene que devolver un texto siempre. ¿Y si llega `PERDIDO`?",))

== Un enum también sabe cosas

Es una clase, así que puede tener atributos, constructor y métodos:

#codigo("enum-atributos", ```java
// Talla.java
public enum Talla {
    S(48), M(55), L(62);

    private final int centimetros;

    Talla(int centimetros) {
        this.centimetros = centimetros;
    }

    public int getCentimetros() {
        return centimetros;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(Talla.M.getCentimetros());
        Talla elegida = Talla.valueOf("L");
        System.out.println(elegida + ": " + elegida.getCentimetros() + " cm");
    }
}
```, ejecutable: true, salida: "55\nL: 62 cm")

Los valores se crean solos una vez; por eso su constructor no se llama con `new`. `valueOf` convierte un texto en su valor, y se queja si no existe.

#ojo[`ordinal()` da el puesto de un valor en la lista: 0, 1, 2. No lo guardes ni hagas cuentas con él. El día que alguien ordene los valores alfabéticamente, tus datos cambiarán de significado.]

== record: datos que viajan juntos

A veces una clase solo guarda unos datos. Una coordenada, una nota, un par de fechas. Escribir atributos, constructor y getters para eso es puro papeleo. Un `record` lo resume en una línea:

#codigo("record-punto", ```java
// Punto.java
public record Punto(int x, int y) { }
// Main.java
public class Main {
    public static void main(String[] args) {
        Punto a = new Punto(3, 4);
        Punto b = new Punto(3, 4);
        System.out.println(a.x());
        System.out.println(a);
        System.out.println(a.equals(b));
        System.out.println(a == b);
    }
}
```, ejecutable: true, salida: "3\nPunto[x=3, y=4]\ntrue\nfalse")

Java te regala:

- un constructor con todos los datos;
- un método por dato, `x()`, sin el `get`;
- una forma decente de escribirse con `println`;
- un `equals` que compara *todos los datos*.

Compáralo con tus clases: un `println` de un `Material` escribe algo como `Material@1b28cdfa`. En el capítulo 14 aprenderás a arreglarlo.

Los datos de un `record` son `final`: no cambian. Si quieres otro punto, creas otro. Y puede tener métodos, que es donde se vuelve interesante:

#codigo("record-metodos", ```java
// Tramo.java
public record Tramo(int desde, int hasta) {
    public int dias() {
        return hasta - desde + 1;
    }

    public boolean chocaCon(Tramo otro) {
        return desde <= otro.hasta && otro.desde <= hasta;
    }

    public Tramo ampliado(int mas) {
        return new Tramo(desde, hasta + mas);
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Tramo reserva = new Tramo(10, 14);
        System.out.println(reserva.dias());
        System.out.println(reserva.chocaCon(new Tramo(14, 20)));
        System.out.println(reserva.ampliado(2));
        System.out.println(reserva);
    }
}
```, ejecutable: true, salida: "5\ntrue\nTramo[desde=10, hasta=16]\nTramo[desde=10, hasta=14]")

`ampliado` no cambia la reserva: devuelve otra. El original sigue intacto, y nadie que lo tenga guardado se llevará un susto.

== ¿Cuál uso?

#reto("enum-record-cual", "modelar", "Para cada cosa, ¿qué elegirías?",
  opciones: ("enum", "record", "clase normal"),
  piezas: (
    (texto: "Los palos de la baraja", acepta: ("enum",), porque: ("enum": "Son cuatro, se conocen de antemano y no habrá más.", "record": "Un record permitiría inventar el palo «cucharas».", "clase normal": "Permitiría crear palos nuevos.")),
    (texto: "Una medida: 36.8 y su unidad", acepta: ("record",), porque: ("enum": "Hay infinitas medidas posibles.", "record": "Dos datos juntos que no cambian. Si mides otra vez, es otra medida.", "clase normal": "Funciona, con cuatro veces más código.")),
    (texto: "Una cuenta bancaria", acepta: ("clase normal",), porque: ("enum": "Se abren cuentas todos los días.", "record": "El saldo cambia, y un record no puede cambiar.", "clase normal": "Tiene estado que cambia y reglas que vigilar.")),
    (texto: "El nivel de una alarma: baja, media o alta", acepta: ("enum",), porque: ("enum": "Lista corta y cerrada.", "record": "No hay varios datos que juntar.", "clase normal": "Con un `enum`, el compilador vigila que no falte ningún caso.")),
  ),
  explicacion: "Lista cerrada de opciones: `enum`. Datos que no cambian: `record`. Algo que cambia y tiene reglas: clase normal.")

#dialogo(
  ("rust", [¿Cómo está el depósito de aceite?]),
  ("baby", "contento", [`"regulín"`.]),
  ("rust", "serio", [Acordamos tres valores: `LLENO`, `MEDIO` y `VACIO`.]),
  ("baby", "duda", [¿Y no hay `REGULIN`?]),
  ("rust", [No compila.]),
  ("baby", [Pues qué poco expresivo es Java.]),
)

== ¿Te fías de la IA?

#reto("enum-fias", "fias", "Una IA escribe `Semaforo.siguiente(color)`: de verde a ámbar, de ámbar a rojo y de rojo a verde. ¿Te fías?",
  lineas: (6, 6),
  arreglos: (
    (texto: "        return colores[(actual.ordinal() + 1) % colores.length];", bien: true, porque: "El resto hace que, después del último, se vuelva al 0."),
    (texto: "        return colores[actual.ordinal()];", porque: "Devuelve el mismo color: el semáforo no cambia nunca."),
    (texto: "        return colores[actual.ordinal() - 1];", porque: "Va al revés y se sale por el principio."),
  ),
  pistas: ("La prueba comprueba verde y ámbar.", "¿Qué hay después del último?"),
  explicacion: "En rojo, `ordinal() + 1` vale 3 y el array tiene 3 elementos: del 0 al 2. Se sale. El último de cualquier lista merece siempre su propia prueba. Y un `switch` con los tres casos habría sido más claro que hacer cuentas con `ordinal`.")

#ejercicio("enum-ppt", "Piedra, papel, tijera",
  enunciado: "Completa el `enum` `Jugada` con `PIEDRA`, `PAPEL` y `TIJERA` y dos métodos:\n- `ganaA(otra)`: la piedra gana a la tijera, la tijera al papel y el papel a la piedra.\n- `contra(otra)`: devuelve «gana», «pierde» o «empate».",
  disena: "¿Cuántas combinaciones hay? ¿Cuántas de ellas necesitas escribir?",
  pistas: ("Dentro del `enum`, `this` es la jugada actual.", "Un `switch (this)` puede devolver a quién gana cada una. Luego compara.", "Si no gana y no es la misma, pierde."))

#ejercicio("record-gasto", "Las cuentas del viaje",
  enunciado: "Un `Gasto` tiene concepto, categoría y céntimos. Escribe:\n- el `enum` `Categoria`: `TRANSPORTE`, `COMIDA`, `OTROS`;\n- el `record` `Gasto`, con un método `esCaro()` que dice si pasa de 5000 céntimos;\n- en `Viaje`, `total(categoria)`, la suma en céntimos de los gastos de una categoría, y `mayor()`, el gasto más caro o `null` si no hay.",
  disena: "¿Por qué el gasto puede ser un `record` y el viaje no?",
  pistas: ("Las categorías se comparan con `==`.", "Los datos del `record` se piden con `gasto.centimos()`."))

#pide-ia([«En mi clase uso textos para esto. ¿Qué valores ves que estén repetidos y deberían ser un `enum`?»], [Que convierta en `record` todas tus clases «para modernizarlas». Las que cambian de estado dejarían de funcionar.])

#resumen[
  - `enum`: un tipo con una lista cerrada de valores. Se comparan con `==`.
  - Un `switch` sobre un `enum`, sin `default`, avisa cuando falta un caso.
  - `record`: datos juntos que no cambian, con constructor, `equals` y texto de regalo.
  - Un `record` no se modifica: se crea otro.
  - Lo que cambia y tiene reglas sigue siendo una clase.
]
