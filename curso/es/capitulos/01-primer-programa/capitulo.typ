// =============================================================================
// dbv-java-course — Capítulo 01
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("primer-programa", "Tu primer programa", numero: 1, bloque: "Bloque 1. Programar desde cero", ensena: ("programa", "imprimir", "comentarios", "errores"))

Un programa que saluda. Es pequeño, pero ya tiene todas las piezas:

#codigo("primer-programa-hola", ```java
public class Hola {
    public static void main(String[] args) {
        System.out.println("Hola, soy tu primer programa");
    }
}
```, ejecutable: true, salida: "Hola, soy tu primer programa")

Ábrelo en el editor y pulsa *Ejecutar*. Después cambia el texto que hay entre comillas y ejecútalo otra vez. Acabas de programar.

== Qué dice cada línea

- `public class Hola` abre una *clase* llamada `Hola`. De momento, piensa en una clase como en una caja con nombre donde se guarda el programa. En el capítulo 7 verás que es mucho más.
- `public static void main(String[] args)` es la *puerta de entrada*: cuando ejecutas, Java busca `main` y empieza por ahí. Por ahora escríbela tal cual. Iremos entendiendo cada palabra: en el capítulo 11 no quedará ninguna sin explicar.
- `System.out.println(…)` *escribe una línea* en la pantalla y salta a la siguiente.
- Las llaves `{` y `}` marcan dónde empieza y dónde acaba cada cosa. Van siempre por parejas.
- Cada instrucción termina en *punto y coma*, como una frase termina en punto.

Los espacios del principio de cada línea (la *sangría*) no le importan a Java, pero sí a quien lee: enseñan qué está dentro de qué. Ponlos siempre.

== En orden, de arriba abajo

Las instrucciones se ejecutan una a una, en el orden en que están escritas:

#codigo("primer-programa-orden", ```java
public class Receta {
    public static void main(String[] args) {
        System.out.println("1. Hierve el agua");
        System.out.println("2. Echa la pasta");
        System.out.print("3. Espera ");
        System.out.println("diez minutos");
    }
}
```, ejecutable: true, salida: "1. Hierve el agua\n2. Echa la pasta\n3. Espera diez minutos")

Fíjate en `print`, sin `ln`: escribe y se queda en la misma línea. Por eso «diez minutos» sale a continuación.

#reto("primer-programa-predecir", "predecir", "¿Qué escribe este programa? Respeta los saltos de línea.", codigo: ```java
public class Trenes {
    public static void main(String[] args) {
        System.out.print("Málaga");
        System.out.println(" - Ronda");
        System.out.print("Vía ");
        System.out.println("2");
    }
}
```, respuesta: (imprime: "Málaga - Ronda\nVía 2"), explicacion: "`print` no salta de línea y `println` sí. Cada línea de la salida acaba donde hay un `println`.", pistas: ("¿Cuántos `println` hay? Ese es el número de líneas.",))

== Del texto a la acción: compilar y ejecutar

El ordenador no entiende Java directamente. Entre lo que escribes y lo que pasa hay dos pasos:

+ *Compilar.* Un programa llamado *compilador* (`javac`) lee tu fichero `Hola.java`. Si encuentra algo que no es Java correcto, protesta y se para. Si todo va bien, crea `Hola.class`, una traducción a un idioma más cercano a la máquina.
+ *Ejecutar.* La *máquina virtual de Java* (JVM) lee `Hola.class` y hace lo que dice. Como hay una para cada sistema, el mismo programa funciona en Windows, macOS y Linux.

El botón «Ejecutar» hace las dos cosas seguidas. Merece la pena distinguirlas, porque hay errores que salen al compilar y otros que solo salen al ejecutar.

#ojo[El fichero se llama *igual* que la clase, con las mismas mayúsculas: la clase `Hola` vive en `Hola.java`. Para Java, `hola` y `Hola` son palabras distintas.]

== Leer un error sin asustarse

Vamos a quitar un punto y coma a propósito:

#codigo("primer-programa-error", ```java
public class Aviso {
    public static void main(String[] args) {
        System.out.println("Cuidado con el escalón")
    }
}
```)

El compilador responde esto:

```text
Aviso.java:3: error: ';' expected
        System.out.println("Cuidado con el escalón")
                                                    ^
