// =============================================================================
// dbv-java-course — Capítulo 22
// Copyright (c) 2026 David Bueno Vallejo
// Licensed under the MIT License. See LICENSE for details.
// Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
// =============================================================================
#import "/comun/bloques.typ": *
#show: base

#capitulo("ficheros", "Leer y guardar: consola y ficheros", numero: 22, bloque: "Bloque 4. Programas que aguantan", ensena: ("ficheros",), necesita: ("excepciones", "teclado", "listas", "formato", "stringbuilder"))

Todo lo que ha guardado el almacén de Lola desaparece al cerrar el programa. Las variables viven en la memoria, y la memoria se vacía. Para que algo dure hay que escribirlo en un *fichero*.

#codigo("ficheros-ida-vuelta", ```java
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Guardar {
    public static void main(String[] args) throws IOException {
        Path ruta = Path.of("prestamos.txt");
        Files.writeString(ruta, "S-07;Omar\nM-02;Eva\n");
        for (String linea : Files.readAllLines(ruta)) {
            System.out.println("> " + linea);
        }
    }
}
```, ejecutable: true, salida: "> S-07;Omar\n> M-02;Eva")

- `Path` es una *ruta*: dice dónde está algo. No abre nada ni comprueba que exista.
- `Files` es una caja de herramientas: `writeString`, `readString`, `readAllLines`, `exists`…

En esta app, cada programa trabaja en su propia carpeta, y los ficheros que crea aparecen junto a la salida. En Eclipse, busca el fichero en la carpeta del proyecto y pulsa F5 para que se vea.

#ojo[`writeString` *borra lo que hubiera*. Para añadir al final: `Files.writeString(ruta, texto, StandardOpenOption.CREATE, StandardOpenOption.APPEND)`.]

== throws IOException

El fichero puede no estar, el disco puede llenarse. Son problemas de fuera, así que Java usa una excepción *comprobada*, y el compilador no te deja mirar a otro lado. O la capturas o la anuncias con `throws`.

En los ejemplos cortos la anunciamos en `main`. En un programa de verdad, alguien tiene que hacerse cargo:

#codigo("ficheros-no-esta", ```java
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.NoSuchFileException;
import java.nio.file.Path;

public class Cargar {
    public static void main(String[] args) {
        try {
            System.out.println(Files.readString(Path.of("agenda.txt")));
        } catch (NoSuchFileException e) {
            System.out.println("Aún no hay agenda: se empieza vacía");
        } catch (IOException e) {
            System.out.println("No se puede leer: " + e.getMessage());
        }
    }
}
```, ejecutable: true, salida: "Aún no hay agenda: se empieza vacía")

Que no exista el fichero la primera vez es *normal*. Que no se pueda leer, no. Por eso hay dos `catch`, y el concreto va antes.

#reto("ficheros-senalar", "senalar", "Una línea no compila. ¿Cuál?", codigo: ```java
import java.nio.file.Files;
import java.nio.file.Path;

public class Leer {
    public static void main(String[] args) {
        Path ruta = Path.of("datos.txt");
        boolean esta = Files.exists(ruta);
        String todo = Files.readString(ruta);
        System.out.println(esta + todo);
    }
}
```, respuesta: (linea: 8), explicacion: "`unreported exception IOException; must be caught or declared to be thrown`. `Path.of` solo escribe la ruta y `exists` contesta sí o no. La que puede fallar es `readString`.", pistas: ("¿Cuál de las tres operaciones tiene que abrir el fichero?",))

== De líneas a objetos, y vuelta

El formato más sencillo es una línea por objeto, con un separador. Se llama CSV y lo abre cualquier hoja de cálculo:

#codigo("ficheros-csv", ```java
// Material.java
public record Material(String codigo, String nombre, double peso) {
    public String aLinea() {
        return codigo + ";" + nombre + ";" + peso;
    }

