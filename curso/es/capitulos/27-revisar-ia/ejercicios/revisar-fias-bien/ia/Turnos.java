import java.util.ArrayList;
import java.util.List;

public class Turnos {
    /** Un grupo por turno, en orden. `turnos` es 1 o más. */
    public static List<List<String>> repartir(List<String> personas, int turnos) {
        List<List<String>> grupos = new ArrayList<>();
        for (int i = 0; i < turnos; i++) {
            grupos.add(new ArrayList<>());
        }
        for (int i = 0; i < personas.size(); i++) {
            grupos.get(i % turnos).add(personas.get(i));
        }
        return grupos;
    }
}
