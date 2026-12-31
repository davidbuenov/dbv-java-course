// =============================================================================
// dbv-java-course — Capítulo 09
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("primera-clase", "Del diseño al código: tu primera clase", numero: 9, bloque: "Bloque 2. Pensar en objetos", ensena: ("clases", "objetos", "constructor", "this"), necesita: ("diseno", "metodos", "variables"))

El diseño de `Material` ya está hecho: sabe su código, su peso y si está prestado; dice si está libre, se presta y se devuelve. Pasarlo a Java es casi una traducción:

#table(
  columns: (1fr, 1fr),
  table.header([En el diseño], [En Java]),
  [El nombre de la clase], [`public class Material { … }`],
  [Lo que *sabe*], [*atributos*: variables de cada objeto],
  [Lo que *hace*], [*métodos*, sin `static`],
  [Cómo empieza], [un *constructor*],
)

#codigo("primera-clase-material", ```java
// Material.java
public class Material {
    private String codigo;
    private double peso;
    private boolean prestado;

    public Material(String codigo, double peso) {
        this.codigo = codigo;
        this.peso = peso;
        this.prestado = false;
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

    public String getCodigo() {
        return codigo;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Material silla = new Material("S-07", 14.5);
        Material muleta = new Material("M-02", 0.8);
        silla.prestar();
        System.out.println(silla.getCodigo() + " libre: " + silla.estaLibre());
        System.out.println(muleta.getCodigo() + " libre: " + muleta.estaLibre());
    }
}
```, ejecutable: true, salida: "S-07 libre: false\nM-02 libre: true")

Son dos ficheros, uno por clase, y en el editor cada uno tiene su pestaña. `Material` describe cómo son los materiales. `Main` los usa.

== Crear objetos: new

`new Material("S-07", 14.5)` hace tres cosas: reserva sitio en la memoria, ejecuta el constructor y entrega el objeto recién hecho. Cada `new` crea *uno distinto*, con sus propios atributos:

#diagrama("primera-clase-d1", "Dos objetos de la misma clase", (
  (leyenda: "Tras el primer new hay un objeto Material en @1, con código S-07, peso 14.5 y prestado false. La variable silla apunta a él.", stack: ((titulo: "main"), ("silla", "@1", "nueva")), heap: ((dir: "@1", clase: "Material", campos: (("codigo", "\"S-07\""), ("peso", "14.5"), ("prestado", "false")), marca: "nuevo"),)),
  (leyenda: "El segundo new crea otro objeto en @2, con sus propios valores: M-02 y 0.8.", stack: ((titulo: "main"), ("silla", "@1"), ("muleta", "@2", "nueva")), heap: ((dir: "@1", clase: "Material", campos: (("codigo", "\"S-07\""), ("peso", "14.5"), ("prestado", "false"))), (dir: "@2", clase: "Material", campos: (("codigo", "\"M-02\""), ("peso", "0.8"), ("prestado", "false")), marca: "nuevo"))),
  (leyenda: "silla.prestar() cambia el atributo prestado del objeto @1. El de la muleta sigue en false.", stack: ((titulo: "main"), ("silla", "@1"), ("muleta", "@2")), heap: ((dir: "@1", clase: "Material", campos: (("codigo", "\"S-07\""), ("peso", "14.5"), ("prestado", "true", "cambia"))), (dir: "@2", clase: "Material", campos: (("codigo", "\"M-02\""), ("peso", "0.8"), ("prestado", "false"))))),
))

El *constructor* se llama igual que la clase y no lleva tipo de resultado, ni siquiera `void`. Su trabajo es que el objeto nazca *completo*: nadie debería poder crear un material sin código.

== this: «yo»

Dentro del constructor hay dos cosas llamadas `codigo`: el parámetro y el atributo. `this.codigo` es «*mi* código», el del objeto que se está construyendo. Sin `this`, gana el parámetro:

#reto("primera-clase-this", "predecir", "¿Qué escribe?", codigo: ```java
// Perro.java
public class Perro {
    private String nombre;
    private int edad;

    public Perro(String nombre, int edad) {
        nombre = nombre;
        this.edad = edad;
    }

