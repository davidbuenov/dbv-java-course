public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("el ejemplo", "S-07", Codigos.normalizar(" s-07 "));
        Comprobar.lanza("vacío", IllegalArgumentException.class, () -> Codigos.normalizar(""));
    }
}
