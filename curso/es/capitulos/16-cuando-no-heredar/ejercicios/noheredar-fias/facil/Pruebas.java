public class Pruebas {
    public static void main(String[] args) {
        ListaInvitados l = new ListaInvitados();
        Comprobar.igual("entra Eva", true, l.add("Eva"));
        Comprobar.igual("Eva otra vez no", false, l.add("Eva"));
        Comprobar.igual("hay una", 1, l.size());
    }
}
