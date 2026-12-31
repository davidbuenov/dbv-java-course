import java.util.ArrayList;
import java.util.List;

public class Pruebas {
    public static void main(String[] args) {
        List<Integer> l = new ArrayList<>(List.of(4, -1, 7, -3));
        Limpieza.sinNegativos(l);
        Comprobar.igual("quedan los positivos", List.of(4, 7), l);
    }
}
