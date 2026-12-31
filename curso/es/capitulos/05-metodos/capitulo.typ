// =============================================================================
// dbv-java-course — Capítulo 05
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("metodos", "Dividir el problema: métodos", numero: 5, bloque: "Bloque 1. Programar desde cero", ensena: ("metodos", "return", "pruebas"), necesita: ("variables", "if", "for", "teclado"))

Cuando un problema es grande, se parte en trozos pequeños y se resuelve cada uno. En Java, cada trozo es un *método*: unas instrucciones con nombre que puedes usar todas las veces que quieras.

Llevas usando métodos desde el primer día. `main` es uno. `println` es otro, que escribió alguien para ti.

#codigo("metodos-primero", ```java
public class Aviso {
    public static void main(String[] args) {
        marco();
        System.out.println("  Turno 12: pase, por favor");
        marco();
    }

    static void marco() {
        System.out.println("**************************");
    }
}
```, ejecutable: true, salida: "**************************\n  Turno 12: pase, por favor\n**************************")

- `static void marco()` *define* el método: dice cómo se llama y qué hace. Definirlo no lo ejecuta.
- `marco();` lo *llama*: el programa salta a sus instrucciones, las hace y *vuelve* justo donde estaba.
- `void` significa que no devuelve nada. Enseguida vemos el caso contrario.
- `static` va delante, por ahora, siempre. En el capítulo 11 sabrás qué quiere decir.

El orden en que escribas los métodos dentro de la clase da igual. El programa empieza por `main`.

== Darle datos: parámetros

Un método es mucho más útil si le puedes decir con qué trabajar:

#codigo("metodos-parametros", ```java
public class Cartel {
    public static void main(String[] args) {
        saludar("Lola", 3);
        saludar("Omar", 1);
    }

    static void saludar(String nombre, int turno) {
        System.out.println("Hola, " + nombre + ". Tienes el turno " + turno);
    }
}
```, ejecutable: true, salida: "Hola, Lola. Tienes el turno 3\nHola, Omar. Tienes el turno 1")

`nombre` y `turno` son los *parámetros*: variables que nacen al llamar al método y reciben los valores que pones entre paréntesis (los *argumentos*), en el mismo orden. Si no coinciden en número o en tipo, el programa no compila.

== Que responda: return

Un método puede calcular algo y *devolverlo*. Entonces, en lugar de `void`, se pone el tipo de lo que devuelve:

#codigo("metodos-return", ```java
public class Agua {
    public static void main(String[] args) {
        int alDia = mililitros(70);
        System.out.println("Bebe " + alDia + " ml al día");
        System.out.println("Entre dos: " + (mililitros(70) + mililitros(52)) + " ml");
    }

    // Una regla aproximada: 30 ml por cada kilo
    static int mililitros(int kilos) {
        return kilos * 30;
    }
}
```, ejecutable: true, salida: "Bebe 2100 ml al día\nEntre dos: 3660 ml")

`return` hace dos cosas: *acaba* el método y *entrega* el valor. La llamada `mililitros(70)` se sustituye por 2100 y puedes guardarla, sumarla o escribirla.

#ojo[*Devolver* y *escribir* son cosas distintas. `println` enseña algo a una persona; `return` se lo da al programa para que siga trabajando con ello. Un método que calcula debería devolver, y que decida quien lo llama si se escribe.]

#reto("metodos-mult", "predecir", "¿Qué escribe?", codigo: ```java
public class Doble {
    public static void main(String[] args) {
        int x = 4;
        doble(x);
        System.out.println(x);
        x = doble(x);
        System.out.println(x);
    }

    static int doble(int n) {
        return n * 2;
    }
}
```, respuesta: (imprime: "4\n8"), explicacion: "La primera llamada calcula 8 y nadie lo recoge: se pierde, y `x` sigue valiendo 4. En la segunda, el 8 se guarda en `x`.", pistas: ("¿Quién se queda con el resultado de la primera llamada?",))

Si un método promete devolver algo, tiene que hacerlo *por todos los caminos*:

#reto("metodos-camino", "predecir", "¿Compila?", codigo: ```java
public class Nota {
    public static void main(String[] args) {
        System.out.println(texto(7));
    }

