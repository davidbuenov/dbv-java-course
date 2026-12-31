public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("normal", "AMR", Iniciales.de("Ana María Ruiz"));
        Comprobar.igual("dos espacios en medio", "AR", Iniciales.de("Ana  Ruiz"));
        Comprobar.igual("espacios a los lados", "AR", Iniciales.de("  Ana Ruiz "));
    }
}
