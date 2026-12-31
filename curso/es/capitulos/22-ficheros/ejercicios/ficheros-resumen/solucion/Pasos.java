import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;

public class Pasos {
    public static int resumir(Path origen, Path destino) throws IOException {
        int total = 0;
        int descartadas = 0;
        for (String linea : Files.readAllLines(origen)) {
            if (!linea.isBlank()) {
                try {
                    total += pasosDe(linea);
                } catch (IllegalArgumentException e) {
                    descartadas++;
                }
            }
        }
        Files.writeString(destino, "Total: " + total + "\nDescartadas: " + descartadas + "\n");
        return total;
    }

    private static int pasosDe(String linea) {
        String[] campos = linea.split(";");
        if (campos.length != 2) {
            throw new IllegalArgumentException("Se esperaban 2 campos: " + linea);
        }
        return Integer.parseInt(campos[1].strip());
    }
}
