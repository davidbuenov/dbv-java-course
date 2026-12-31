public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("normal", true, Contrasenas.valida("tuerca2025"));
        Comprobar.igual("justo 8", true, Contrasenas.valida("tuerca25"));
        Comprobar.igual("solo 7", false, Contrasenas.valida("tuerc25"));
        Comprobar.igual("sin cifras", false, Contrasenas.valida("tuercatuerca"));
        Comprobar.igual("sin letras", false, Contrasenas.valida("1234567890"));
        Comprobar.igual("con un espacio", false, Contrasenas.valida("tuerca 2025"));
        Comprobar.igual("la cifra al principio", true, Contrasenas.valida("2tuercas"));
        Comprobar.igual("vacía", false, Contrasenas.valida(""));
        Comprobar.igual("null", false, Contrasenas.valida(null));
    }
}
