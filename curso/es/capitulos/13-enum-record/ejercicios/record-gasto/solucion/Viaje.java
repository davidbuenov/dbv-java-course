import java.util.ArrayList;
import java.util.List;

public class Viaje {
    private final List<Gasto> gastos = new ArrayList<>();

    public void anotar(Gasto g) {
        gastos.add(g);
    }

    public int total(Categoria categoria) {
        int suma = 0;
        for (Gasto g : gastos) {
            if (g.categoria() == categoria) {
                suma += g.centimos();
            }
        }
        return suma;
    }

    public Gasto mayor() {
        Gasto mayor = null;
        for (Gasto g : gastos) {
            if (mayor == null || g.centimos() > mayor.centimos()) {
                mayor = g;
            }
        }
        return mayor;
    }
}
