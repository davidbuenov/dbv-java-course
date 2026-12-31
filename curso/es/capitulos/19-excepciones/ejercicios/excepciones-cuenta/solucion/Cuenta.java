public class Cuenta {
    private int saldo;

    public Cuenta(int inicial) {
        if (inicial < 0) {
            throw new IllegalArgumentException("Saldo inicial negativo: " + inicial);
        }
        saldo = inicial;
    }

    public void ingresar(int c) {
        exigirPositivo(c);
        saldo += c;
    }

    public void sacar(int c) {
        exigirPositivo(c);
        if (c > saldo) {
            throw new SaldoInsuficienteException(c - saldo);
        }
        saldo -= c;
    }

    public int getSaldo() {
        return saldo;
    }

    private static void exigirPositivo(int c) {
        if (c <= 0) {
            throw new IllegalArgumentException("Cantidad no válida: " + c);
        }
    }
}
