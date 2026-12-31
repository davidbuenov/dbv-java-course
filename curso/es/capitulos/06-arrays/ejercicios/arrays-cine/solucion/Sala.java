public class Sala {
    static int libres(boolean[][] sala) {
        int cuenta = 0;
        for (boolean[] fila : sala) {
            for (boolean ocupada : fila) {
                if (!ocupada) {
                    cuenta++;
                }
            }
        }
        return cuenta;
    }

    static boolean hayDosJuntas(boolean[] fila) {
        for (int i = 0; i < fila.length - 1; i++) {
            if (!fila[i] && !fila[i + 1]) {
                return true;
            }
        }
        return false;
    }
}
