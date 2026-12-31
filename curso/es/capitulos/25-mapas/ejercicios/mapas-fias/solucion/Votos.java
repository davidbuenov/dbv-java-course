import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Votos {
    public static String ganador(List<String> votos) {
        Map<String, Integer> cuenta = new HashMap<>();
        for (String v : votos) {
            cuenta.put(v, cuenta.getOrDefault(v, 0) + 1);
        }
        String ganador = null;
        for (String nombre : cuenta.keySet()) {
            if (ganador == null || cuenta.get(nombre) > cuenta.get(ganador)) {
                ganador = nombre;
            }
        }
        return ganador;
    }
}
