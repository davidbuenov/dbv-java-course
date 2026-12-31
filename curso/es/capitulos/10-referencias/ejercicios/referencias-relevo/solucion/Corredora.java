public class Corredora {
    private Testigo testigo;

    public void recibir(Testigo t) {
        testigo = t;
    }

    public void pasarA(Corredora otra) {
        if (testigo != null) {
            otra.recibir(testigo);
            testigo = null;
        }
    }

    public boolean tieneTestigo() {
        return testigo != null;
    }

    public void correr(int metros) {
        if (testigo != null) {
            testigo.sumar(metros);
        }
    }
}
