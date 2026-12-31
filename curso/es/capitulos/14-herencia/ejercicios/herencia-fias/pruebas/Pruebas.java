public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("VIP de una entrada de 30", 50, new EntradaVip(30).precio());
        Comprobar.igual("VIP de una entrada de 45", 65, new EntradaVip(45).precio());
    }
}
