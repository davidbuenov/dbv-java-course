import java.io.IOException;
import java.nio.file.Path;
import java.util.List;

public class FicheroMateriales {
    private final Path ruta;

    public FicheroMateriales(Path ruta) {
        this.ruta = ruta;
    }

    public void guardar(List<Material> materiales) throws IOException {
        // TODO
    }

    public List<Material> cargar() throws IOException {
        return null; // TODO
    }
}
