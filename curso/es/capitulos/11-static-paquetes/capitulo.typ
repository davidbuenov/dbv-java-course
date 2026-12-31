// =============================================================================
// dbv-java-course — Capítulo 11
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("static-paquetes", "Lo que es de todos: static, constantes y paquetes", numero: 11, bloque: "Bloque 2. Pensar en objetos", ensena: ("static", "final", "paquetes", "import"), necesita: ("clases", "objetos", "referencias"))

Llevas diez capítulos escribiendo `static` porque sí. Hoy se acaba.

Un atributo normal es *de cada objeto*: cada silla tiene su código. Un atributo `static` es *de la clase*: hay uno solo, aunque haya cien objetos o ninguno.

#codigo("static-tiques", ```java
// Tique.java
public class Tique {
    private static int emitidos = 0;
    private int numero;

    public Tique() {
        emitidos++;
        numero = emitidos;
    }

    public int getNumero() {
        return numero;
    }

    public static int getEmitidos() {
        return emitidos;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Tique a = new Tique();
        Tique b = new Tique();
        System.out.println(a.getNumero() + ", " + b.getNumero());
        System.out.println(Tique.getEmitidos());
    }
}
```, ejecutable: true, salida: "1, 2\n2")

`emitidos` es el rollo de la carnicería: uno para toda la tienda. `numero` es el papelito que te llevas tú. Fíjate en cómo se pregunta: `Tique.getEmitidos()`, con el nombre de la *clase*, porque no hace falta ningún tique concreto.

#diagrama("static-d1", "Lo de la clase y lo de cada objeto", (
  (leyenda: "La clase Tique guarda emitidos con valor 2, una sola vez. Los objetos @1 y @2 tienen cada uno su número, 1 y 2.", stack: ((titulo: "main"), ("a", "@1"), ("b", "@2")), heap: ((dir: "clase", clase: "Tique", campos: (("emitidos", "2"),)), (dir: "@1", clase: "Tique", campos: (("numero", "1"),)), (dir: "@2", clase: "Tique", campos: (("numero", "2"),)))),
))

== Métodos static

Un método `static` no tiene `this`: nadie lo está ejecutando «en nombre propio». Por eso no puede tocar lo que es de cada objeto. Este es seguramente el error más repetido de la asignatura:

#reto("static-senalar", "senalar", "Una línea no compila. ¿Cuál?", codigo: ```java
public class Saludo {
    private String nombre = "Omar";

    public static void main(String[] args) {
        String hola = "Hola, ";
        System.out.println(hola + nombre);
        Saludo s = new Saludo();
        System.out.println(hola + s.nombre);
    }
}
```, respuesta: (linea: 6), explicacion: "`main` es `static`: se ejecuta sin que exista ningún `Saludo`. ¿El `nombre` de quién? Java dice `non-static variable nombre cannot be referenced from a static context`. Dos líneas después sí funciona, porque ya hay un objeto y se dice cuál.", pistas: ("¿Qué cosas existen antes del primer `new`?",))

#ojo[Ante ese error, el editor te propondrá hacer `static` el atributo. Compila, y a partir de ahí *todos los objetos comparten el mismo dato*. Lo correcto casi siempre es crear un objeto y usarlo.]

¿Cuándo sí? Cuando el método solo depende de sus parámetros: `Math.max(3, 8)`, `esPrimo(7)`. Una clase como `Math`, que solo tiene métodos así, es una *caja de herramientas*: no se crean objetos de ella.

== La línea completa

Ahora puedes leer entera la primera línea que copiaste sin entender:

#table(
  columns: (auto, 1fr),
  table.header([Pieza], [Qué dice]),
  [`public`], [Java tiene que poder llamarlo desde fuera.],
  [`static`], [Sin crear ningún objeto: al arrancar no hay ninguno.],
  [`void`], [No devuelve nada.],
  [`main`], [El nombre que Java busca para empezar.],
  [`String[] args`], [Un array con lo que se escriba al lanzar el programa.],
)

Java 25 permite una versión corta, `void main() { … }`, pensada para aprender y para programas pequeños. Aquí usamos la clásica porque es la que verás en Eclipse, en los exámenes y en los trabajos.

== final: esto no cambia

`final` en una variable significa que se le da valor *una vez*. En un atributo, ese valor se da en el constructor y ya no cambia:

```java
private final String codigo;   // el código de una silla, para siempre
```

Es la mejor manera de escribir en el código lo que decidiste en el diseño. Y con `static` tienes una *constante*: un valor de todos que nunca cambia. Se escribe en mayúsculas:

#codigo("static-constante", ```java
// Prestamo.java
public class Prestamo {
    public static final int DIAS_MAXIMO = 30;

    private final int diaSalida;

    public Prestamo(int diaSalida) {
        this.diaSalida = diaSalida;
    }

    public boolean llegaTarde(int hoy) {
        return hoy - diaSalida > DIAS_MAXIMO;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Prestamo p = new Prestamo(100);
        System.out.println(p.llegaTarde(130) + " " + p.llegaTarde(131));
        System.out.println("Máximo: " + Prestamo.DIAS_MAXIMO);
    }
}
```, ejecutable: true, salida: "false true\nMáximo: 30")

Si Lola amplía el plazo a 45 días, se cambia un número en un sitio. Si el 30 estuviera suelto por el código, tendrías que buscar todos los 30 y adivinar cuáles eran *ese* 30.

#reto("static-final", "predecir", "¿Compila?", codigo: ```java
// Hucha.java
public class Hucha {
    private int euros = 0;

