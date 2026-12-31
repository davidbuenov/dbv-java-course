// =============================================================================
// dbv-java-course — Capítulo 10
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("referencias", "Dos variables, un objeto: referencias y memoria", numero: 10, bloque: "Bloque 2. Pensar en objetos", ensena: ("referencias", "null"), necesita: ("objetos", "clases", "this", "arrays", "pruebas"))

Este es el capítulo que más sorpresas ahorra. Empecemos por una:

#codigo("referencias-sorpresa", ```java
// Termo.java
public class Termo {
    private int grados;

    public Termo(int grados) {
        this.grados = grados;
    }

    public void calentar() {
        grados += 10;
    }

    public int getGrados() {
        return grados;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        int a = 40;
        int b = a;
        b += 10;
        System.out.println(a + " y " + b);

        Termo uno = new Termo(40);
        Termo dos = uno;
        dos.calentar();
        System.out.println(uno.getGrados() + " y " + dos.getGrados());
    }
}
```, ejecutable: true, salida: "40 y 50\n50 y 50")

Con los números, cambiar `b` no afecta a `a`. Con los termos, calentar `dos` ha calentado `uno`. ¿Por qué?

== Dos zonas de memoria

- La *pila* (en inglés, _stack_) guarda las variables de cada método mientras se ejecuta.
- El *montón* (_heap_) guarda los objetos.

En una variable de tipo básico está *el valor*. En una variable de tipo clase está *la dirección* del objeto: una *referencia*. No es el termo, es un papel que dice dónde está el termo.

#diagrama("referencias-d1", "Copiar un número y copiar una referencia", (
  (leyenda: "int a = 40 e int b = a: dos variables con el valor 40. Al sumar 10 a b, solo cambia b.", stack: ((titulo: "main"), ("a", "40"), ("b", "50", "cambia"))),
  (leyenda: "Termo uno = new Termo(40): hay un objeto en @1 y la variable uno guarda su dirección.", stack: ((titulo: "main"), ("a", "40"), ("b", "50"), ("uno", "@1", "nueva")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "40"),), marca: "nuevo"),)),
  (leyenda: "Termo dos = uno copia la dirección, no el termo. Ahora dos variables apuntan al mismo objeto @1.", stack: ((titulo: "main"), ("a", "40"), ("b", "50"), ("uno", "@1"), ("dos", "@1", "copia")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "40"),)),)),
  (leyenda: "dos.calentar() va a @1 y cambia sus grados a 50. Si se mira por uno, se ve el mismo objeto, con 50.", stack: ((titulo: "main"), ("a", "40"), ("b", "50"), ("uno", "@1"), ("dos", "@1")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "50", "cambia"),)),)),
))

#idea[*Cuenta los `new`.* Hay tantos objetos como `new` se han ejecutado, no como variables. Aquí hay un solo termo con dos nombres.]

Los números `@1`, `@2`… del dibujo son inventados: las direcciones reales son largas y cambian en cada ejecución. Lo que importa es si *coinciden*.

#ojo[En Eclipse, el depurador muestra algo como `Termo (id=24)` junto a cada variable. Si dos variables tienen el mismo `id`, apuntan al mismo objeto. Es la forma más rápida de resolver un «¡pero si yo no he tocado este!».]

#reto("referencias-r1", "predecir", "¿Qué escribe? Dibuja las flechas antes de contestar.", codigo: ```java
// Contador.java
public class Contador {
    private int n;

    public void sumar() {
        n++;
    }

    public int getN() {
        return n;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Contador x = new Contador();
        Contador y = new Contador();
        x.sumar();
        y = x;
        y.sumar();
        System.out.println(x.getN() + " " + y.getN());
    }
}
```, respuesta: (imprime: "2 2"), explicacion: "Al principio hay dos contadores. `y = x` hace que `y` apunte al de `x`, y desde ahí los dos nombres hablan del mismo, que ya iba por 1. El segundo contador se queda sin nadie que lo señale.", pistas: ("¿Cuántos `new` hay? ¿A cuál apunta `y` cuando suma?",))

== Pasar un objeto a un método

En el capítulo 5 vimos que los parámetros son copias, y en el 6, que un método podía cambiar un array. Ahora encajan las dos cosas. *Java siempre copia el contenido de la variable.* Si es un número, copia el número. Si es una referencia, copia la dirección, y con ella el método llega al mismo objeto.

#codigo("referencias-metodo", ```java
// Main.java
public class Main {
    public static void main(String[] args) {
        Termo cafe = new Termo(60);
        recalentar(cafe);
        System.out.println(cafe.getGrados());
        cambiarPorOtro(cafe);
        System.out.println(cafe.getGrados());
    }