    public String ficha() {
        return nombre + ", " + edad;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Perro p = new Perro("Tuerca", 4);
        System.out.println(p.ficha());
    }
}
```, respuesta: (imprime: "null, 4"), explicacion: "`nombre = nombre` guarda el parámetro en sí mismo. El atributo se queda como nació: `null`, que significa «ningún objeto». La edad sí llega, porque lleva `this`.", pistas: ("¿Quién es `nombre` en cada lado del `=`?", "Un atributo de texto al que nadie da valor vale `null`."))

Los atributos, a diferencia de las variables locales, tienen valor aunque no se lo des: `0`, `false` o `null`. Es cómodo y peligroso: un olvido no da error.

== Privado por defecto

Los atributos llevan `private`: solo se tocan *desde dentro de la clase*. Si `Main` intenta `silla.prestado = false;`, no compila.

¿Por qué tanto secreto? Porque así las reglas viven en un solo sitio. Mira qué pasa cuando no:

#codigo("primera-clase-hucha", ```java
// Hucha.java
public class Hucha {
    private int centimos;

    public void meter(int cantidad) {
        if (cantidad > 0) {
            centimos += cantidad;
        }
    }

    public boolean sacar(int cantidad) {
        boolean sePuede = cantidad > 0 && cantidad <= centimos;
        if (sePuede) {
            centimos -= cantidad;
        }
        return sePuede;
    }

