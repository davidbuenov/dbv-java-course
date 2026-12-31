public class Fraccion {
    private final int numerador;
    private final int denominador;

    public Fraccion(int numerador, int denominador) {
        this.numerador = numerador;     // TODO
        this.denominador = denominador; // TODO
    }

    // TODO: equals y hashCode

    /** El mayor número que divide a los dos. Siempre positivo si b lo es. */
    private static int mcd(int a, int b) {
        int x = Math.abs(a);
        int y = b;
        while (x != 0) {
            int resto = y % x;
            y = x;
            x = resto;
        }
        return y;
    }

    @Override
    public String toString() {
        return numerador + "/" + denominador;
    }
}
