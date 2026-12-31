import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class Almacen {
    private static final int MAXIMO_POR_PERSONA = 2;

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
        exigirQuePuedaPedir(persona, hoy);
        materiales.get(codigo).prestar();
        abiertos.put(codigo, new Prestamo(codigo, persona, hoy));
    }

    public void devolver(String codigo, boolean roto) {
        if (!abiertos.containsKey(codigo)) {
            throw new IllegalStateException(codigo + " no está prestado");
        }
        materiales.get(codigo).devolver(roto);
        abiertos.remove(codigo);
    }

    public List<Prestamo> retrasados(int hoy) {
        List<Prestamo> lista = new ArrayList<>(abiertos.values());
        lista.removeIf(p -> p.retraso(hoy) == 0);
        lista.sort(Comparator.comparingInt((Prestamo p) -> p.retraso(hoy)).reversed().thenComparing(Prestamo::codigo));
        return lista;
    }

    private void exigirQuePuedaPedir(String persona, int hoy) {
        List<Prestamo> suyos = deLaPersona(persona);
        if (suyos.size() >= MAXIMO_POR_PERSONA) {
            throw new IllegalStateException(persona + " ya tiene " + suyos.size());
        }
        for (Prestamo p : suyos) {
            if (p.retraso(hoy) > 0) {
                throw new IllegalStateException(persona + " tiene pendiente " + p.codigo());
            }
        }
    }

    private List<Prestamo> deLaPersona(String persona) {
        List<Prestamo> suyos = new ArrayList<>();
        for (Prestamo p : abiertos.values()) {
            if (p.persona().equals(persona)) {
                suyos.add(p);
            }
        }
        return suyos;
    }
}