    static void recalentar(Termo t) {
        t.calentar();
    }

    static void cambiarPorOtro(Termo t) {
        t = new Termo(5);
    }
}
// Termo.java
public class Termo {
    private int grados;

    public Termo(int grados) {
        this.grados = grados;
    }

    public void calentar() {
        grados += 10;
    }

    public int getGrados() {
        return grados;
    }
}
```, ejecutable: true, salida: "70\n70")

`recalentar` cambia el termo, y se nota fuera. `cambiarPorOtro` solo cambia *su papel*: apunta en él otra dirección, y la variable `cafe` sigue diciendo lo de siempre.

#diagrama("referencias-d2", "Dentro de cambiarPorOtro", (
  (leyenda: "Al entrar en el método, t recibe una copia de la dirección: cafe y t apuntan los dos a @1.", stack: ((titulo: "main"), ("cafe", "@1"), (titulo: "cambiarPorOtro"), ("t", "@1", "copia")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "70"),)),)),
  (leyenda: "t = new Termo(5) crea otro objeto en @2 y t pasa a apuntarlo. La variable cafe de main no se ha tocado: sigue en @1.", stack: ((titulo: "main"), ("cafe", "@1"), (titulo: "cambiarPorOtro"), ("t", "@2", "cambia")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "70"),)), (dir: "@2", clase: "Termo", campos: (("grados", "5"),), marca: "nuevo"))),
  (leyenda: "Al terminar el método, t desaparece. A @2 ya no lo señala nadie. cafe sigue apuntando a @1, con 70 grados.", stack: ((titulo: "main"), ("cafe", "@1")), heap: ((dir: "@1", clase: "Termo", campos: (("grados", "70"),)), (dir: "@2", clase: "Termo", campos: (("grados", "5"),), marca: "sin referencias"))),
))

== null: un papel en blanco

Una referencia puede no apuntar a nada. Ese «nada» se escribe `null`. Pedirle algo es como llamar a un número que no existe:

#codigo("referencias-null", ```java
// Persona.java
public class Persona {
    private String nombre;
    private String telefono;

    public Persona(String nombre) {
        this.nombre = nombre;
    }

    public String getTelefono() {
        return telefono;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Persona omar = new Persona("Omar");
        System.out.println(omar.getTelefono());
        System.out.println(omar.getTelefono().length());
    }
}
```, ejecutable: true, falla: true, salida: "null")

El teléfono nunca recibió valor. Escribirlo muestra `null`; pedirle su longitud para el programa con `NullPointerException`. El mensaje dice exactamente qué era `null`: `because the return value of "Persona.getTelefono()" is null`. Léelo entero, que casi siempre basta.

El arreglo no suele estar en la línea que explota, sino en la que *olvidó dar el valor*. Si una persona siempre tiene teléfono, que lo pida el constructor. Si de verdad puede faltar, pregunta antes: `if (telefono != null)`.

== == compara direcciones

Con tipos básicos, `==` compara valores. Con objetos compara *papeles*: ¿los dos dicen la misma dirección?

#codigo("referencias-igualdad", ```java
public class Iguales {
    public static void main(String[] args) {
        String a = new String("Lola");
        String b = new String("Lola");
        System.out.println(a == b);
        System.out.println(a.equals(b));
        String c = a;
        System.out.println(a == c);
    }
}
```, ejecutable: true, salida: "false\ntrue\ntrue")

Hay dos objetos con las mismas letras. `==` dice que no son el mismo objeto, y tiene razón. `equals` compara lo que dicen, que es lo que casi siempre quieres con los textos.

Lo malicioso es que con textos escritos en el código (`"Lola" == "Lola"`) suele dar `true`: Java ahorra memoria y guarda uno solo. Así el fallo no aparece en tus pruebas… y aparece cuando alguien escribe su nombre por el teclado.

#reto("referencias-romper", "romper", "Una IA ha escrito `Acceso.claveCorrecta(escrita)`, que dice si la clave que alguien escribe es la buena: «muleta42». La prueba de partida pasa. Escribe en `MiPrueba` una comprobación que lo delate.",
  pistas: ("La clave que llega del teclado es un `String` creado en ese momento, no el mismo objeto que el del programa.", "`new String(\"muleta42\")` crea un texto nuevo con esas letras."),
  explicacion: "El código comparaba con `==`. Con un texto literal funciona porque Java reutiliza el mismo objeto, pero un texto llegado de fuera es otro objeto con las mismas letras, y la clave correcta se rechazaría siempre. Con `equals` funciona en los dos casos.")

