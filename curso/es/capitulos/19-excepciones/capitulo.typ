// =============================================================================
// dbv-java-course — Capítulo 19
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("excepciones", "Cuando algo falla: excepciones", numero: 19, bloque: "Bloque 4. Programas que aguantan", ensena: ("excepciones",), necesita: ("clases", "herencia", "null", "metodos"))

En el capítulo 6 dejamos una pregunta en el aire: ¿cuál es el máximo de un array vacío? No es 0. No es -1. *No hay*. Y un método que promete un `int` tiene que devolver un `int`.

Hasta ahora hemos hecho trampas: devolver `null`, `-1` o `false` y confiar en que alguien lo mire. Java tiene una forma mejor de decir «esto no se puede hacer»: *lanzar una excepción*.

#codigo("excepciones-maximo", ```java
public class Maximo {
    public static void main(String[] args) {
        System.out.println(maximo(new int[] {4, 9, 2}));
        System.out.println(maximo(new int[] {}));
        System.out.println("Esto no se escribe");
    }

    static int maximo(int[] datos) {
        if (datos.length == 0) {
            throw new IllegalArgumentException("Un array vacío no tiene máximo");
        }
        int maximo = datos[0];
        for (int d : datos) {
            maximo = Math.max(maximo, d);
        }
        return maximo;
    }
}
```, ejecutable: true, falla: true, salida: "9")

`throw` corta la ejecución *en ese punto*. El método no devuelve nada, y quien lo llamó tampoco sigue. El programa termina con un informe:

```text
Exception in thread "main" java.lang.IllegalArgumentException: Un array vacío no tiene máximo
    at Maximo.maximo(Maximo.java:10)
    at Maximo.main(Maximo.java:4)
```

Se lee *de arriba abajo*: qué ha pasado, dónde, y quién había llamado. Baja hasta la primera línea que sea *tuya*: casi siempre es ahí. Ya las conocías sin saberlo: `NullPointerException`, `ArrayIndexOutOfBoundsException`… son excepciones que lanza Java.

== Capturarla: try y catch

Si sabes qué hacer cuando falla, puedes atraparla:

#codigo("excepciones-try", ```java
public class Edad {
    public static void main(String[] args) {
        System.out.println(leerEdad("37"));
        System.out.println(leerEdad("treinta"));
        System.out.println("El programa sigue");
    }

    static String leerEdad(String texto) {
        String respuesta;
        try {
            int edad = Integer.parseInt(texto);
            respuesta = "El año que viene, " + (edad + 1);
        } catch (NumberFormatException e) {
            respuesta = "«" + texto + "» no es un número";
        }
        return respuesta;
    }
}
```, ejecutable: true, salida: "El año que viene, 38\n«treinta» no es un número\nEl programa sigue")

Cuando `parseInt` falla, se abandona el `try` *en ese punto* y se salta al `catch`. Si no falla, el `catch` no se ejecuta. Dentro de `e` está la excepción, que es un objeto como cualquier otro: `e.getMessage()` da su mensaje.

#reto("excepciones-r1", "predecir", "¿Qué escribe? Todo en una línea.", codigo: ```java
public class Saltos {
    public static void main(String[] args) {
        try {
            System.out.print("A");
            int[] datos = new int[2];
            datos[2] = 7;
            System.out.print("B");
        } catch (ArrayIndexOutOfBoundsException e) {
            System.out.print("C");
        }
        System.out.print("D");
    }
}
```, respuesta: (imprime: "ACD"), explicacion: "El array tiene los puestos 0 y 1. Al fallar el 2, la B se salta, se ejecuta el `catch` y el programa continúa después.", pistas: ("¿Se vuelve al `try` después del `catch`?",))

== Sube hasta que alguien la recoja

Si un método no la captura, la excepción *sube* a quien lo llamó. Y de ese al anterior, hasta `main`. Si nadie la recoge, el programa se para.

Eso es muy útil: el método que *detecta* el problema casi nunca es el que sabe *qué hacer*. `maximo` no sabe si hay que avisar a alguien, pedir otros datos o rendirse. Quien lo llama, sí.

#idea[Pregúntate: *¿puedo hacer aquí algo útil?* Si sí, captura. Si no, deja que suba. Capturar para no hacer nada no es ninguna de las dos cosas.]

#reto("excepciones-quien", "repartir", "Un programa lee un fichero de pesos y dibuja una gráfica. ¿Quién se encarga de cada cosa?",
  opciones: ("Peso (constructor)", "LectorDePesos", "Pantalla"),
  piezas: (
    (texto: "Impedir que exista un peso negativo", acepta: ("Peso (constructor)",), porque: ("Peso (constructor)": "Lanza la excepción y el objeto malo no llega a nacer.", "LectorDePesos": "Mañana los pesos llegarán por otro sitio y la regla se quedará aquí.", "Pantalla": "Demasiado tarde: ya se habría colado.")),
    (texto: "Decir en qué línea del fichero está el error", acepta: ("LectorDePesos",), porque: ("Peso (constructor)": "Un peso no sabe de qué fichero viene.", "LectorDePesos": "Es quien va contando líneas.", "Pantalla": "Solo si el lector se lo cuenta.")),
    (texto: "Enseñar el aviso y ofrecer elegir otro fichero", acepta: ("Pantalla",), porque: ("Peso (constructor)": "Un peso no habla con nadie.", "LectorDePesos": "Lee; no sabe si hay una ventana, una web o una consola.", "Pantalla": "Es la única que está delante de la persona.")),
  ),
  explicacion: "Detectar, dar contexto y decidir son tres trabajos distintos, y cada uno vive en un sitio.")

== Que no nazca nada mal hecho

El mejor sitio para una comprobación es el constructor. Si no deja pasar datos absurdos, el resto del programa puede confiar:

#codigo("excepciones-constructor", ```java
// Material.java
public class Material {
    private final String codigo;
    private final double peso;

