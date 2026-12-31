import java.util.ArrayList;
import java.util.List;

public class ListaInvitados {
    private final List<String> nombres = new ArrayList<>();

    public boolean add(String nombre) {
        boolean nuevo = !nombres.contains(nombre);
        if (nuevo) {
            nombres.add(nombre);
        }
        return nuevo;
    }

    public int size() {
        return nombres.size();
    }
}