¿Y tus propias clases? De entrada, `equals` en un `Termo` hace lo mismo que `==`, porque Java no sabe qué significa para ti que dos termos sean iguales. Se lo explicarás en el capítulo 20.

== Los objetos que nadie quiere

¿Qué pasa con un objeto cuando ninguna variable lo señala? Que no se puede llegar a él nunca más. Java tiene un *recolector de basura* que, de vez en cuando, busca esos objetos y recupera su memoria. No tienes que borrar nada, ni puedes. En otros lenguajes, como C, hay que hacerlo a mano, y es una fuente inagotable de fallos.

#reto("referencias-explicar", "explicar", "Con tus palabras: ¿por qué `recalentar(cafe)` cambia el café y `cambiarPorOtro(cafe)` no, si los dos métodos reciben lo mismo?",
  pistas: ("¿Qué se copia al llamar al método?", "Uno va a la dirección y hace algo allí. El otro, ¿qué cambia?"),
  explicacion: "Los dos reciben una copia de la dirección. `recalentar` la usa para llegar al termo y cambiarlo, y como es el mismo termo, se ve desde fuera. `cambiarPorOtro` escribe otra dirección en su copia; la variable de quien llamó no se toca, porque es otra variable.")

#dialogo(
  ("baby", "contento", [Papá, he copiado tu mando de la tele. Ahora tengo mi propia tele.]),
  ("rust", "duda", [¿Cuántas teles hay en casa?]),
  ("baby", [Una. Pero yo tengo mando.]),
  ("rust", [¿Y si pones dibujos con el tuyo?]),
  ("baby", "duda", [… Que en la tuya también salen dibujos.]),
  ("rust", "contento", [Has copiado la referencia, hijo, no la tele. Y dame ese mando.]),
)

== Copiar de verdad

Si quieres dos objetos independientes, tienes que crear el segundo con `new` y darle los mismos datos. Una manera limpia es que sepa copiarse él:

#codigo("referencias-copiar", ```java
// Termo.java
public class Termo {
    private int grados;

    public Termo(int grados) {
        this.grados = grados;
    }

    public Termo copia() {
        return new Termo(grados);
    }

    public void calentar() {
        grados += 10;
    }

    public int getGrados() {
        return grados;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Termo original = new Termo(40);
        Termo copia = original.copia();
        copia.calentar();
        System.out.println(original.getGrados() + " y " + copia.getGrados());
    }
}
```, ejecutable: true, salida: "40 y 50")

#ejercicio("referencias-lecturas", "Que nadie toque mis datos",
  enunciado: "`Registro` recibe un array con lecturas de un sensor y lo guarda. Pero quien lo creó conserva el array y puede cambiarlo después, y quien llama a `getLecturas()` también. Las reglas del registro se las salta cualquiera.\nArréglalo para que el registro tenga *sus propios datos*: ni cambiar el array de fuera ni cambiar el que devuelve debe afectarle.",
  disena: "¿Cuántos arrays tendría que haber en la memoria después de crear el registro y pedirle las lecturas? Dibuja las flechas.",
  pistas: ("Guardar el array que te dan es guardar la dirección de un array ajeno.", "Hacen falta dos copias: una al entrar y otra al salir.", "`lecturas.clone()` o `Arrays.copyOf(lecturas, lecturas.length)` crean un array nuevo con los mismos valores."))

#ejercicio("referencias-relevo", "El testigo",
  enunciado: "Hay un solo `Testigo` y dos corredoras que se lo pasan. Completa `Corredora`:\n- `recibir(testigo)`: se queda con él.\n- `pasarA(otra)`: le da el testigo a la otra y se queda sin él. Si no lo tenía, no hace nada.\n- `tieneTestigo()`.\n- `correr(metros)`: suma metros *al testigo*, si lo tiene.",
  disena: "¿Qué guarda una corredora cuando no tiene el testigo?",
  pistas: ("El atributo puede valer `null`: es la forma de decir «no lo tengo».", "Al pasarlo, primero dáselo a la otra y después suelta el tuyo poniéndolo a `null`."))

#pide-ia([«Dibújame en texto la memoria después de cada línea de este programa». Haz tú antes el dibujo y compáralos.], [Que te arregle un `NullPointerException` metiendo un `if (x != null)`. Tapa el síntoma; la causa es que alguien no dio un valor.])

#resumen[
  - Una variable de tipo clase guarda una dirección. Copiarla no copia el objeto.
  - Cuenta los `new` para saber cuántos objetos hay.
  - Un método puede cambiar el objeto que recibe, pero no a qué objeto apunta tu variable.
  - `==` compara direcciones y `equals` compara contenidos.
  - `null` es una referencia que no apunta a nada. Busca quién olvidó darle valor.
]
