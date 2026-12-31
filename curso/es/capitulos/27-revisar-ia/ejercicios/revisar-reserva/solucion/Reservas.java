import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.TreeSet;

public class Reservas {
    private final Map<String, String> salas = new HashMap<>();

    public boolean reservar(String sala, String persona) {
        boolean libre = !salas.containsKey(sala);
        if (libre) {
            salas.put(sala, persona);
        }
        return libre;
    }

    public boolean liberar(String sala) {
        return salas.remove(sala) != null;
    }

    public Set<String> ocupadas() {
        return new TreeSet<>(salas.keySet());
    }

    public String quien(String sala) {
        return salas.get(sala);
    }
}
