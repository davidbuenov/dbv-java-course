public class Pruebas {
    public static void main(String[] args) {
        Contacto a = new Contacto("Eva", "eva@example.com");
        Contacto b = new Contacto("Eva G.", "EVA@example.com");
        Contacto c = new Contacto("Eva", "otra@example.com");
        Comprobar.igual("mismo correo", true, a.equals(b));
        Comprobar.igual("otro correo", false, a.equals(c));
    }
}
