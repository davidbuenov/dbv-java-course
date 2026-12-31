public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("la tabla del 7", tabla(7), con("7"));
        Comprobar.igual("la tabla del 0", tabla(0), con("0"));
    }

    static String con(String entrada) {
        return Comprobar.salida(entrada + "\n", () -> Tabla.main(null)).replace("\r", "").strip();
    }

    static String tabla(int n) {
        String lineas = "";
        for (int i = 1; i <= 10; i++) {
            lineas += n + " x " + i + " = " + n * i + "\n";
        }
        return lineas.strip();
    }
}
