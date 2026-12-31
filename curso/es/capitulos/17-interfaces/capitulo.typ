// =============================================================================
// dbv-java-course — Capítulo 17
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("interfaces", "Contratos: clases abstractas e interfaces", numero: 17, bloque: "Bloque 3. Herencia e interfaces", ensena: ("abstract", "interfaces"), necesita: ("herencia", "polimorfismo", "override"))

En el capítulo 15 quedó un cabo suelto: `Figura` tenía un método `area()` que devolvía 0. ¿Una figura de área 0? Es mentira. Lo honrado sería decir «toda figura tiene área, pero *no sé cuál* hasta que me digas qué figura es».

== Clases abstractas

#codigo("interfaces-abstracta", ```java
// Figura.java
public abstract class Figura {
    private final String color;

    public Figura(String color) {
        this.color = color;
    }

    public abstract double area();

    public String ficha() {
        return color + ", " + area() + " cm2";
    }
}
// Cuadrado.java
public class Cuadrado extends Figura {
    private final double lado;

    public Cuadrado(String color, double lado) {
        super(color);
        this.lado = lado;
    }

    @Override
    public double area() {
        return lado * lado;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Figura f = new Cuadrado("rojo", 3);
        System.out.println(f.ficha());
    }
}
```, ejecutable: true, salida: "rojo, 9.0 cm2")

`abstract` en un método: «no tiene cuerpo, lo pondrán mis hijas». Una clase con algún método así tiene que ser `abstract`, y de ella *no se pueden crear objetos*: `new Figura("rojo")` no compila. ¿Qué área tendría?

Fíjate en `ficha()`: está terminada y usa `area()`, que aún no existe. La madre pone lo común y deja huecos con nombre para lo que cambia.

#reto("interfaces-falta", "predecir", "¿Compila?", codigo: ```java
abstract class Bebida {
    abstract int grados();
}

class Te extends Bebida {
    int minutos() {
        return 4;
    }
}

class Main {
    public static void main(String[] args) {
        Bebida b = new Te();
        System.out.println(b.grados());
    }
}
```, respuesta: (compila: false), explicacion: "`Te is not abstract and does not override abstract method grados()`. `Te` prometió ser una bebida y no ha rellenado el hueco. O lo rellena, o se declara también `abstract`.", pistas: ("¿Quién ha escrito el cuerpo de `grados()`?",))

== Interfaces: lo que se sabe hacer

Un avión y un pájaro vuelan. Una factura y una foto se imprimen. No son familia, pero comparten una *capacidad*. Eso es una *interfaz*: una lista de métodos, sin decir cómo se hacen.

#codigo("interfaces-reparable", ```java
// Reparable.java
public interface Reparable {
    int minutosDeTaller();
}
// Muleta.java
public class Muleta implements Reparable {
    @Override
    public int minutosDeTaller() {
        return 5;
    }
}
// Cafetera.java
public class Cafetera implements Reparable {
    private final int anios;

    public Cafetera(int anios) {
        this.anios = anios;
    }

    @Override
    public int minutosDeTaller() {
        return 20 + anios * 10;
    }
}
// Main.java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        List<Reparable> taller = List.of(new Muleta(), new Cafetera(6));
        int total = 0;
        for (Reparable r : taller) {
            total += r.minutosDeTaller();
        }
        System.out.println("Trabajo para " + total + " minutos");
    }
}
```, ejecutable: true, salida: "Trabajo para 85 minutos")

`implements` es *firmar un contrato*: me comprometo a tener estos métodos. A cambio, me tratan como `Reparable` en cualquier sitio. El taller arregla muletas y la cafetera de la oficina sin saber qué son.

Los métodos de una interfaz son `public` aunque no lo pongas. Por eso, al escribirlos en la clase, *el `public` es obligatorio*: olvidarlo es un error muy habitual.

== Una madre, muchos contratos

Una clase tiene una sola madre, pero puede firmar todos los contratos que quiera:

```java
public class SillaElectrica extends Material implements Reparable, Recargable
```

#table(
  columns: (1fr, 1fr, 1fr),
  table.header([], [Clase abstracta], [Interfaz]),
  [Dice…], [qué *eres*], [qué *sabes hacer*],
  [Atributos], [sí], [no (solo constantes)],
  [Métodos terminados], [sí], [solo `default`],
  [Constructor], [sí], [no],
  [¿Cuántas?], [una], [las que quieras],
  [Úsala para…], [compartir código en una familia], [un contrato entre cosas distintas],
)

¿Dudas? Empieza por la interfaz. Obliga a menos.

== default: un regalo del contrato

Una interfaz puede traer métodos ya hechos, que se apoyan en los que promete:

#codigo("interfaces-default", ```java
// Medible.java
public interface Medible {
    double valor();

