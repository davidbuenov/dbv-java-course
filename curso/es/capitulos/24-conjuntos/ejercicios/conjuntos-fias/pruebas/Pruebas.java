import java.util.HashSet;
import java.util.Set;

public class Pruebas {
    public static void main(String[] args) {
        Set<String> antes = new HashSet<>(Set.of("Omar", "Eva"));
        Set<String> ahora = new HashSet<>(Set.of("Eva", "Sara"));
        Comprobar.igual("solo Sara es nueva", Set.of("Sara"), Comparador.nuevos(antes, ahora));
        Comprobar.igual("«ahora» no cambia", Set.of("Eva", "Sara"), ahora);
        Comprobar.igual("«antes» tampoco", Set.of("Omar", "Eva"), antes);
    }
}
