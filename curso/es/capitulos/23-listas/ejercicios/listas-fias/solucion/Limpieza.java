import java.util.List;

public class Limpieza {
    public static void sinNegativos(List<Integer> numeros) {
        numeros.removeIf(n -> n < 0);
    }
}
