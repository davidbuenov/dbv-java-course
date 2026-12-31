public class Pruebas {
    public static void main(String[] args) {
        Descuento d = new DescuentoSocio();
        Comprobar.igual("un 10 % menos, visto como Descuento", 90.0, d.aplicar(100));
        Comprobar.igual("sin socio no hay rebaja", 100.0, new Descuento().aplicar(100));
    }
}
