// =============================================================================
// dbv-java-course — Capítulo 21
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("texto", "Texto y envoltorios sin sorpresas", numero: 21, bloque: "Bloque 4. Programas que aguantan", ensena: ("stringbuilder", "formato"), necesita: ("referencias", "excepciones", "listas", "record"))

#codigo("texto-inmutable", ```java
public class Grito {
    public static void main(String[] args) {
        String saludo = "hola";
        saludo.toUpperCase();
        System.out.println(saludo);
        saludo = saludo.toUpperCase();
        System.out.println(saludo);
    }
}
```, ejecutable: true, salida: "hola\nHOLA")

La segunda línea no hace nada visible. Un `String` *no cambia nunca*: es inmutable. `toUpperCase()` fabrica *otro* texto y te lo entrega; si no lo guardas, se pierde.

Parece una molestia y es una suerte. Puedes pasar un texto a cualquier método sabiendo que volverá intacto.

== La navaja suiza

#table(
  columns: (auto, auto, auto),
  table.header([Con `s = "Silla S-07"`], [Da], [Nota]),
  [`s.length()`], [`10`], [Los espacios cuentan.],
  [`s.charAt(0)`], [`'S'`], [Se empieza por el 0.],
  [`s.substring(6)`], [`"S-07"`], [Desde el 6 hasta el final.],
  [`s.substring(0, 5)`], [`"Silla"`], [El 5 *no* entra.],
  [`s.indexOf("-")`], [`7`], [`-1` si no está.],
  [`s.contains("07")`], [`true`], [],
  [`s.startsWith("Si")`], [`true`], [],
  [`s.replace("S", "Z")`], [`"Zilla Z-07"`], [Todas, no solo la primera.],
  [`s.toLowerCase()`], [`"silla s-07"`], [],
  [`"  hola ".strip()`], [`"hola"`], [Quita los espacios de los lados.],
  [`"  ".isBlank()`], [`true`], [Vacío o solo espacios.],
)

#reto("texto-r1", "predecir", "¿Qué escribe?", codigo: ```java
public class Correo {
    public static void main(String[] args) {
        String correo = "lola@almacen.example";
        int arroba = correo.indexOf("@");
        System.out.println(correo.substring(arroba + 1, arroba + 4) + correo.charAt(0));
    }
}
```, respuesta: (imprime: "alml"), explicacion: "La arroba está en el 4. De 5 a 8 sin incluir el 8: «alm». Y el carácter 0 es «l».", pistas: ("Cuenta desde 0: l-o-l-a-arroba.", "En `substring(a, b)` salen `b - a` caracteres."))

== Trocear con split

Los datos llegan a menudo en una línea con separadores. `split` la parte en un array:

#codigo("texto-split", ```java
public class Trocear {
    public static void main(String[] args) {
        String linea = "S-07; silla ;14.5";
        String[] partes = linea.split(";");
        System.out.println(partes.length);
        System.out.println("[" + partes[1] + "]");
        System.out.println("[" + partes[1].strip() + "]");
        double peso = Double.parseDouble(partes[2]);
        System.out.println(peso * 2);
    }
}
```, ejecutable: true, salida: "3\n[ silla ]\n[silla]\n29.0")

#ojo[`split` tiene dos trampas. Con un punto, `split(".")` no funciona: el punto significa «cualquier carácter», y hay que escribir `split("\\.")`. Y los huecos *del final* desaparecen: `"a;b;;".split(";")` da 2 trozos, no 4. Para conservarlos, `split(";", -1)`.]

== Rellenar plantillas: String.format

Cuando mezclas texto y datos, mejor una plantilla con huecos que un collar de `+`:

#codigo("texto-format", ```java
public class Tique {
    public static void main(String[] args) {
        String nombre = "Tiritas";
        int cantidad = 3;
        double precio = 2.5;
        System.out.println(String.format("%s: %d x %.2f = %.2f", nombre, cantidad, precio, cantidad * precio));
        System.out.println(String.format("[%-10s][%5d]", nombre, cantidad));
        System.out.println(String.format("%02d:%02d", 7, 5));
    }
}
```, ejecutable: true, salida: "Tiritas: 3 x 2.50 = 7.50\n[Tiritas   ][    3]\n07:05")

`%s` es texto, `%d` un entero y `%.2f` un decimal con dos cifras, redondeado. El número de delante es el ancho, y `-` alinea a la izquierda. `System.out.printf` hace lo mismo y lo escribe directamente.

#ojo[En este curso los decimales salen con *punto*. En tu Eclipse, con el ordenador en español, `%.2f` escribirá *coma*: `7,50`. No es un error: `format` respeta el idioma del sistema. Si necesitas siempre punto, por ejemplo para un fichero de datos, usa `String.format(Locale.ROOT, …)`.]

== StringBuilder: construir poco a poco

Si cada `+` fabrica un texto nuevo, hacerlo en un bucle de diez mil vueltas fabrica diez mil textos, cada uno copiando el anterior entero. `StringBuilder` es un texto *que sí cambia*, pensado para construir:

#codigo("texto-builder", ```java
public class Cuenta {
    public static void main(String[] args) {
        StringBuilder sb = new StringBuilder();
        for (int i = 1; i <= 5; i++) {
            if (sb.length() > 0) {
                sb.append(", ");
            }
            sb.append(i);
        }
        String resultado = sb.toString();
        System.out.println(resultado);
        System.out.println(sb.reverse());
    }
}
```, ejecutable: true, salida: "1, 2, 3, 4, 5\n5 ,4 ,3 ,2 ,1")

Dentro de un bucle, `StringBuilder`. Para juntar tres cosas en una línea, `+` se lee mejor y va igual de bien.

Existe un hermano mayor, `StringBuffer`, preparado para que lo usen varios hilos a la vez. Lo verás en código antiguo; no lo necesitas.

== Envoltorios: un número con abrigo

Las listas solo guardan objetos. Por eso cada tipo básico tiene una clase que lo envuelve: `Integer`, `Double`, `Boolean`, `Character`… Java pone y quita el abrigo sin decir nada. Casi siempre va bien. Tiene dos sorpresas:

*La primera: puede ser `null`.* Un `int` siempre tiene un número; un `Integer` puede no tener nada. Al quitarle el abrigo, explota:

#codigo("texto-unboxing", ```java
public class Abrigo {
    public static void main(String[] args) {
        Integer pulsaciones = null;
        System.out.println("Midiendo...");
        int valor = pulsaciones;
        System.out.println(valor);
    }
}
```, ejecutable: true, falla: true, salida: "Midiendo...")

*La segunda: son objetos*, y ya sabes qué hace `==` con los objetos:

#reto("texto-integer", "predecir", "¿Qué escribe?", codigo: ```java
public class Iguales {
    public static void main(String[] args) {
        Integer a = 1000;
        Integer b = 1000;
        int c = 1000;
        System.out.println((a == b) + " " + a.equals(b) + " " + (a == c));
    }
}
```, respuesta: (imprime: "false true true"), explicacion: "`a == b` compara dos objetos distintos. `equals` compara los números. Y en `a == c` uno es `int`, así que Java quita el abrigo al otro y compara números. Con valores pequeños, de -128 a 127, el primero daría `true`, porque Java reutiliza esos objetos: el fallo perfecto para pasar tus pruebas y aparecer en junio.", pistas: ("¿Cuántos objetos hay?", "Con un `int` en medio, se comparan números."))

Los envoltorios traen además métodos muy útiles: `Integer.parseInt("37")`, `Double.parseDouble("2.5")`, `Character.isDigit('7')`, `Character.isLetter('a')`, `Integer.MAX_VALUE`.

== Un texto con reglas merece una clase

Un código de material no es un texto cualquiera: es una letra, un guion y dos cifras. Si viaja como `String`, cada método tendrá que desconfiar. Dale un tipo y que lo compruebe una vez, al nacer:

#codigo("texto-codigo", ```java
// Codigo.java
public record Codigo(String valor) {
    public Codigo {
        if (valor == null || !valor.matches("[A-Z]-[0-9]{2}")) {
            throw new IllegalArgumentException("Código no válido: " + valor);
        }
    }