    static String texto(int nota) {
        if (nota >= 5) {
            return "Aprobado";
        } else if (nota >= 0) {
            return "Suspenso";
        }
    }
}
```, respuesta: (compila: false), explicacion: "¿Y si la nota es negativa? Ninguno de los dos `return` se ejecuta y el método llega al final sin devolver nada. Java lo ve y dice `missing return statement`. Con un `else` final, o un `return` detrás del `if`, se arregla.", pistas: ("Busca un número con el que no se cumpla ninguna de las dos condiciones.",))

== Lo que pasa dentro se queda dentro

Las variables de un método solo existen mientras se ejecuta. Son *locales*: `main` no ve las de `doble`, ni al revés, aunque se llamen igual. Y el parámetro recibe una *copia* del valor:

#codigo("metodos-copia", ```java
public class Copia {
    public static void main(String[] args) {
        int puntos = 10;
        sumarCinco(puntos);
        System.out.println("Fuera: " + puntos);
    }

    static void sumarCinco(int puntos) {
        puntos = puntos + 5;
        System.out.println("Dentro: " + puntos);
    }
}
```, ejecutable: true, salida: "Dentro: 15\nFuera: 10")

#diagrama("metodos-d1", "Dos variables que se llaman igual", (
  (leyenda: "Al llamar, la variable puntos de sumarCinco recibe una copia: las dos valen 10.", stack: ((titulo: "main"), ("puntos", "10"), (titulo: "sumarCinco"), ("puntos", "10", "copia"))),
  (leyenda: "La suma cambia solo la copia, que pasa a valer 15. La de main sigue valiendo 10.", stack: ((titulo: "main"), ("puntos", "10"), (titulo: "sumarCinco"), ("puntos", "15", "cambia"))),
  (leyenda: "Al terminar sumarCinco, su variable desaparece. En main queda puntos con 10.", stack: ((titulo: "main"), ("puntos", "10"))),
))

Si quieres que el cambio salga fuera, devuélvelo con `return`.

Lo mismo pasa con las llaves de un `if` o de un `for`: lo que se declara dentro no existe fuera. A la zona en la que una variable existe se le llama *ámbito*.

#reto("metodos-ambito", "senalar", "¿En qué línea protesta el compilador?", codigo: ```java
public class Suma {
    public static void main(String[] args) {
        for (int i = 1; i <= 3; i++) {
            int doble = i * 2;
            System.out.println(doble);
        }
        System.out.println("Último: " + doble);
    }
}
```, respuesta: (linea: 7), explicacion: "`doble` se declara dentro de las llaves del `for`, así que fuera no existe: `cannot find symbol`. Si la necesitas después, declárala antes del bucle.", pistas: ("¿Entre qué llaves nace `doble`?",))

== Cómo partir un problema

Un buen método hace *una cosa* y su nombre lo dice. Los que hacen algo suelen llevar un verbo (`calcularMedia`) y los que responden sí o no empiezan por `es` o `tiene` (`esBisiesto`).

Antes de escribir, haz la lista con palabras. Para «di si puedo conducir después de tomar un jarabe»:

+ leer cuántas horas han pasado,
+ decidir si ya es seguro → `esSeguro(horas)`,
+ escribir la respuesta.

El punto 2 es el que tiene la regla. Si vive en su propio método, podrás leerlo solo, cambiarlo solo y, sobre todo, *probarlo solo*.

#idea[Señales de que falta un método: has copiado y pegado un trozo; un método no te cabe en la pantalla; has escrito un comentario que dice «ahora calculo…».]

#dialogo(
  ("baby", "contento", [Mi `main` tiene 300 líneas. Es el más largo de la clase.]),
  ("rust", "duda", [Y si falla, ¿dónde miras?]),
  ("baby", [En… el `main`.]),
  ("rust", [Yo tengo 78 huesos, cada uno con su tornillo. Cuando chirría la rodilla, engraso la rodilla.]),
  ("baby", "duda", [¿Y si fueras de una sola pieza?]),
  ("rust", "serio", [Me tendrías que engrasar entero, hijo. O tirarme.]),
)

== Comprobar que funciona, de verdad

Mirar la pantalla y decir «parece bien» cansa y falla. Mejor que lo compruebe el propio programa. En este curso tienes `Comprobar`:

#codigo("metodos-pruebas", ```java
// Jarabe.java
public class Jarabe {
    // Se puede conducir cuando han pasado al menos 8 horas
    static boolean esSeguro(int horas) {
        return horas >= 8;
    }
}
// Pruebas.java
public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual(false, Jarabe.esSeguro(7));
        Comprobar.igual(true, Jarabe.esSeguro(8));
        Comprobar.igual(true, Jarabe.esSeguro(9));
    }
}
```, ejecutable: true, salida: "✓ Pruebas.java, línea 3\n✓ Pruebas.java, línea 4\n✓ Pruebas.java, línea 5\nComprobaciones: 3 de 3 bien.")

`Comprobar.igual(lo que espero, lo que sale)`. Si coinciden, ✓; si no, ✗ y te enseña los dos valores. Ahora el programa tiene *dos ficheros*, uno por clase, y desde `Pruebas` se llama al método con el nombre de su clase delante: `Jarabe.esSeguro(7)`.

Lo importante es que lo que esperas lo decides tú *antes*, leyendo la regla, no mirando lo que sale. Los botones «Comprobar» de los ejercicios funcionan igual: por debajo hay pruebas como estas.

#reto("metodos-romper", "romper", "Una IA ha escrito `Entrada.precio(edad)`. La regla: gratis para menores de 6; de 6 a 17 años, 5 €; desde 18, 8 €. La prueba de partida pasa, pero el código tiene un fallo. Añade a `MiPrueba` las comprobaciones que lo delaten. Tu prueba tiene que fallar con el código de la IA y pasar con uno correcto.",
  pistas: ("La regla tiene dos bordes. ¿Cuáles son?", "Para cada borde: justo antes, justo ahí y justo después."),
  explicacion: "El fallo está en los 17 años: el código cobra ya 8 €. Solo lo descubre una prueba con 17. Con 3, 10 y 30, que es lo primero que se le ocurre a cualquiera, todo parece ir bien.")

== Varios con el mismo nombre

Puede haber dos métodos que se llamen igual si sus parámetros son distintos. Java elige según lo que le pases. Se llama *sobrecarga*, y es lo que permite que `println` acepte textos, enteros o decimales.

#codigo("metodos-sobrecarga", ```java
public class Area {
    public static void main(String[] args) {
        System.out.println(area(4));
        System.out.println(area(4, 2));
    }

