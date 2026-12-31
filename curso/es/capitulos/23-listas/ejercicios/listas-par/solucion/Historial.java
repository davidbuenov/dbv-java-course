import java.util.ArrayList;
import java.util.List;

public class Historial<T> {
    private final List<T> elementos = new ArrayList<>();
    private final int maximo;

    public Historial(int maximo) {
        this.maximo = maximo;
    }

    public void anadir(T elemento) {
        elementos.add(elemento);
        if (elementos.size() > maximo) {
            elementos.remove(0);
        }
    }

    public T ultimo() {
        return elementos.isEmpty() ? null : elementos.get(elementos.size() - 1);
    }

    public T deshacer() {
        T ultimo = ultimo();
        if (ultimo != null) {
            elementos.remove(elementos.size() - 1);
        }
        return ultimo;
    }

    public List<T> todos() {
        return List.copyOf(elementos);
    }
}
