public class Ascensor {
    private int plantas;
    private int planta;

    public Ascensor(int plantas) {
        this.plantas = plantas;
        this.planta = 0;
    }

    public void subir() {
        irA(planta + 1);
    }

    public void bajar() {
        irA(planta - 1);
    }

    public boolean irA(int destino) {
        boolean sePuede = existe(destino);
        if (sePuede) {
            planta = destino;
        }
        return sePuede;
    }

    public int getPlanta() {
        return planta;
    }

    private boolean existe(int n) {
        return n >= 0 && n < plantas;
    }
}