    public Material(String codigo, double peso) {
        if (codigo == null || codigo.isBlank()) {
            throw new IllegalArgumentException("Falta el código");
        }
        if (peso <= 0) {
            throw new IllegalArgumentException("Peso imposible: " + peso);
        }
        this.codigo = codigo;
        this.peso = peso;
    }

    @Override
    public String toString() {
        return codigo + ", " + peso + " kg";
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(new Material("S-07", 14.5));
        try {
            System.out.println(new Material("S-08", -3));
        } catch (IllegalArgumentException e) {
            System.out.println("No se guarda. " + e.getMessage());
        }
    }
}
```, ejecutable: true, salida: "S-07, 14.5 kg\nNo se guarda. Peso imposible: -3.0")

Un buen mensaje dice *qué valor* ha llegado. «Error en los datos» no ayuda a nadie a las once de la noche.

Dos excepciones de Java sirven para casi todo:

- `IllegalArgumentException`: me has dado un dato que no vale.
- `IllegalStateException`: el dato vale, pero ahora no se puede. Prestar una silla ya prestada, por ejemplo.

== Las tuyas

Cuando el problema tiene nombre propio en tu programa, dale una clase. Es herencia, y cabe en cinco líneas:

#codigo("excepciones-propia", ```java
// MaterialPrestadoException.java
public class MaterialPrestadoException extends RuntimeException {
    public MaterialPrestadoException(String codigo) {
        super("El material " + codigo + " ya está prestado");
    }
}
// Material.java
public class Material {
    private final String codigo;
    private boolean prestado = false;

    public Material(String codigo) {
        this.codigo = codigo;
    }

    public void prestar() {
        if (prestado) {
            throw new MaterialPrestadoException(codigo);
        }
        prestado = true;
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        Material silla = new Material("S-07");
        silla.prestar();
        try {
            silla.prestar();
        } catch (MaterialPrestadoException e) {
            System.out.println(e.getMessage());
        }
    }
}
```, ejecutable: true, salida: "El material S-07 ya está prestado")

Así, quien llama puede capturar *ese* problema y dejar pasar los demás.

== Comprobadas y no comprobadas

#table(
  columns: (1fr, 1fr),
  table.header([No comprobadas], [Comprobadas]),
  [Heredan de `RuntimeException`], [Heredan de `Exception`, pero no de `RuntimeException`]
  ,
  [Suelen ser fallos del programa: un `null`, un índice malo], [Problemas de fuera: el fichero no está, la red se cae],
  [El compilador no dice nada], [El compilador *obliga* a capturarlas o a anunciarlas con `throws`],
)

`throws`, con s, va en la cabecera del método y avisa: «esto puede fallar así, y no lo resuelvo yo». En el capítulo 22, con ficheros, la usarás.

Hay una tercera familia, `Error`: se ha acabado la memoria o un método se llama a sí mismo sin fin (`StackOverflowError`). Esas no se capturan.

== Varios catch y finally

#codigo("excepciones-finally", ```java
public class Cierre {
    public static void main(String[] args) {
        System.out.println(dividir("10", "0"));
        System.out.println(dividir("10", "dos"));
    }

