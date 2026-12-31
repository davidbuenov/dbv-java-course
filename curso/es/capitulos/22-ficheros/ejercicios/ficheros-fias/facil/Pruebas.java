import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Pruebas {
    public static void main(String[] args) throws IOException {
        Path ruta = Path.of("diario.txt");
        Diario.anotar(ruta, "Hoy ha llovido");
        Comprobar.igual("una anotación", "Hoy ha llovido\n", Files.readString(ruta));
    }
}
