public class PaqueteFragil extends Paquete {
    private static final int SUPLEMENTO = 250;

    public PaqueteFragil(int gramos) {
        super(gramos);
    }

    @Override
    public int coste() {
        return super.coste() + SUPLEMENTO;
    }
}
