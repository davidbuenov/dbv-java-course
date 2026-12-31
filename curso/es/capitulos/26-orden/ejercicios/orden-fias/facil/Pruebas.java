import java.util.ArrayList;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        List<Producto> l = new ArrayList<>(List.of(new Producto("silla", 90), new Producto("venda", 3), new Producto("muleta", 25)));
        Catalogo.ordenar(l);
        Comprobar.igual("de barato a caro", "venda", l.get(0).nombre());
        Comprobar.igual("la más cara, al final", "silla", l.get(2).nombre());
    }
}
