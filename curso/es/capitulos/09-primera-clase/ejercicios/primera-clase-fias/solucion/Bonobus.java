public class Bonobus {
    private int saldo; // en céntimos

    public void recargar(int euros) {
        saldo += euros * 100;
    }

    public boolean pagar(int precio) {
        boolean llega = saldo >= precio;
        if (llega) {
            saldo -= precio;
        }
        return llega;
    }

    public int getSaldo() {
        return saldo;
    }
}
