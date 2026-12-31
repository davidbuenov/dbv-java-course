import java.util.ArrayList;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        List<Integer> l = new ArrayList<>(List.of(4, -1, -2, 7));
        Limpieza.sinNegativos(l);
        Comprobar.igual("dos negativos seguidos", List.of(4, 7), l);
        List<Integer> todos = new ArrayList<>(List.of(-1, -2, -3));
        Limpieza.sinNegativos(todos);
        Comprobar.igual("todos negativos", List.of(), todos);
    }
}
