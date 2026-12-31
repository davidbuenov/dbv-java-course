public class Pruebas {
    public static void main(String[] args) {
        Comprobar.igual("9 personas", 108, Grupo.total(9));
        Comprobar.igual("10 personas", 90, Grupo.total(10));
        Comprobar.igual("11 personas", 99, Grupo.total(11));
        Comprobar.igual("12 personas", 108, Grupo.total(12));
    }
}
