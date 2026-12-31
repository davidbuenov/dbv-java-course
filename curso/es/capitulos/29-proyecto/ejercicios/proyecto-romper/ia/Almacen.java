import java.util.HashMap;
import java.util.Map;

public class Almacen {
    private final Map<String, Material> materiales = new HashMap<>();
    private final Map<String, Prestamo> abiertos = new HashMap<>();

    public void guardar(Material m) {
        if (materiales.containsKey(m.getCodigo())) {
            throw new IllegalArgumentException("Ya existe " + m.getCodigo());
        }
        materiales.put(m.getCodigo(), m);
    }

    public void prestar(String codigo, String persona, int hoy) {
        if (!materiales.containsKey(codigo)) {
            throw new IllegalArgumentException("No existe " + codigo);
        }
        materiales.get(codigo).prestar();
        int suyos = 0;
        for (Prestamo p : abiertos.values()) {
            if (p.persona().equals(persona)) {
                suyos++;
                if (p.retraso(hoy) > 0) {
                    throw new IllegalStateException(persona + " tiene pendiente " + p.codigo());
                }
            }
        }
        if (suyos >= 2) {
            throw new IllegalStateException(persona + " ya tiene " + suyos);
        }
        abiertos.put(codigo, new Prestamo(codigo, persona, hoy));
    }
}
