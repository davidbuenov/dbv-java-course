import java.util.HashSet;
import java.util.Set;

public class Comparador {
    public static Set<String> nuevos(Set<String> antes, Set<String> ahora) {
        ahora.removeAll(antes);
        return ahora;
    }
}
