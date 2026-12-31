import java.util.HashSet;
import java.util.Set;

public class MiPrueba {
    public static void main(String[] args) {
        Set<Pegatina> album = new HashSet<>();
        Pegatina p = new Pegatina("rojo");
        album.add(p);
        Comprobar.igual(true, album.contains(new Pegatina("rojo")));
        // Añade aquí la comprobación que lo delata
    }
}
