public class TarifaPlana implements Tarifa {
    private final int precio;

    public TarifaPlana(int precio) {
        this.precio = precio;
    }

    @Override
    public int coste(int minutos) {
        return minutos == 0 ? 0 : precio;
    }
}
