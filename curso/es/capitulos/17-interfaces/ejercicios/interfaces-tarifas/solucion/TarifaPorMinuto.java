public class TarifaPorMinuto implements Tarifa {
    private final int centimosPorMinuto;

    public TarifaPorMinuto(int centimosPorMinuto) {
        this.centimosPorMinuto = centimosPorMinuto;
    }

    @Override
    public int coste(int minutos) {
        return minutos * centimosPorMinuto;
    }
}