    public static Material deLinea(String linea) {
        String[] p = linea.split(";");
        return new Material(p[0], p[1], Double.parseDouble(p[2]));
    }
}
// Main.java
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Main {
    public static void main(String[] args) throws IOException {
        double total = 0;
        for (String linea : Files.readAllLines(Path.of("almacen.csv"))) {
            Material m = Material.deLinea(linea);
            total += m.peso();
            System.out.println(m.nombre());
        }
        System.out.println("En total, " + total + " kg");
    }
}
// almacen.csv
S-07;silla de ruedas;14.5
M-02;muleta;0.5
```, ejecutable: true, salida: "silla de ruedas\nmuleta\nEn total, 15.0 kg")

`almacen.csv` tiene su propia pestaña: cámbialo y vuelve a ejecutar.

== Cada uno en su sitio

¿Debería `Material` tener un método `guardarEnFichero()`? Entonces no podrías usar un material sin arrastrar ficheros, ni probarlo sin tocar el disco. Leer y escribir es *otro trabajo*, y merece otra clase:

#clases((
  ficha("Material", sabe: ("código, nombre, peso",), hace: ("cuida sus reglas",), etiqueta: "modelo"),
  ficha("Almacen", sabe: ("sus materiales",), hace: ("presta, busca, cuenta",), etiqueta: "modelo"),
  ficha("FicheroAlmacen", sabe: ("la ruta",), hace: ("carga y guarda",), etiqueta: "ficheros"),
), flechas: ("tiene", "lo usa"))

El día que Lola quiera una base de datos, cambia una clase. Las otras dos ni se enteran.

#reto("ficheros-repartir", "repartir", "¿Dónde pondrías cada cosa?",
  opciones: ("Modelo", "Ficheros", "Pantalla"),
  piezas: (
    (texto: "Un préstamo no puede durar más de 30 días", acepta: ("Modelo",), porque: ("Modelo": "Es una regla del problema, venga el dato de donde venga.", "Ficheros": "Si mañana llega por teclado, la regla no se aplicaría.", "Pantalla": "Una regla no debería depender de cómo se dibuja.")),
    (texto: "Los campos se separan con punto y coma", acepta: ("Ficheros",), porque: ("Modelo": "A una silla le da igual el separador.", "Ficheros": "Es un detalle del formato y se queda aquí encerrado.", "Pantalla": "En pantalla no hay puntos y coma.")),
    (texto: "Preguntar «¿seguro que quieres borrar?»", acepta: ("Pantalla",), porque: ("Modelo": "El modelo no habla con nadie.", "Ficheros": "Tampoco.", "Pantalla": "Es la que está delante de la persona.")),
  ),
  explicacion: "Si puedes cambiar el fichero por una base de datos sin tocar las reglas, el reparto es bueno.")

== Lo que se abre, se cierra

`readAllLines` abre, lee todo y cierra. Con ficheros enormes conviene ir línea a línea, y entonces eres tú quien tiene que cerrar. El `try` con paréntesis lo hace solo, *aunque algo falle a mitad*:

#codigo("ficheros-recursos", ```java
import java.io.IOException;
import java.io.PrintWriter;
import java.nio.file.Path;
import java.util.Scanner;

public class Recursos {
    public static void main(String[] args) throws IOException {
        try (PrintWriter salida = new PrintWriter("lista.txt")) {
            salida.println("vendas");
            salida.printf("%d tiritas%n", 20);
        }
        try (Scanner entrada = new Scanner(Path.of("lista.txt"))) {
            while (entrada.hasNextLine()) {
                System.out.println(entrada.nextLine());
            }
        }
    }
}
```, ejecutable: true, salida: "vendas\n20 tiritas")

Si olvidas cerrar un `PrintWriter`, lo escrito puede quedarse a medio camino: el fichero aparece vacío y no hay ningún error. Con `try (…)` no te puede pasar.

En apuntes y libros verás también la clase `File`, anterior a `Path`. Hace un papel parecido.

== La trampa del teclado

`Scanner` lee igual del teclado que de un fichero, y tiene una trampa famosa:

#codigo("ficheros-scanner", ```java
import java.util.Scanner;