1 error
```

Se lee así: en el fichero `Aviso.java`, *línea 3*, hay un error: *se esperaba* (`expected`) un `;`. Debajo va la línea y una flecha `^` que señala el punto exacto. Está en inglés, pero son siempre las mismas frases. La aplicación te las traduce y te dice a qué capítulo ir.

#idea[Lee siempre *el primer* error y arregla solo ese. Un único despiste puede provocar diez mensajes, y los demás suelen desaparecer con él.]

A veces la línea señalada no es la del despiste, sino la siguiente: Java solo se da cuenta de que falta algo cuando se encuentra con lo que no esperaba.

#reto("primer-programa-senalar", "senalar", "Este programa no compila. ¿En qué línea está el error que señala el compilador?", codigo: ```java
public class Horario {
    public static void main(String[] args) {
        System.out.println("Lunes: piscina");
        System.out.println("Martes: piano);
        System.out.println("Miércoles: nada");
    }
}
```, respuesta: (linea: 4), explicacion: "En la línea 4 falta la comilla que cierra el texto. El compilador dice `unclosed string literal`: «texto sin cerrar».", pistas: ("Las comillas van por parejas, igual que las llaves.",))

#dialogo(
  ("baby", "susto", [¡Papá, papá! Siete errores. Siete. He roto Java.]),
  ("rust", [A ver el primero. «Se esperaba un punto y coma», línea 4.]),
  ("baby", "duda", [¿Y los otros seis?]),
  ("rust", "contento", [Ponlo y vuelve a compilar.]),
  ("baby", "contento", [… Cero errores. Bueno, los otros los he arreglado yo de un vistazo, que conste.]),
)

== Notas para personas: los comentarios

Todo lo que va detrás de `//` hasta el final de la línea es un *comentario*: Java lo ignora. Sirve para explicar algo a quien lea el programa, y ese alguien suele ser tú dentro de dos meses.

#codigo("primer-programa-comentarios", ```java
public class Tension {
    public static void main(String[] args) {
        // Se toma siempre después de cinco minutos en reposo
        System.out.println("Tensión: 12/8");
        /* Un comentario
           de varias líneas */
        System.out.println("Próxima toma: mañana");
    }
}
```, ejecutable: true, salida: "Tensión: 12/8\nPróxima toma: mañana")

Un buen comentario cuenta lo que el código no puede contar: el porqué. «Escribe la tensión» no aportaría nada, porque ya se ve.

#ejercicio("primer-programa-tarjeta", "La etiqueta del botiquín",
  enunciado: "Haz que el programa escriba exactamente estas tres líneas:\nBOTIQUÍN\nRevisado: 3 de marzo\nFaltan: vendas y gasas\nLa primera ya está. Cuando creas que está bien, pulsa «Comprobar».",
  pistas: ("Cada línea, un `System.out.println(\"…\");`", "Las tildes, los dos puntos y las mayúsculas cuentan: compara letra a letra."))

#reto("primer-programa-arreglar", "arreglar", "Tres despistes de los de todos los días. Lee el primer error, arréglalo, vuelve a comprobar y sigue con el siguiente. Tiene que escribir «Semáforo en rojo», «Espera» y «Ya puedes cruzar».",
  pistas: ("Las mayúsculas cuentan: ¿es `system` o `System`?", "Cuenta las llaves que se abren y las que se cierran."))

#pide-ia([«Explícame este mensaje de error con palabras sencillas, sin arreglarme el código». Después comprueba que la explicación encaja con la línea que señala.], [Que te escriba el programa. Todavía no puedes saber si lo que te da está bien.])

=== Curiosidad: la forma corta

Desde Java 25 un programa pequeño se puede escribir sin la clase y sin casi nada alrededor:

```java
void main() {
    IO.println("Hola");
}
```

Funciona, y es cómodo para probar algo rápido. En este curso usamos la forma completa porque es la que verás en los libros, en los trabajos y en casi todo el código que ya existe.

#resumen[
  - Un programa empieza en `main` y sigue de arriba abajo.
  - `println` escribe y salta de línea; `print` escribe y se queda.
  - Primero se compila y después se ejecuta. El fichero se llama como la clase.
  - De los errores se lee el primero: fichero, línea y qué se esperaba.
]
