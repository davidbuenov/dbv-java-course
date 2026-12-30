import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Objects;

/**
 * Comprobaciones del curso: compara lo que esperas con lo que devuelve tu programa.
 *
 * Se usa así: {@code Comprobar.igual(5, Calculadora.sumar(2, 3));}
 * Al terminar dice cuántas han ido bien. Si alguna falla, el programa termina con error.
 */
public final class Comprobar {

    /** Un trozo de programa que se quiere ejecutar para mirar qué hace. */
    public interface Accion {
        void hacer() throws Exception;
    }

    private static final PrintStream CONSOLA = System.out;
    private static int bien = 0;
    private static int mal = 0;

    static {
        Runtime.getRuntime().addShutdownHook(new Thread(Comprobar::terminar));
    }

    private Comprobar() {
    }

    // --- Lo que usas tú ---------------------------------------------------------------

    /** ¿Lo obtenido es igual que lo esperado? */
    public static void igual(Object esperado, Object obtenido) {
        igual(null, esperado, obtenido);
    }

    public static void igual(long esperado, long obtenido) {
        igual(null, esperado, obtenido);
    }

    public static void igual(char esperado, char obtenido) {
        igual(null, esperado, obtenido);
    }

    /** Con decimales se admite una diferencia muy pequeña. */
    public static void igual(double esperado, double obtenido) {
        igual(null, esperado, obtenido);
    }

    /** ¿Se cumple la condición? */
    public static void cierto(boolean condicion) {
        cierto(null, condicion);
    }

    // --- Con un texto que dice qué se comprueba ---------------------------------------

    public static void igual(String que, Object esperado, Object obtenido) {
        apuntar(que, Objects.deepEquals(esperado, obtenido), "esperaba " + texto(esperado) + " y salió " + texto(obtenido));
    }

    public static void igual(String que, long esperado, long obtenido) {
        apuntar(que, esperado == obtenido, "esperaba " + esperado + " y salió " + obtenido);
    }

    public static void igual(String que, char esperado, char obtenido) {
        apuntar(que, esperado == obtenido, "esperaba " + texto(esperado) + " y salió " + texto(obtenido));
    }

    public static void igual(String que, double esperado, double obtenido) {
        boolean iguales = Double.compare(esperado, obtenido) == 0 || Math.abs(esperado - obtenido) < 1e-9;
        apuntar(que, iguales, "esperaba " + esperado + " y salió " + obtenido);
    }

    public static void cierto(String que, boolean condicion) {
        apuntar(que, condicion, "no se cumple");
    }

    /** ¿La acción lanza una excepción de ese tipo? */
    public static void lanza(String que, Class<? extends Throwable> tipo, Accion accion) {
        Throwable lanzada = null;
        try {
            accion.hacer();
        } catch (Throwable e) {
            lanzada = e;
        }
        String detalle = "esperaba " + tipo.getSimpleName() + " y " + (lanzada == null ? "no se lanzó nada" : "se lanzó " + lanzada);
        apuntar(que, tipo.isInstance(lanzada), detalle);
    }

    /** Lo que escribe en la consola, línea a línea, sin fijarse en los espacios del final. */
    public static void imprime(String que, String esperado, Accion accion) {
        String salida = salida("", accion);
        apuntar(que, limpio(esperado).equals(limpio(salida)), "esperaba\n" + sangrado(esperado) + "\n  y salió\n" + sangrado(salida));
    }

    /** Ejecuta la acción como si alguien escribiera {@code entrada} en el teclado y devuelve lo que imprime. */
    public static String salida(String entrada, Accion accion) {
        PrintStream antes = System.out;
        InputStream teclado = System.in;
        ByteArrayOutputStream escrito = new ByteArrayOutputStream();
        String error = "";
        System.setOut(new PrintStream(escrito, true, StandardCharsets.UTF_8));
        System.setIn(new ByteArrayInputStream(entrada.getBytes(StandardCharsets.UTF_8)));
        try {
            accion.hacer();
        } catch (Throwable e) {
            error = "\n[el programa se paró: " + e + "]";
        } finally {
            System.out.flush();
            System.setOut(antes);
            System.setIn(teclado);
        }
        return escrito.toString(StandardCharsets.UTF_8) + error;
    }

    // --- Por dentro -------------------------------------------------------------------

    private static void apuntar(String que, boolean correcto, String detalle) {
        String nombre = que == null ? donde() : que;
        if (correcto) {
            bien++;
            CONSOLA.println("✓ " + nombre);
        } else {
            mal++;
            CONSOLA.println("✗ " + nombre + ": " + detalle);
        }
    }

    /** «MiPrueba.java, línea 5»: el sitio desde el que se llamó. */
    private static String donde() {
        return StackWalker.getInstance().walk(pila -> pila
            .filter(marco -> !marco.getClassName().startsWith("Comprobar"))
            .findFirst()
            .map(marco -> marco.getFileName() + ", línea " + marco.getLineNumber())
            .orElse("comprobación"));
    }

    private static String texto(Object valor) {
        String resultado;
        if (valor instanceof String s) {
            resultado = "\"" + s + "\"";
        } else if (valor instanceof Character c) {
            resultado = "'" + c + "'";
        } else {
            String conCorchetes = Arrays.deepToString(new Object[] {valor});
            resultado = conCorchetes.substring(1, conCorchetes.length() - 1);
        }
        return resultado;
    }

    private static String limpio(String s) {
        return s.replace("\r\n", "\n").replaceAll("[ \t]+\n", "\n").strip();
    }

    private static String sangrado(String s) {
        return limpio(s).indent(4).stripTrailing();
    }

    private static void terminar() {
        int total = bien + mal;
        CONSOLA.println(mal == 0 ? "Comprobaciones: " + bien + " de " + total + " bien." : "Comprobaciones: " + mal + " de " + total + " fallan.");
        CONSOLA.flush();
        if (mal > 0) {
            Runtime.getRuntime().halt(1);
        }
    }
}
