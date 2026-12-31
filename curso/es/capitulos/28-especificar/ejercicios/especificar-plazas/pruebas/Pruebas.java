public class Pruebas {
    public static void main(String[] args) {
        Taller t = new Taller(2);
        Comprobar.igual("Ana entra", true, t.inscribir("Ana"));
        Comprobar.igual("Ana otra vez no", false, t.inscribir("Ana"));
        Comprobar.igual("queda una plaza", 1, t.libres());
        Comprobar.igual("Luis entra", true, t.inscribir("Luis"));
        Comprobar.igual("Eva espera", false, t.inscribir("Eva"));
        t.inscribir("Omar");
        t.inscribir("Eva");
        Comprobar.igual("espera sin repetidos", "[Eva, Omar]", "" + t.enEspera());
        t.enEspera().clear();
        Comprobar.igual("era una copia", 2, t.enEspera().size());
        Comprobar.igual("se va Ana", true, t.anular("Ana"));
        Comprobar.igual("entra Eva", "[Omar]", "" + t.enEspera());
        Comprobar.igual("sigue lleno", 0, t.libres());
        Comprobar.igual("Omar deja de esperar", true, t.anular("Omar"));
        Comprobar.igual("quien no está", false, t.anular("Sara"));
        t.anular("Eva");
        Comprobar.igual("sin nadie en espera, queda libre", 1, t.libres());
        Comprobar.lanza("cero plazas", IllegalArgumentException.class, () -> new Taller(0));
    }
}
