import java.util.ArrayDeque;
import java.util.Queue;

public class ListaEspera {
    private final Queue<String> cola = new ArrayDeque<>();

    public boolean apuntar(String nombre) {
        boolean nuevo = !cola.contains(nombre);
        if (nuevo) {
            cola.offer(nombre);
        }
        return nuevo;
    }

    public String siguiente() {
        return cola.poll();
    }

    public int puesto(String nombre) {
        int puesto = 0;
        int i = 0;
        for (String n : cola) {
            i++;
            if (n.equals(nombre)) {
                puesto = i;
            }
        }
        return puesto;
    }

    public boolean borrarse(String nombre) {
        return cola.remove(nombre);
    }
}
