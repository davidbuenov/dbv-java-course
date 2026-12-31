public class MiPrueba {
    public static void main(String[] args) {
        Acceso acceso = new Acceso();
        Comprobar.igual(true, acceso.claveCorrecta("muleta42"));
        Comprobar.igual(false, acceso.claveCorrecta("1234"));
        // Añade aquí la comprobación que lo delata
    }
}