    public void meter(int cantidad) {
        euros += cantidad;
    }

    public int getEuros() {
        return euros;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        final Hucha h = new Hucha();
        h.meter(5);
        h.meter(10);
        System.out.println(h.getEuros());
    }
}
```, respuesta: (imprime: "15"), explicacion: "Compila y escribe 15. `final` congela la *flecha*, no el objeto: `h` siempre apuntará a esa hucha, pero la hucha puede llenarse. Lo que no podrías hacer es `h = new Hucha()`.", pistas: ("¿Qué guarda la variable `h`: la hucha o su dirección?",))

== Paquetes: las carpetas de las clases

Un programa mediano tiene decenas de clases, y uno grande, miles. Los *paquetes* las agrupan. La primera línea de cada fichero dice en cuál está, y coincide con su carpeta:

```java
package almacen.materiales;    // almacen/materiales/Silla.java
```

Para usar una clase de otro paquete hay dos opciones: escribir su nombre completo cada vez, `java.util.Scanner`, o ponerlo una vez arriba con `import`. Eso era lo que hacías con el teclado. `import` *no copia ni instala nada*: solo te ahorra escribir.

`String`, `Math` y `System` no necesitan `import` porque están en `java.lang`, que Java abre siempre.

En este curso los programas son pequeños y van sin paquete. En Eclipse, crea uno siempre: es una carpeta y ahorra problemas.

== Quién puede ver qué

#table(
  columns: (auto, auto, auto, auto),
  table.header([], [La clase], [Su paquete], [Todo el mundo]),
  [`private`], [sí], [no], [no],
  [(sin nada)], [sí], [sí], [no],
  [`public`], [sí], [sí], [sí],
)

Hay un cuarto, `protected`, que deja pasar también a las clases hijas; lo verás en el capítulo 14. La regla: *lo más cerrado que funcione*. Abrir después es fácil. Cerrar lo que otros ya usan rompe su código.

#dialogo(
  ("rust", [¿Por qué tenemos todos el mismo nombre en la puerta del taller?]),
  ("baby", "contento", [El editor me lo sugirió. He puesto `static` al nombre y el error se fue.]),
  ("rust", "serio", [¿Y cómo te llamas ahora?]),
  ("baby", "duda", [Como el último robot que se ha construido.]),
  ("rust", [Que es…]),
  ("baby", "susto", [Una tostadora.]),
)

== ¿Te fías de la IA?

#reto("static-fias", "fias", "Una IA te escribe `Marcador`, para llevar los puntos de una partida. La prueba pasa. ¿Te fías?",
  lineas: (2, 2),
  arreglos: (
    (texto: "    private int puntos = 0;", bien: true, porque: "Cada marcador lleva su propia cuenta."),
    (texto: "    private static final int puntos = 0;", porque: "Con `final` no se puede sumar: ni siquiera compila."),
    (texto: "    public static int puntos = 0;", porque: "Sigue siendo uno para todos y, encima, lo puede cambiar cualquiera."),
  ),
  pistas: ("La prueba usa un solo marcador.", "¿Y si hay dos equipos?"),
  explicacion: "El atributo era `static`: todos los marcadores compartían los puntos, y al marcar un equipo subían los dos. Con un solo objeto es invisible. Siempre que pruebes una clase, *crea al menos dos objetos*.")

#ejercicio("static-conversor", "Caja de herramientas",
  enunciado: "Escribe `Conversor`, una clase de herramientas con métodos `static` y constantes con nombre:\n- `millasAKm(millas)`: una milla son 1.609344 km.\n- `kmAMillas(km)`.\n- `minutosAPie(km)`: a 5 km por hora, redondeado al minuto más cercano. Devuelve un `int`.\nNingún número suelto dentro de los métodos.",
  disena: "¿Necesita esta clase recordar algo entre una llamada y otra?",
  pistas: ("`public static final double KM_POR_MILLA = 1.609344;`", "`Math.round` de un `double` devuelve un `long`: conviértelo con `(int)`."))

#ejercicio("static-socios", "Números de socio",
  enunciado: "Cada `Socio` nuevo recibe un número correlativo a partir de 1000: el primero 1000, el siguiente 1001. El número y el nombre no cambian nunca. `Socio.total()` dice cuántos se han creado.",
  disena: "¿Qué dato es de cada socio y cuál es de la asociación entera?",
  pistas: ("Un contador `static` y un número por objeto.", "Los atributos que no cambian, con `final`."))

#pide-ia([«¿Este método debería ser `static`? Pregúntame qué datos usa antes de contestar.»], [Que te quite un error de `static context`. Suele hacerlo poniendo `static` a todo.])

#resumen[
  - `static` es de la clase: uno para todos. Sin `static`, uno por objeto.
  - Un método `static` no tiene `this` y no puede usar atributos de objeto.
  - `final`: el valor se da una vez. `static final` en mayúsculas es una constante.
  - En un objeto, `final` congela la flecha y no lo que hay dentro.
  - Los paquetes son carpetas; `import` solo abrevia nombres.
  - Prueba siempre con dos objetos.
]
