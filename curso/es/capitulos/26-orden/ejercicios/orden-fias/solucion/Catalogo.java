import java.util.List;

public class Catalogo {
    /** Ordena la lista que recibe, de más barato a más caro. */
    public static void ordenar(List<Producto> productos) {
        productos.sort((a, b) -> Double.compare(a.precio(), b.precio()));
    }
}
