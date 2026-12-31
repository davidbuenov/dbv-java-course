public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("normal", 30, new Entrada(30).precio());
        Comprobar.igual("VIP", 50, new EntradaVip(30).precio());
    }
}
