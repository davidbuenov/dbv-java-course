public class Pruebas {
    public static void main(String[] args) {
        java.util.List<Prestamo> l = java.util.List.of(new Prestamo("S-07", "Omar", 10), new Prestamo("M-02", "Eva", 12));
        Comprobar.igual("uno de cada", "Omar: S-07 (3 días)\nEva: M-02 (1 día)", Aviso.texto(l, 43));
        Comprobar.igual("nadie", "Todo en orden", Aviso.texto(l, 20));
    }
}
