import java.util.Objects;

public class Fraccion {
    private final int numerador;
    private final int denominador;

    public Fraccion(int numerador, int denominador) {
        if (denominador <= 0) {
            throw new IllegalArgumentException("Denominador no válido: " + denominador);
        }
        int divisor = mcd(numerador, denominador);
        this.numerador = numerador / divisor;
        this.denominador = denominador / divisor;
    }

    @Override
    public boolean equals(Object otro) {
        return otro instanceof Fraccion f && numerador == f.numerador && denominador == f.denominador;
    }

    @Override
    public int hashCode() {
        return Objects.hash(numerador, denominador);
    }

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