    default boolean pasaDe(double limite) {
        return valor() > limite;
    }
}
// Ruido.java
public record Ruido(double valor) implements Medible {
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Medible obra = new Ruido(82.5);
        System.out.println(obra.pasaDe(65));
    }
}
```, ejecutable: true, salida: "true")

Fíjate en el `record`: su dato `valor` ya genera el método `valor()`, y el contrato queda cumplido sin escribir nada. Los `default` sirven también para ampliar una interfaz sin romper las clases que ya la habían firmado.

== Programar contra el contrato

`List<String> compra = new ArrayList<>();`. Llevas cinco capítulos escribiendo esto, y ahora lo puedes leer: `List` es una interfaz y `ArrayList`, una clase que la cumple. La variable se declara con el contrato, y solo el `new` dice qué clase concreta es. Si un día conviene otra, cambia *una palabra*.

Hay otra ventaja: las pruebas. Si `Alarma` necesita un `Reloj`, en el programa le das el de verdad y en las pruebas, uno falso que siempre marca las tres:

#codigo("interfaces-reloj", ```java
// Reloj.java
public interface Reloj {
    int hora();
}
// RelojParado.java
public class RelojParado implements Reloj {
    private final int hora;

    public RelojParado(int hora) {
        this.hora = hora;
    }

    @Override
    public int hora() {
        return hora;
    }
}
// Alarma.java
public class Alarma {
    private final Reloj reloj;

    public Alarma(Reloj reloj) {
        this.reloj = reloj;
    }

