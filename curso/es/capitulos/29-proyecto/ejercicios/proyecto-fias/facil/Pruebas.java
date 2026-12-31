public class Pruebas {
    public static void main(String[] args) {
        java.util.List<Prestamo> l = java.util.List.of(new Prestamo("S-07", "Omar", 10), new Prestamo("M-02", "Eva", 40));
        Comprobar.igual("solo Omar", "Omar: S-07 (12 días)", Aviso.texto(l, 52));
        Comprobar.igual("nadie", "Todo en orden", Aviso.texto(l, 20));
    }
}
