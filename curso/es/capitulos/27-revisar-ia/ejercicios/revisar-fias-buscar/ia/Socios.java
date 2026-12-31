import java.util.HashMap;
import java.util.Map;

public class Socios {
    private final Map<String, String> telefonos = new HashMap<>();

    public void alta(String nombre, String telefono) {
        telefonos.put(nombre, telefono);
    }

    public String telefono(String nombre) {
        return telefonos.getOrDefault(nombre, "desconocido");
    }
}
