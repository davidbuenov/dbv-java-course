import java.util.ArrayList;
import java.util.List;

public class Equipo {
    private static final int MAXIMO = 3;
    private final List<String> nombres = new ArrayList<>();

    public boolean fichar(String nombre) {
        boolean cabe = nombres.size() < MAXIMO;
        boolean nuevo = !nombres.contains(nombre);
        if (cabe && nuevo) {
            nombres.add(nombre);
        }
        return cabe && nuevo;
    }

    public List<String> getNombres() {
        return new ArrayList<>(nombres);
    }
}
