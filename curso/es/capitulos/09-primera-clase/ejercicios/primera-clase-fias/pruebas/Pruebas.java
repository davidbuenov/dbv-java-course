public class Pruebas {
    public static void main(String[] args) {
        Bonobus bono = new Bonobus();
        bono.recargar(10);
        bono.pagar(140);
        bono.recargar(5);
        Comprobar.igual("10 €, un viaje y otros 5 €", 1360, bono.getSaldo());
        Bonobus vacio = new Bonobus();
        Comprobar.igual("sin saldo no se viaja", false, vacio.pagar(140));
    }
}
