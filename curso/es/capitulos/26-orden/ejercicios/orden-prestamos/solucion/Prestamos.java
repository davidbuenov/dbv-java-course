import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

public class Prestamos {
    public static Prestamo masAntiguo(List<Prestamo> lista) {
        return lista.isEmpty() ? null : Collections.min(lista);
    }

    public static Map<String, List<Prestamo>> porPersona(List<Prestamo> lista) {
        List<Prestamo> ordenada = new ArrayList<>(lista);
        Collections.sort(ordenada);
        Map<String, List<Prestamo>> grupos = new TreeMap<>();
        for (Prestamo p : ordenada) {
            if (!grupos.containsKey(p.persona())) {
                grupos.put(p.persona(), new ArrayList<>());
            }
            grupos.get(p.persona()).add(p);
        }
        return grupos;
    }
}
