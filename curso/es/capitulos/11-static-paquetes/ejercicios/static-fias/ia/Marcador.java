public class Marcador {
    private static int puntos = 0;

    public void sumar(int n) {
        puntos += n;
    }

    public int getPuntos() {
        return puntos;
    }
}
