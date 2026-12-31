public class Pruebas {
    public static void main(String[] args) {
        DescuentoSocio d = new DescuentoSocio();
        Comprobar.igual("un 10 % menos", 90.0, d.aplicar(100));
    }
}
