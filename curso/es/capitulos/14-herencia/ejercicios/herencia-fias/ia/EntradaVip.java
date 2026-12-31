public class EntradaVip extends Entrada {
    public EntradaVip(int precio) {
        super(precio);
    }

    @Override
    public int precio() {
        return 50;
    }
}
