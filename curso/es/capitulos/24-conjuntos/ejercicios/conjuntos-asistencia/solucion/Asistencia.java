import java.util.List;
import java.util.Set;
import java.util.TreeSet;

public class Asistencia {
    private final Set<String> alguna = new TreeSet<>();
    private final Set<String> siempre = new TreeSet<>();
    private int sesiones = 0;

    public void sesion(List<String> nombres) {
        if (sesiones == 0) {
            siempre.addAll(nombres);
        } else {
            siempre.retainAll(nombres);
        }
        alguna.addAll(nombres);
        sesiones++;
    }

    public Set<String> alguna() {
        return new TreeSet<>(alguna);
    }

    public Set<String> siempre() {
        return new TreeSet<>(siempre);
    }
}
