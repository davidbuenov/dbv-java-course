public class Registro {
    private int[] lecturas;

    public Registro(int[] lecturas) {
        this.lecturas = lecturas; // TODO
    }

    public int[] getLecturas() {
        return lecturas; // TODO
    }

    public int maxima() {
        int maxima = lecturas[0];
        for (int l : lecturas) {
            if (l > maxima) {
                maxima = l;
            }
        }
        return maxima;
    }
}
