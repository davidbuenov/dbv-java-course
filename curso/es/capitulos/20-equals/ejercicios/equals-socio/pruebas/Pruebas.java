public class Pruebas {
    public static void main(String[] args) {
        Socio a = new Socio(1003, "Omar", "600 000 001");
        Socio b = new Socio(1003, "Omar", "600 000 002");
        Socio c = new Socio(1004, "Omar", "600 000 001");
        Comprobar.igual("mismo número", true, a.equals(b));
        Comprobar.igual("mismo hashCode", a.hashCode(), b.hashCode());
        a.setTelefono("600 000 003");
        Comprobar.igual("cambiar de teléfono no lo cambia", true, b.equals(a));
        Comprobar.igual("otro número", false, a.equals(c));
        Comprobar.igual("con null", false, a.equals(null));
        Comprobar.igual("con un texto", false, a.equals("1003 Omar"));
        Comprobar.igual("toString", "1003 Omar", a.toString());
        Comprobar.cierto("las listas lo encuentran", java.util.List.of(a, c).contains(new Socio(1004, "", "")));
    }
}
