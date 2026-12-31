import java.util.HashMap;
import java.util.Map;
import java.util.Set;

public class Reservas {
    private final Map<String, String> salas = new HashMap<>();

    public boolean reservar(String sala, String persona) {
        String anterior = salas.put(sala, persona);
        return anterior == null;
    }

    public boolean liberar(String sala) {
        boolean ocupada = salas.containsValue(sala);
        salas.remove(sala);
        return ocupada;
    }

    public Set<String> ocupadas() {
        return salas.keySet();
    }

    public String quien(String sala) {
        return salas.get(sala);
    }
}
