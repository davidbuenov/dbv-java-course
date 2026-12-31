public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("tres palabras", "AMR", Iniciales.de("Ana María Ruiz"));
        Comprobar.igual("en minúsculas", "OB", Iniciales.de("omar benali"));
    }
}