    static String dividir(String a, String b) {
        String resultado;
        try {
            resultado = "" + Integer.parseInt(a) / Integer.parseInt(b);
        } catch (NumberFormatException e) {
            resultado = "eso no es un número";
        } catch (ArithmeticException e) {
            resultado = "no se divide por cero";
        } finally {
            System.out.println("(cuenta terminada)");
        }
        return resultado;
    }
}
```, ejecutable: true, salida: "(cuenta terminada)\nno se divide por cero\n(cuenta terminada)\neso no es un número")

Java prueba los `catch` por orden y usa el primero que encaja; los más concretos van antes. `finally` se ejecuta *siempre*, falle o no. Sirve para recoger: cerrar, apagar, soltar.

#dialogo(
  ("baby", "contento", [Papá, he arreglado todos los errores del programa.]),
  ("rust", "duda", [¿Todos? ¿Cómo?]),
  ("baby", [`catch (Exception e) { }`. Ya no sale ninguno.]),
  ("rust", "serio", [Eso no es arreglar la alarma de incendios, hijo. Es quitarle la pila.]),
  ("baby", "susto", [¿Y ese olor?]),
)

#ojo[Un `catch` vacío es de lo peor que se puede escribir. El fallo sigue ahí, pero ahora nadie lo sabe. Si no sabes qué hacer con una excepción, *no la captures*.]

== ¿Te fías de la IA?

#reto("excepciones-fias", "fias", "Una IA escribe `Notas.media(textos)`: la media de unas notas que llegan como texto. Si alguna no es un número, debe avisar con `NumberFormatException`. ¿Te fías?",
  lineas: (5, 9),
  arreglos: (
    (texto: "            suma += Double.parseDouble(t);", bien: true, porque: "Si no es un número, `parseDouble` ya lanza la excepción que se pedía. Lo mejor era no tocarla."),
    (texto: "            try {\n                suma += Double.parseDouble(t);\n            } catch (NumberFormatException e) {\n                System.out.println(\"nota rara\");\n            }", porque: "Lo escribe y sigue: quien recibe la media no se entera de que está mal."),
    (texto: "            try {\n                suma += Double.parseDouble(t);\n            } catch (NumberFormatException e) {\n                suma += 5;\n            }", porque: "Se inventa la nota. Es peor: ahora parece verdad."),
  ),
  pistas: ("La prueba solo usa notas bien escritas.", "¿Qué media sale con «8» y «ocho»?"),
  explicacion: "El `catch` vacío se traga la nota ilegible, pero al dividir la sigue contando: con «8» y «ocho» sale 4. Un resultado falso con aspecto de verdadero es peor que un programa parado.")

#ejercicio("excepciones-cuenta", "La hucha que protesta",
  enunciado: "Escribe `Cuenta`, con saldo en céntimos:\n- el constructor no admite saldo inicial negativo: `IllegalArgumentException`;\n- `ingresar(c)` y `sacar(c)`: si `c` no es positivo, `IllegalArgumentException`;\n- `sacar`, si no hay bastante: `SaldoInsuficienteException`, con el mensaje «Faltan 30 céntimos» (los que falten).\nTras cualquier fallo, el saldo queda como estaba.",
  disena: "¿Qué comprobación se repite? ¿Y qué va primero: comprobar o cambiar el saldo?",
  pistas: ("Un método privado `exigirPositivo(int c)` evita repetir.", "Comprueba todo antes de cambiar nada.", "`SaldoInsuficienteException` recibe cuánto falta y compone el mensaje con `super(…)`."))

#ejercicio("excepciones-suma", "Cuando sí hay algo que hacer",
  enunciado: "`Lecturas.sumar(textos)` recibe un array de textos y devuelve un `Resultado` (te lo damos: es un `record`) con la suma de los que son enteros y *cuántos se han descartado* por no serlo. No escribe nada en pantalla ni lanza excepciones.",
  disena: "¿Por qué aquí sí se captura? ¿Dónde va el `try`: fuera del bucle o dentro?",
  pistas: ("Si el `try` rodea todo el bucle, el primer fallo lo termina.", "Dentro del `catch`, `descartados++`: no se esconde, se cuenta."))

#pide-ia([Pegar el informe del error entero y preguntar: «¿qué línea es la mía y qué hipótesis tienes?».], [«Que no salga el error». Te lo cumplirá al pie de la letra, con un `catch` vacío.])

#resumen[
  - `throw` dice «esto no se puede hacer» y corta el camino.
  - La excepción sube hasta que alguien la captura.
  - Captura solo si puedes hacer algo útil. Nunca un `catch` vacío.
  - El constructor es el portero: lo mal hecho no nace.
  - El informe se lee de arriba abajo, buscando la primera línea tuya.
]
