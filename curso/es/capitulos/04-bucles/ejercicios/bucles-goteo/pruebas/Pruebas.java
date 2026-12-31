public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("500 ml a 125 por hora", "4 horas", con("500 125"));
        Comprobar.igual("150 ml a 100: queda justo 50, aún no se avisa", "2 horas", con("150 100"));
        Comprobar.igual("40 ml: ya hay que avisar", "0 horas", con("40 10"));
        Comprobar.igual("50 ml justos", "1 horas", con("50 10"));
    }

    static String con(String entrada) {
        return Comprobar.salida(entrada + "\n", () -> Gotero.main(null)).strip();
    }
}