    public char letra() {
        return valor.charAt(0);
    }
}
// Main.java
public class Main {
    public static void main(String[] args) {
        System.out.println(new Codigo("S-07").letra());
        try {
            System.out.println(new Codigo("s07"));
        } catch (IllegalArgumentException e) {
            System.out.println(e.getMessage());
        }
    }
}
```, ejecutable: true, salida: "S\nCódigo no válido: s07")

El constructor sin paréntesis es propio de los `record`: comprueba los datos antes de guardarlos. Lo de `matches` es una *expresión regular*, un patrón: una letra de la A a la Z, un guion y dos cifras. A partir de aquí, quien reciba un `Codigo` *sabe* que está bien.

#dialogo(
  ("baby", [He repetido `nombre.toUpperCase()` nueve veces y sigue en minúsculas.]),
  ("rust", [¿Y guardaste alguno de los nueve?]),
  ("baby", "duda", [¿Había que guardarlos?]),
  ("rust", "serio", [Has fabricado nueve nombres y los has tirado al suelo.]),
  ("baby", "contento", [Con razón ha venido el recolector de basura a felicitarme.]),
)

== ¿Te fías de la IA?

#reto("texto-fias", "fias", "Una IA escribe `Iniciales.de(nombre)`: de «Ana María Ruiz» debe salir «AMR». La prueba pasa. ¿Te fías?",
  lineas: (4, 4),
  arreglos: (
    (texto: "        for (String palabra : nombre.strip().split(\" +\")) {", bien: true, porque: "`strip` quita los espacios de los lados y ` +` significa «uno o más espacios»."),
    (texto: "        for (String palabra : nombre.strip().split(\" \")) {", porque: "Arregla los lados, pero dos espacios en medio siguen dando un trozo vacío."),
    (texto: "        for (String palabra : nombre.split(\"\")) {", porque: "Trocea letra a letra: saldría el nombre entero en mayúsculas."),
  ),
  pistas: ("¿Cómo escribe la gente su nombre en un formulario?", "`\"Ana  Ruiz\".split(\" \")` tiene un trozo vacío en medio. ¿Qué hace `charAt(0)` con él?"),
  explicacion: "Con dos espacios seguidos aparece un trozo vacío, y `charAt(0)` de un texto vacío lanza una excepción. El texto que escriben las personas trae espacios de más, siempre.")

