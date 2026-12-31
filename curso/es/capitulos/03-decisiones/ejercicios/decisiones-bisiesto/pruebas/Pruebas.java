public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("2024", "Bisiesto", con("2024"));
        Comprobar.igual("2023", "Normal", con("2023"));
        Comprobar.igual("1900", "Normal", con("1900"));
        Comprobar.igual("2000", "Bisiesto", con("2000"));
    }

    static String con(String entrada) {
        return Comprobar.salida(entrada + "\n", () -> Bisiesto.main(null)).strip();
    }
}
