public class DescuentoSocio extends Descuento {
    @Override
    public double aplicar(double euros) {
        return euros * 0.9;
    }
}