#ejercicio("texto-ficha", "De línea a objeto",
  enunciado: "`Lector.leer(linea)` convierte «S-07; silla de ruedas ;14.5» en un `Material` (te damos el `record`). Los espacios de los lados sobran. Si no hay exactamente 3 campos, o el peso no es un número, lanza `IllegalArgumentException` con un mensaje que incluya la línea.",
  disena: "¿Cuántas cosas pueden estar mal en una línea? Haz la lista antes de empezar.",
  pistas: ("`linea.split(\";\", -1)` conserva los campos vacíos del final.", "`NumberFormatException` ya es un `IllegalArgumentException`, pero su mensaje no lleva la línea: captúrala y lanza otra."))

#ejercicio("texto-tabla", "Un informe que se deja leer",
  enunciado: "`Informe.tabla(materiales)` devuelve un texto con una línea por material: el código en 6 huecos a la izquierda, el nombre en 12 huecos a la izquierda y el peso en 6 huecos a la derecha, con un decimal. Cada línea termina en `\\n`. Al final, «Total: 15.3 kg».",
  disena: "Dibuja las tres columnas en papel cuadriculado antes de escribir la plantilla.",
  pistas: ("Una sola plantilla: `\"%-6s%-12s%6.1f\\n\"`.", "Un `StringBuilder` y un `append` por línea.", "La última línea no lleva `\\n`."))

#pide-ia([«Dame diez textos feos con los que probar este método»: espacios, vacíos, tildes, mayúsculas.], [Una expresión regular larguísima que ninguno de los dos podría explicar.])

#resumen[
  - `String` no cambia: guarda lo que devuelven sus métodos.
  - `split`, `strip`, `substring`, `indexOf`: con eso se lee casi todo.
  - `String.format` para plantillas; `StringBuilder` para construir en un bucle.
  - Un `Integer` puede ser `null`, y con `==` compara direcciones.
  - Un texto con reglas merece su propia clase, que las compruebe al nacer.
]