    public String mensaje() {
        return reloj.hora() < 7 ? "Shhh" : "¡Arriba!";
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(new Alarma(new RelojParado(3)).mensaje());
        System.out.println(new Alarma(new RelojParado(9)).mensaje());
    }
}
```, ejecutable: true, salida: "Shhh\n¡Arriba!")

(`condición ? a : b` es un `if` que da un valor: si se cumple, `a`; si no, `b`. Para casos cortos como este.)

#reto("interfaces-modelar", "modelar", "En una casa domótica, ¿qué usarías?",
  opciones: ("clase abstracta", "interfaz", "un atributo"),
  piezas: (
    (texto: "«Se puede encender»: lámparas, la tele, el riego", acepta: ("interfaz",), porque: ("clase abstracta": "¿Qué código comparten una lámpara y un aspersor?", "interfaz": "Cosas sin parentesco que saben hacer lo mismo.", "un atributo": "Encenderse es algo que hacen, no un dato.")),
    (texto: "Los sensores: todos guardan sus lecturas igual, pero cada uno lee a su manera", acepta: ("clase abstracta",), porque: ("clase abstracta": "Una familia de verdad, con código común y un hueco: `leer()`.", "interfaz": "Tendrías que repetir en cada uno cómo se guardan las lecturas.", "un atributo": "Hay comportamiento distinto en cada tipo.")),
    (texto: "La habitación donde está cada aparato", acepta: ("un atributo",), porque: ("clase abstracta": "Un aparato no es una habitación.", "interfaz": "No es algo que sepa hacer.", "un atributo": "Es un dato, y además puede cambiar.")),
  ),
  explicacion: "Familia con código común: clase abstracta. Capacidad: interfaz. Dato: atributo.")

#dialogo(
  ("rust", [Firma aquí. «Me comprometo a `recogerCuarto()`».]),
  ("baby", "duda", [¿Dice cómo?]),
  ("rust", [No. Una interfaz dice qué, no cómo.]),
  ("baby", "contento", [Hecho. Todo debajo de la cama.]),
  ("rust", "serio", [El contrato se cumple. Las pruebas, ya veremos.]),
)

== ¿Te fías de la IA?

#reto("interfaces-fias", "fias", "Pides una clase `Cronometro` que cumpla la interfaz `Reiniciable`: tras `reiniciar()`, como recién creado. La prueba pasa. ¿Te fías?",
  lineas: (24, 24),
  arreglos: (
    (texto: "        segundos = 0;\n        vueltas = 0;", bien: true, porque: "Recién creado significa todo como al principio, vueltas incluidas."),
    (texto: "        vueltas = 0;", porque: "Ahora se olvida de los segundos."),
    (texto: "        new Cronometro();", porque: "Crea otro cronómetro y lo tira. El tuyo sigue igual."),
  ),
  pistas: ("¿Cuántos atributos tiene un cronómetro?", "El contrato dice «como recién creado»."),
  explicacion: "Compila y firma el contrato, pero lo cumple a medias: las vueltas no se ponen a cero. El compilador comprueba que el método *existe*, no que haga lo prometido. Eso solo lo comprueban las pruebas.")

#ejercicio("interfaces-tarifas", "Tarifas a la carta",
  enunciado: "Un aparcamiento cobra de distintas maneras. La interfaz `Tarifa` promete `int coste(int minutos)`, en céntimos.\n- `TarifaPorMinuto`: se crea con los céntimos por minuto.\n- `TarifaPlana`: se crea con un precio fijo, estés lo que estés; 0 minutos cuestan 0.\n- `Parking` se crea con una `Tarifa`; `salir(minutos)` devuelve lo que se paga y lo acumula en `recaudado()`. `cambiarTarifa(tarifa)` la cambia para los siguientes.",
  disena: "¿Qué sabe `Parking` de cómo se calcula el precio? ¿Y qué habría que tocar para una tarifa de noche?",
  pistas: ("`Parking` guarda un atributo de tipo `Tarifa`, no de una clase concreta.", "Aquí el cálculo cambia con el programa en marcha: por eso es un atributo y no una subclase de `Parking`."))

#ejercicio("interfaces-avisos", "Avisar a quien toca",
  enunciado: "Clase abstracta `Aviso`: tiene un destinatario y un método ya hecho, `texto()`, que devuelve «Para Omar: » seguido de `cuerpo()`, que es abstracto.\n- `AvisoRetraso`: se crea con destinatario, código y días. Cuerpo: «devuelve S-07, llevas 12 días de retraso».\n- `AvisoRecogida`: con destinatario y código. Cuerpo: «ya puedes recoger M-02».\n`AvisoRetraso` cumple además la interfaz `Urgente`, con `esUrgente()`: a partir de 15 días de retraso.",
  disena: "¿Qué frase es igual en todos los avisos? Esa va en la madre.",
  pistas: ("`texto()` termina así: `+ cuerpo()`.", "`public class AvisoRetraso extends Aviso implements Urgente`."))

#pide-ia([«¿Qué interfaz sacarías de estas dos clases? Dime solo el nombre y los métodos»; el código, tú.], [Una interfaz para cada clase «por si acaso». Un contrato que solo firma una parte es papeleo.])

#resumen[
  - `abstract`: la madre deja huecos que las hijas rellenan. No se crean objetos de ella.
  - Una interfaz es un contrato: dice qué, no cómo. Se firman varios con `implements`.
  - Clase abstracta, para una familia con código común. Interfaz, para una capacidad.
  - Declara las variables con el contrato: `List`, no `ArrayList`.
  - El compilador mira que el método esté; que haga lo prometido lo miran las pruebas.
]
