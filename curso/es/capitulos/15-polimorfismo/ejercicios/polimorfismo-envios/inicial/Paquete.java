public class Paquete {
    private static final int FIJO = 300;
    private static final int GRAMOS_POR_CENTIMO = 10;

    private final int gramos;

    public Paquete(int gramos) {
        this.gramos = gramos;
    }

    public int coste() {
        return FIJO + gramos / GRAMOS_POR_CENTIMO;
    }
}
