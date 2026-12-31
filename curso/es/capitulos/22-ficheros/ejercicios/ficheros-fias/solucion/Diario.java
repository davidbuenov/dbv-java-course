import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;

public class Diario {
    public static void anotar(Path ruta, String texto) throws IOException {
        Files.writeString(ruta, texto + "\n", StandardOpenOption.CREATE, StandardOpenOption.APPEND);
    }
}
