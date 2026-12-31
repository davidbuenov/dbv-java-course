import java.util.HashMap;
import java.util.Map;
import java.util.TreeMap;

public class Almacen {
    private final Map<String, Material> porCodigo = new HashMap<>();

    public void guardar(Material m) {
        if (porCodigo.containsKey(m.codigo())) {
            throw new IllegalArgumentException("Ya existe el código " + m.codigo());
        }
        porCodigo.put(m.codigo(), m);
    }

    public Material buscar(String codigo) {
        return porCodigo.get(codigo);
    }

    public Map<String, Integer> cuantosPorTipo() {
        Map<String, Integer> cuenta = new TreeMap<>();
        for (Material m : porCodigo.values()) {
            cuenta.put(m.tipo(), cuenta.getOrDefault(m.tipo(), 0) + 1);
        }
        return cuenta;
    }
}
