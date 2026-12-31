public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("3 personas", 36, Grupo.total(3));
        Comprobar.igual("12 personas", 108, Grupo.total(12));
    }
}
