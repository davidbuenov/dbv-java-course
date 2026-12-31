public class MiPrueba {
    public static void main(String[] args) {
        Acceso acceso = new Acceso();
        Comprobar.igual(true, acceso.claveCorrecta(new String("muleta42")));
        Comprobar.igual(false, acceso.claveCorrecta("1234"));
    }
}