    static int area(int lado) {
        return area(lado, lado);
    }

    static int area(int base, int altura) {
        return base * altura;
    }
}
```, ejecutable: true, salida: "16\n8")

#ejercicio("metodos-imc", "Tres métodos para el IMC",
  enunciado: "Completa la clase `Imc`:\n- `calcular(peso, altura)` devuelve el peso (kg) dividido entre la altura (m) al cuadrado.\n- `clasificar(imc)` devuelve «Bajo» si es menor que 18.5, «Normal» si es menor que 25 y «Alto» en los demás casos.\n- `clasificar(peso, altura)` devuelve la clasificación directamente, *sin repetir* las cuentas.\nSon tramos simplificados para practicar, no un diagnóstico.",
  pistas: ("`altura * altura` entre paréntesis, o dividirás y luego multiplicarás.", "El tercer método puede hacerse en una línea llamando a los otros dos."))

#ejercicio("metodos-primos", "¿Es primo?",
  enunciado: "Escribe `esPrimo(n)`: devuelve `true` si `n` solo se puede dividir entre 1 y entre él mismo. El 1, el 0 y los negativos no son primos.\nDespués escribe `cuantosPrimos(hasta)`, que cuenta los primos desde 2 hasta ese número, incluido. Usa el primer método en el segundo.",
  pistas: ("Prueba divisores desde 2 hasta `n - 1`. Si alguno da resto 0, no es primo.", "En cuanto encuentras un divisor ya sabes la respuesta: puedes hacer `return false` dentro del bucle.", "¿Qué se devuelve si el bucle acaba sin encontrar ninguno?"))

#pide-ia([«Este método compila, pero me da otro resultado. ¿Qué casos probarías?». Y escribe tú las pruebas.], [Que parta el problema en métodos por ti. Decidir qué trozos hay es el primer paso del diseño.])

#resumen[
  - Un método es un trozo de programa con nombre. Recibe parámetros y puede devolver un valor.
  - `return` entrega; `println` enseña. No son lo mismo.
  - Los parámetros son copias, y las variables locales no salen de sus llaves.
  - Una prueba dice qué esperas antes de mirar lo que sale. Empieza por los bordes.
]
