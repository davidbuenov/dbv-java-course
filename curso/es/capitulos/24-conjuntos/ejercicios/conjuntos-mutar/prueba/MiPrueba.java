import java.util.HashSet;
import java.util.Set;

public class MiPrueba {
    public static void main(String[] args) {
        Set<Pegatina> album = new HashSet<>();
        Pegatina p = new Pegatina("rojo");
        album.add(p);
        p.pintar("azul");
        Comprobar.igual("la que metí sigue estando", true, album.contains(p));
    }
}