public class Alta {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int edad = sc.nextInt();
        String nombre = sc.nextLine();
        System.out.println("[" + nombre + "] " + edad);
    }
}
```, ejecutable: true, entrada: "42\nOmar\n", salida: "[] 42")

¿Y Omar? Has tecleado `42` e Intro. `nextInt` se lleva el 42 y *deja el Intro*. `nextLine` lee hasta el próximo Intro… que es ese: una línea vacía. El remedio más limpio es leer siempre líneas enteras y convertir: `int edad = Integer.parseInt(sc.nextLine());`.

#dialogo(
  ("rust", [¿Dónde has guardado los planos?]),
  ("baby", "contento", [En una variable.]),
  ("rust", "duda", [¿Y luego?]),
  ("baby", [Luego me he ido a dormir.]),
  ("rust", "serio", [Apagado.]),
  ("baby", "susto", [… ¿Qué planos?]),
)

== ¿Te fías de la IA?

#reto("ficheros-fias", "fias", "Una IA escribe `Diario.anotar(ruta, texto)`: añade una línea al final del fichero. La prueba pasa. ¿Te fías?",
  lineas: (8, 8),
  arreglos: (
    (texto: "        Files.writeString(ruta, texto + \"\\n\", StandardOpenOption.CREATE, StandardOpenOption.APPEND);", bien: true, porque: "`CREATE` lo crea si no existe y `APPEND` escribe al final sin borrar."),
    (texto: "        Files.writeString(ruta, texto + \"\\n\", StandardOpenOption.APPEND);", porque: "Sin `CREATE`, la primera vez falla: el fichero todavía no existe."),
    (texto: "        Files.writeString(ruta, Files.readString(ruta) + texto + \"\\n\");", porque: "La primera vez no hay nada que leer y lanza una excepción."),
  ),
  pistas: ("La prueba anota una sola vez.", "¿Qué hace `writeString` con lo que ya había?"),
  explicacion: "Cada anotación borraba las anteriores. Es de los fallos más caros que hay, porque *destruye datos* y no da ningún error. Con ficheros, prueba siempre a hacer dos veces lo mismo.")

#ejercicio("ficheros-almacen", "Que no se pierda nada",
  enunciado: "Completa `FicheroMateriales`, que se crea con una ruta:\n- `guardar(lista)`: escribe una línea por material, «código;nombre;peso»;\n- `cargar()`: devuelve la lista. Si el fichero no existe, una lista vacía. Las líneas en blanco se saltan.\nLos dos métodos anuncian `IOException`. Lo que guardas tiene que ser lo que cargas.",
  disena: "¿Qué pasa la primera vez que Lola abre el programa?",
  pistas: ("`Files.exists(ruta)` antes de leer.", "Compón todo el texto con un `StringBuilder` y escríbelo de una vez.", "`linea.isBlank()` detecta las líneas en blanco."))

#ejercicio("ficheros-resumen", "Un fichero con erratas",
  enunciado: "`Pasos.resumir(origen, destino)` lee un fichero con líneas «lunes;5400». Escribe en `destino` dos líneas: «Total: 12000» y «Descartadas: 1», contando como descartada cualquier línea sin dos campos o con un número ilegible. Las vacías no cuentan. Devuelve el total.",
  disena: "Separa el trabajo en dos: entender una línea y manejar los ficheros. ¿Cuál puedes probar sin tocar el disco?",
  pistas: ("Un bucle sobre `Files.readAllLines(origen)`.", "Dentro, un `try` para la conversión; `ArrayIndexOutOfBoundsException` no: comprueba antes cuántos campos hay."))

#pide-ia([«¿Qué puede salir mal en este método que lee un fichero?». Compara su lista con la tuya.], [Ejecutar sin leer un programa que borre o mueva ficheros. Primero, léelo; luego, con una copia.])

#resumen[
  - `Files.readAllLines` y `Files.writeString` resuelven casi todo. `writeString` borra lo anterior.
  - `IOException` es comprobada: se captura o se anuncia con `throws`.
  - `try (…)` cierra solo, pase lo que pase.
  - El modelo no sabe de ficheros: eso es trabajo de otra clase.
  - Del teclado, líneas enteras, y luego se convierte.
]
