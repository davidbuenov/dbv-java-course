public class SillaElectrica extends Material {
    private static final int GASTO_POR_KM = 4;
    private static final int MINIMO_PARA_PRESTAR = 50;

    private int bateria;

    public SillaElectrica(String codigo, int bateria) {
        super(codigo);
        this.bateria = bateria;
    }

    public void cargar() {
        bateria = 100;
    }

    public void rodar(int km) {
        bateria = Math.max(0, bateria - km * GASTO_POR_KM);
    }

    public int getBateria() {
        return bateria;
    }

    @Override
    public boolean estaLibre() {
        return super.estaLibre() && bateria >= MINIMO_PARA_PRESTAR;
    }

    @Override
    public String toString() {
        return super.toString() + " (" + bateria + " %)";
    }
}
