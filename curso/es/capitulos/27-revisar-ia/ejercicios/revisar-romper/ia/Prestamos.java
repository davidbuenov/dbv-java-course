import java.util.List;

public class Prestamos {
    public static int maximoRetraso(List<Integer> dias, int plazo) {
        int peor = 0;
        for (int d : dias) {
            if (d > peor) {
                peor = d;
            }
        }
        return peor - plazo;
    }
}
