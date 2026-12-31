public class Huerto {
    static int secas(int[] humedades, int limite) {
        int cuenta = 0;
        for (int h : humedades) {
            if (h < limite) {
                cuenta++;
            }
        }
        return cuenta;
    }

    static int primeraSeca(int[] humedades, int limite) {
        for (int i = 0; i < humedades.length; i++) {
            if (humedades[i] < limite) {
                return i;
            }
        }
        return -1;
    }

    static void regar(int[] humedades, int cantidad) {
        for (int i = 0; i < humedades.length; i++) {
            humedades[i] += cantidad;
            if (humedades[i] > 100) {
                humedades[i] = 100;
            }
        }
    }
}
