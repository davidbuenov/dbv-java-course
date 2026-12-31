import java.util.ArrayList;
import java.util.List;

public class Viaje {
    private final List<Gasto> gastos = new ArrayList<>();

    public void anotar(Gasto g) {
        gastos.add(g);
    }

    public int total(Categoria categoria) {
        return -1; // TODO
    }

    public Gasto mayor() {
        return null; // TODO
    }
}
