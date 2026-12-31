import java.util.ArrayList;
import java.util.List;

public class Almacen {
    private final List<Material> materiales = new ArrayList<>();

    public void guardar(Material m) {
        materiales.add(m);
    }

    public Material prestar(String tipo) {
        Material elegido = null;
        for (Material m : materiales) {
            if (elegido == null && m.esDeTipo(tipo) && m.estaLibre()) {
                elegido = m;
            }
        }
        if (elegido != null) {
            elegido.prestar();
        }
        return elegido;
    }

    public boolean devolver(String codigo) {
        Material m = buscar(codigo);
        boolean estabaPrestado = m != null && !m.estaLibre();
        if (estabaPrestado) {
            m.devolver();
        }
        return estabaPrestado;
    }

    private Material buscar(String codigo) {
        Material encontrado = null;
        for (Material m : materiales) {
            if (m.getCodigo().equals(codigo)) {
                encontrado = m;
            }
        }
        return encontrado;
    }
}
