import java.util.ArrayList;
import java.util.List;

public class Agenda {
    private static final int MAXIMO = 3;

    private final List<String> citas = new ArrayList<>();

    public boolean apuntar(String cita) {
        boolean cabe = citas.size() < MAXIMO;
        if (cabe) {
            citas.add(cita);
        }
        return cabe;
    }

    public boolean tachar(String cita) {
        return citas.remove(cita);
    }

    public int cuantas() {
        return citas.size();
    }

    public List<String> citas() {
        return new ArrayList<>(citas);
    }
}
