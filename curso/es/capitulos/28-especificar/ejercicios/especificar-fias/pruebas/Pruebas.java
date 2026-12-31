public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("el ejemplo", "S-07", Codigos.normalizar(" s-07 "));
        Comprobar.igual("un código corto", "A", Codigos.normalizar("a"));
        Comprobar.lanza("vacío", IllegalArgumentException.class, () -> Codigos.normalizar(""));
        Comprobar.lanza("solo espacios", IllegalArgumentException.class, () -> Codigos.normalizar("   "));
    }
}
