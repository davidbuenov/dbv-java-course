import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) throws IOException {
        Path origen = Path.of("semana.txt");
        Path destino = Path.of("resumen.txt");
        Files.writeString(origen, "lunes;5400\nmartes;muchos\nmiércoles;6600\n\njueves\n");
        Comprobar.igual("el total", 12000, Pasos.resumir(origen, destino));
        Comprobar.igual("el resumen", List.of("Total: 12000", "Descartadas: 2"), Files.readAllLines(destino));
        Files.writeString(origen, "");
        Comprobar.igual("fichero vacío", 0, Pasos.resumir(origen, destino));
        Comprobar.igual("resumen vacío", List.of("Total: 0", "Descartadas: 0"), Files.readAllLines(destino));
    }
}
