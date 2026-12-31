import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        Equipo a = new Equipo("Tuercas", 10, 12, 8);
        Equipo b = new Equipo("Alicates", 10, 9, 5);
        Equipo c = new Equipo("Martillos", 12, 5, 5);
        Equipo d = new Equipo("Brocas", 10, 20, 11);
        List<Equipo> entrada = List.of(a, b, c, d);
        Comprobar.igual("la tabla", List.of(c, d, b, a), Liga.ordenar(entrada));
        List<Equipo> otra = new java.util.ArrayList<>(entrada);
        Liga.ordenar(otra);
        Comprobar.igual("la lista original no cambia", entrada, otra);
        Comprobar.igual("sin equipos", List.of(), Liga.ordenar(List.of()));
    }
}
