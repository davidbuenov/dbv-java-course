import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;

public class FicheroMateriales {
    private final Path ruta;

    public FicheroMateriales(Path ruta) {
        this.ruta = ruta;
    }

    public void guardar(List<Material> materiales) throws IOException {
        StringBuilder sb = new StringBuilder();
        for (Material m : materiales) {
            sb.append(m.codigo() + ";" + m.nombre() + ";" + m.peso() + "\n");
        }
        Files.writeString(ruta, sb.toString());
    }

    public List<Material> cargar() throws IOException {
        List<Material> materiales = new ArrayList<>();
        if (Files.exists(ruta)) {
            for (String linea : Files.readAllLines(ruta)) {
                if (!linea.isBlank()) {
                    materiales.add(deLinea(linea));
                }
            }
        }
        return materiales;
    }

    private static Material deLinea(String linea) {
        String[] campos = linea.split(";");
        return new Material(campos[0], campos[1], Double.parseDouble(campos[2]));
    }
}
