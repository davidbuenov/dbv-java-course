import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) throws IOException {
        Path ruta = Path.of("prestamos.txt");
        FicheroPrestamos f = new FicheroPrestamos(ruta);
        List<Prestamo> lista = List.of(new Prestamo("S-07", "Omar", 10), new Prestamo("M-02", "Eva", 12));
        Comprobar.igual("sin fichero", List.of(), f.cargar());
        f.guardar(lista);
        Comprobar.igual("el formato", "S-07;Omar;10", Files.readAllLines(ruta).get(0));
        Comprobar.igual("vuelve lo mismo", lista, f.cargar());
        Files.writeString(ruta, "S-07;Omar;10\n\nM-02;Eva;doce\n");
        Comprobar.igual("avisa del número malo", "Línea 3: M-02;Eva;doce", mensaje(f));
        Files.writeString(ruta, "S-07;Omar\n");
        Comprobar.igual("avisa de que falta un campo", "Línea 1: S-07;Omar", mensaje(f));
    }

    static String mensaje(FicheroPrestamos f) throws IOException {
        String mensaje = "(no ha avisado)";
        try {
            f.cargar();
        } catch (IllegalArgumentException e) {
            mensaje = e.getMessage();
        }
        return mensaje;
    }
}