    public int getCentimos() {
        return centimos;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Hucha hucha = new Hucha();
        hucha.meter(500);
        System.out.println(hucha.sacar(800));
        System.out.println(hucha.sacar(200));
        System.out.println(hucha.getCentimos());
    }
}
```, ejecutable: true, salida: "false\ntrue\n300")

Pase lo que pase fuera, `centimos` *nunca será negativo*. Si el atributo fuera público, cualquier línea de cualquier clase podría escribir `hucha.centimos = -40`, y a buscar quién ha sido. Esto se llama *encapsular*.

Esta clase no tiene constructor. Si no escribes ninguno, Java pone uno vacío. En cuanto escribes uno, el vacío desaparece.

== Getters y setters, con cabeza

Un *getter* deja ver un dato: `getCodigo()`. Un *setter* deja cambiarlo: `setTelefono(…)`. Los editores los generan con un clic, para todos los atributos. No lo hagas:

- ¿Alguien de fuera necesita *ver* ese dato? Entonces, getter.
- ¿Tiene sentido *cambiarlo* sin más? El teléfono de Omar, sí. El código de una silla, no: es el que lleva pegado. No pongas setter.
- ¿El cambio tiene un nombre en el problema? Entonces usa ese nombre. `silla.prestar()` dice mucho más que `silla.setPrestado(true)`.

#reto("primera-clase-setters", "modelar", "Una clase `Bombilla` sabe su potencia, si está encendida y cuántas horas lleva funcionando. ¿Qué pondrías para cada cosa?",
  opciones: ("solo se ve", "un método con nombre propio", "getter y setter"),
  piezas: (
    (texto: "La potencia", acepta: ("solo se ve",), porque: ("solo se ve": "Viene de fábrica. Se da en el constructor y no cambia.", "un método con nombre propio": "¿Qué acción sería? Una bombilla no cambia de potencia.", "getter y setter": "Con un setter, una bombilla de 5 W podría pasar a 5000 W sin cambiarla.")),
    (texto: "Si está encendida", acepta: ("un método con nombre propio",), porque: ("solo se ve": "Entonces nadie podría encenderla.", "un método con nombre propio": "`encender()` y `apagar()`. Se entiende y, si mañana encenderla suma un uso, hay dónde ponerlo.", "getter y setter": "`setEncendida(true)` funciona, pero es una orden disfrazada de dato.")),
    (texto: "Las horas de uso", acepta: ("solo se ve",), porque: ("solo se ve": "Las cuenta la propia bombilla. Desde fuera se consultan.", "un método con nombre propio": "Las horas suben solas con el uso; no se le ordena.", "getter y setter": "Cualquiera podría rejuvenecer la bombilla escribiendo un 0.")),
  ),
  explicacion: "Cada método público es una promesa: alguien lo usará y ya no podrás quitarlo tranquilamente. Empieza por pocos.")

== ¿Con static o sin static?

`silla.estaLibre()` necesita *una silla*: la pregunta no tiene sentido sin decir cuál. Por eso no lleva `static`. Los métodos del capítulo 5, como `esPrimo(7)`, no necesitan ningún objeto y por eso lo llevaban. En el capítulo 11 lo rematamos.

#dialogo(
  ("baby", "contento", [He hecho público el nivel de aceite. Así cualquiera me puede rellenar.]),
  ("rust", [¿Cualquiera?]),
  ("baby", [El vecino me ha puesto 900. De un depósito de 5.]),
  ("rust", "serio", [¿Y qué dice tu método `rellenar`?]),
  ("baby", "duda", [Que no pasa de 5. Pero no lo ha usado, ha ido directo al atributo.]),
  ("rust", "contento", [Trae una fregona. Y pon `private`.]),
)

== ¿Te fías de la IA?

#reto("primera-clase-fias", "fias", "Le pides a una IA una clase `Bonobus` con saldo en céntimos: se recarga y se paga con ella. Te la da con una prueba que pasa. ¿Te fías?",
  lineas: (5, 5),
  arreglos: (
    (texto: "        euros += saldo;", porque: "Cambia el parámetro, que es una copia y desaparece al terminar el método. El saldo ni se entera."),
    (texto: "        saldo += euros * 100;", bien: true, porque: "Suma lo nuevo a lo que ya había."),
    (texto: "        saldo = saldo * euros;", porque: "Con saldo 0, recargues lo que recargues, sigue en 0."),
  ),
  pistas: ("La prueba recarga una sola vez, con el bono recién creado.", "¿Qué pasa si recargas 10 € y mañana otros 5 €?"),
  explicacion: "`saldo = euros * 100` tira lo que había en el bono y pone lo nuevo. Con el bono vacío no se nota. Los objetos recuerdan: para probarlos hay que hacer *varias cosas seguidas* con el mismo objeto, no solo una.")

== Dibujarlo

Para enseñar una clase sin enseñar el código se usa un recuadro estándar, de un lenguaje de diagramas llamado *UML*. Lo verás en todas partes:

```text
┌──────────────────────────┐
│         Material         │
├──────────────────────────┤
│ - codigo: String         │
│ - peso: double           │
│ - prestado: boolean      │
├──────────────────────────┤
│ + estaLibre(): boolean   │
│ + prestar(): void        │
│ + devolver(): void       │
└──────────────────────────┘
```

Arriba el nombre, en medio lo que sabe y abajo lo que hace. `-` es privado y `+`, público. Es la misma tabla que ya hacías, con otro traje.

#ejercicio("primera-clase-cancion", "Una canción que cuenta",
  enunciado: "Escribe la clase `Cancion`. Nace con un título y una duración en segundos, y con cero reproducciones. Se le puede pedir:\n- `reproducir()`: suma una reproducción.\n- `getReproducciones()`.\n- `duracionEnTexto()`: «3:05» para 185 segundos. Los segundos, siempre con dos cifras.\nEl título y la duración no cambian nunca.",
  disena: "Antes de abrir el editor: ¿qué sabe una canción y qué hace? ¿Qué se puede ver desde fuera y qué se puede cambiar?",
  pistas: ("Tres atributos privados y un constructor con dos parámetros.", "Minutos: `segundos / 60`. Lo que sobra: `segundos % 60`.", "Si lo que sobra es menor que 10, falta un «0» delante."))

#ejercicio("primera-clase-ascensor", "El ascensor que no se pasa",
  enunciado: "Un `Ascensor` se crea con el número de plantas del edificio y empieza en la planta 0. Las plantas van de la 0 a la última: con 5 plantas, de la 0 a la 4.\n- `subir()` y `bajar()` se mueven una planta, y no hacen nada si no se puede.\n- `irA(planta)` va directo y devuelve `true`; si esa planta no existe, no se mueve y devuelve `false`.\n- `getPlanta()` dice dónde está.",
  disena: "¿Qué tiene que recordar el ascensor? ¿Qué no puede ocurrir nunca, llamen a lo que llamen desde fuera?",
  pistas: ("Necesita recordar dos cosas: dónde está y cuántas plantas hay.", "Escribe primero la regla «esta planta existe» en un método privado y úsala en los tres sitios."))

#pide-ia([«Esta es mi clase. ¿Qué podría hacer alguien desde fuera para dejarla en un estado absurdo?»], [Que te genere la clase entera con todos sus getters y setters. Lo hará encantada, y te sobrarán la mitad.])

#resumen[
  - Atributos `private` para lo que sabe, métodos para lo que hace y un constructor para nacer completa.
  - `new` crea un objeto distinto cada vez. `this` es «yo, este objeto».
  - Las reglas se guardan dentro de la clase: así no se las puede saltar nadie.
  - Ni getters ni setters por costumbre. Mejor métodos con nombre del problema.
  - A los objetos se les prueba con varias acciones seguidas.
]
