public class Primos {
    static boolean esPrimo(int n) {
        for (int divisor = 2; divisor < n; divisor++) {
            if (n % divisor == 0) {
                return false;
            }
        }
        return n >= 2;
    }

    static int cuantosPrimos(int hasta) {
        int cuenta = 0;
        for (int n = 2; n <= hasta; n++) {
            if (esPrimo(n)) {
                cuenta++;
            }
        }
        return cuenta;
    }
}
