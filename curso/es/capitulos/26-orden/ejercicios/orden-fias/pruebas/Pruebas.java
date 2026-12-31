import java.util.ArrayList;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        List<Producto> l = new ArrayList<>(List.of(new Producto("gasa", 2.95), new Producto("venda", 2.10), new Producto("tirita", 2.90)));
        Catalogo.ordenar(l);
        Comprobar.igual("2.10 va primero", "venda", l.get(0).nombre());
        Comprobar.igual("2.90 va segundo", "tirita", l.get(1).nombre());
        Comprobar.igual("2.95 va última", "gasa", l.get(2).nombre());
    }
}
