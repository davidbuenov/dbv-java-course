import java.util.ArrayList;
import java.util.List;

public class Furgoneta {
    private final List<Paquete> paquetes = new ArrayList<>();

    public void cargar(Paquete p) {
        paquetes.add(p);
    }

    public int costeTotal() {
        int total = 0;
        for (Paquete p : paquetes) {
            total += p.coste();
        }
        return total;
    }

    public Paquete masCaro() {
        Paquete caro = null;
        for (Paquete p : paquetes) {
            if (caro == null || p.coste() > caro.coste()) {
                caro = p;
            }
        }
        return caro;
    }
}
