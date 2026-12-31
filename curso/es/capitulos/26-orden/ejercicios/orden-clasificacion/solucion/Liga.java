import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

public class Liga {
    public static List<Equipo> ordenar(List<Equipo> equipos) {
        List<Equipo> tabla = new ArrayList<>(equipos);
        tabla.sort(Comparator.comparingInt(Equipo::puntos).reversed()
            .thenComparing(Comparator.comparingInt(Equipo::diferencia).reversed())
            .thenComparing(Equipo::nombre));
        return tabla;
    }
}
