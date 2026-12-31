import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class Pruebas {
    public static void main(String[] args) {
        Prestamo p1 = new Prestamo("S-07", "Omar", 40);
        Prestamo p2 = new Prestamo("M-02", "Eva", 12);
        Prestamo p3 = new Prestamo("A-01", "Omar", 12);
        List<Prestamo> lista = List.of(p1, p2, p3);
        Comprobar.cierto("antes el día 12 que el 40", p2.compareTo(p1) < 0);
        Comprobar.cierto("mismo día: por código", p3.compareTo(p2) < 0);
        Comprobar.igual("consigo mismo", 0, p1.compareTo(p1));
        Comprobar.igual("el más antiguo", p3, Prestamos.masAntiguo(lista));
        Comprobar.igual("lista vacía", null, Prestamos.masAntiguo(List.of()));
        Map<String, List<Prestamo>> grupos = Prestamos.porPersona(lista);
        Comprobar.igual("personas en orden", "[Eva, Omar]", "" + grupos.keySet());
        Comprobar.igual("los de Omar, en orden", List.of(p3, p1), grupos.get("Omar"));
        List<Prestamo> otra = new ArrayList<>(lista);
        Prestamos.porPersona(otra);
        Comprobar.igual("la lista original no cambia", lista, otra);
    }
}
