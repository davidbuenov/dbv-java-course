import java.util.List;
import java.util.function.Predicate;

public class Buscador {
    public static int cuantos(List<String> lista, Predicate<String> criterio) {
        int n = 0;
        for (String s : lista) {
            if (criterio.test(s)) {
                n++;
            }
        }
        return n;
    }

    public static String primero(List<String> lista, Predicate<String> criterio) {
        String encontrado = null;
        for (String s : lista) {
            if (encontrado == null && criterio.test(s)) {
                encontrado = s;
            }
        }
        return encontrado;
    }

    public static boolean todos(List<String> lista, Predicate<String> criterio) {
        return cuantos(lista, criterio) == lista.size();
    }
}
