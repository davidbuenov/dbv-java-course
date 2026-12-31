public class Pruebas {
    public static void main(String[] args) {
        Bonobus bono = new Bonobus();
        bono.recargar(10);
        Comprobar.igual("tras recargar 10 €", 1000, bono.getSaldo());
        bono.pagar(140);
        Comprobar.igual("tras un viaje", 860, bono.getSaldo());
    }
}
