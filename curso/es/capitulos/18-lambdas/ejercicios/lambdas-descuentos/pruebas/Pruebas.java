public class Pruebas {
    public static void main(String[] args) {
        Descuento diez = Tienda.porcentaje(10);
        Descuento cinco = Tienda.fijo(500);
        Comprobar.igual("10 % de 2000", 1800, diez.aplicar(2000));
        Comprobar.igual("5 € menos", 1500, cinco.aplicar(2000));
        Comprobar.igual("no baja de 0", 0, cinco.aplicar(300));
        Comprobar.igual("10 % y luego 5 €", 1300, Tienda.encadenar(diez, cinco).aplicar(2000));
        Comprobar.igual("5 € y luego 10 %", 1350, Tienda.encadenar(cinco, diez).aplicar(2000));
        Comprobar.igual("mejor con 2000", 1500, Tienda.mejor(diez, cinco).aplicar(2000));
        Comprobar.igual("mejor con 10000", 9000, Tienda.mejor(diez, cinco).aplicar(10000));
    }
}
