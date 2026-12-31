public class Tiempo {
    // La temperatura más alta de la lista
    static double maxima(double[] valores) {
        double maxima = valores[0];
        for (double v : valores) {
            if (v > maxima) {
                maxima = v;
            }
        }
        return maxima;
    }
}
