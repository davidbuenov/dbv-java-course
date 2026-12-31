import java.util.List;

public class Limpieza {
    public static void sinNegativos(List<Integer> numeros) {
        for (int i = 0; i < numeros.size(); i++) {
            if (numeros.get(i) < 0) {
                numeros.remove(i);
            }
        }
    }
}
