import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        Historial<String> h = new Historial<>(3);
        Comprobar.igual("vacío, último", null, h.ultimo());
        Comprobar.igual("vacío, deshacer", null, h.deshacer());
        h.anadir("a");
        h.anadir("b");
        h.anadir("c");
        h.anadir("d");
        Comprobar.igual("olvida el más antiguo", List.of("b", "c", "d"), h.todos());
        Comprobar.igual("último", "d", h.ultimo());
        Comprobar.igual("deshacer", "d", h.deshacer());
        Comprobar.igual("quedan dos", List.of("b", "c"), h.todos());
        Comprobar.lanza("la copia no se toca", UnsupportedOperationException.class, () -> h.todos().add("x"));
        Historial<Integer> n = new Historial<>(1);
        n.anadir(7);
        n.anadir(8);
        Comprobar.igual("también con números", List.of(8), n.todos());
    }
}
