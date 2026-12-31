public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("5 grados", "Correcta", con("5"));
        Comprobar.igual("1.9 grados", "Demasiado fría", con("1.9"));
        Comprobar.igual("2 grados, el borde", "Correcta", con("2"));
        Comprobar.igual("8 grados, el borde", "Correcta", con("8"));
        Comprobar.igual("8.1 grados", "Demasiado caliente", con("8.1"));
    }

    static String con(String entrada) {
        return Comprobar.salida(entrada + "\n", () -> Nevera.main(null)).strip();
    }
}
