public class Pruebas {
    public static void main(String[] args) {
        Equipo e = new Equipo();
        Comprobar.igual("Ana entra", true, e.fichar("Ana"));
        Comprobar.igual("Ana, repetida, no", false, e.fichar("Ana"));
        e.fichar("Eva");
        e.fichar("Luis");
        Comprobar.igual("la cuarta no cabe", false, e.fichar("Sara"));
        Comprobar.igual("son tres", 3, e.getNombres().size());
    }
}
