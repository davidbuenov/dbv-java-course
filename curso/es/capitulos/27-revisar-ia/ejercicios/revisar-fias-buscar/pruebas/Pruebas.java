public class Pruebas {
    public static void main(String[] args) {
        Socios s = new Socios();
        s.alta("Omar", "600 000 001");
        Comprobar.igual("el de Omar", "600 000 001", s.telefono("Omar"));
        Comprobar.lanza("Sara no existe", IllegalArgumentException.class, () -> s.telefono("Sara"));
    }
}
