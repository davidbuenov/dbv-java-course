public class Pruebas {
    public static void main(String[] args) {
        Object l = new ListaInvitados();
        Comprobar.cierto("no debe ofrecer las otras puertas de una lista, como add(0, nombre)", !(l instanceof java.util.List));
        ListaInvitados fiesta = new ListaInvitados();
        fiesta.add("Eva");
        fiesta.add("Eva");
        fiesta.add("Luis");
        Comprobar.igual("dos personas", 2, fiesta.size());
    }
}
