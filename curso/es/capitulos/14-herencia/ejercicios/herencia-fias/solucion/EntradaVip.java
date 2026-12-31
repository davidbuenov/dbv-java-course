public class EntradaVip extends Entrada {
    private static final int SUPLEMENTO = 20;

    public EntradaVip(int precio) {
        super(precio);
    }

    @Override
    public int precio() {
        return super.precio() + SUPLEMENTO;
    }
}
