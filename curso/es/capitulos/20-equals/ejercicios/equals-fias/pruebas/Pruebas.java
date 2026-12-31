public class Pruebas {
    public static void main(String[] args) {
        Contacto a = new Contacto("Eva", "eva@example.com");
        Contacto b = new Contacto("Eva G.", "EVA@example.com");
        Comprobar.igual("son iguales", true, a.equals(b));
        Comprobar.igual("y su hashCode también", a.hashCode(), b.hashCode());
    }
}
